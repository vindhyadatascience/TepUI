package dev.tepui.android

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Address
import android.location.Geocoder
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.location.LocationRequest
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.activity.compose.LocalActivityResultRegistryOwner
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import org.json.JSONArray
import org.json.JSONObject
import kotlin.concurrent.thread

/** Where the device is, for CoreLocation in Swift. All on the main thread. */
internal class TepLocation(private val context: Context, private val bridge: TepEventBridge) : LocationListener {
    private val manager = context.getSystemService(LocationManager::class.java)
    private var last: Location? = null
    var ask: () -> Unit = {}

    fun tellAccess() = bridge.onLocationAccess(access(context))

    /** The person has answered, or Android did in their place. */
    fun answered() {
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE).edit().putBoolean(REFUSED, !isGranted(context, COARSE)).apply()
        tellAccess()
    }

    fun perform(command: JSONObject) {
        when (command.getString("action")) {
            "ask" -> if (access(context) == "notDetermined") ask() else {
                if (wanted(context).isEmpty()) Log.w("TepUI", "No location: AndroidManifest.xml needs <uses-permission android:name=\"$COARSE\" />")
                tellAccess()
            }
            "start" -> start(command.optDouble("accuracy", 0.0))
            "stop" -> stop()
            "find" -> find(command)
        }
    }

    @SuppressLint("MissingPermission") // Swift starts it only with access; without it this throws.
    private fun start(accuracy: Double) {
        stop()
        runCatching {
            val all = manager.allProviders
            if (Build.VERSION.SDK_INT >= 31 && LocationManager.FUSED_PROVIDER in all) {
                val quality = if (accuracy < 100) LocationRequest.QUALITY_HIGH_ACCURACY else LocationRequest.QUALITY_BALANCED_POWER_ACCURACY
                val request = LocationRequest.Builder(INTERVAL).setQuality(quality).build()
                manager.requestLocationUpdates(LocationManager.FUSED_PROVIDER, request, context.mainExecutor, this)
            } else {
                val isExact = accuracy < 100 && isGranted(context, FINE)
                val providers = listOfNotNull(LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER.takeIf { isExact }).filter(all::contains)
                if (providers.isEmpty()) bridge.onLocation(null)
                providers.forEach { manager.requestLocationUpdates(it, INTERVAL, 0f, this, Looper.getMainLooper()) }
            }
        }.onFailure {
            Log.w("TepUI", "No location", it)
            bridge.onLocation(null)
        }
    }

    fun stop() {
        manager.removeUpdates(this)
        last = null
    }

    /** Needs the network, and a service that not every device has. */
    private fun find(command: JSONObject) {
        val id = command.getLong("id")
        if (!Geocoder.isPresent()) return bridge.onAddresses(id, null)
        thread {
            // The form with a listener came with Android 13; this one still works, and blocks.
            @Suppress("DEPRECATION")
            val found = runCatching {
                val geocoder = Geocoder(context)
                if (command.has("text")) geocoder.getFromLocationName(command.getString("text"), 5)
                else geocoder.getFromLocation(command.getDouble("latitude"), command.getDouble("longitude"), 5)
            }.onFailure { Log.w("TepUI", "No addresses", it) }
            Handler(Looper.getMainLooper()).post { bridge.onAddresses(id, found.getOrNull()?.let { all -> JSONArray(all.map(::json)) }) }
        }
    }

    /** As `TepAddress`. */
    private fun json(it: Address) = JSONObject().apply {
        if (it.hasLatitude() && it.hasLongitude()) put("latitude", it.latitude).put("longitude", it.longitude)
        putOpt("name", it.featureName).putOpt("street", it.thoroughfare).putOpt("number", it.subThoroughfare)
        putOpt("city", it.locality).putOpt("district", it.subLocality).putOpt("state", it.adminArea).putOpt("county", it.subAdminArea)
        putOpt("postalCode", it.postalCode).putOpt("country", it.countryName).putOpt("countryCode", it.countryCode)
    }

    override fun onLocationChanged(location: Location) {
        // The network goes on guessing while the satellites know.
        last?.let { if (it.provider != location.provider && it.accuracy < location.accuracy && location.time - it.time < 10_000) return }
        last = location
        bridge.onLocation(location)
    }

    // Android 10 and older call these, and have nothing in their place.
    override fun onProviderEnabled(provider: String) = Unit
    override fun onProviderDisabled(provider: String) = tellAccess()
    @Deprecated("Deprecated in Java")
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) = Unit

    companion object {
        private const val FILE = "dev.tepui.location"
        private const val REFUSED = "refused"
        private const val INTERVAL = 1_000L
        const val FINE = Manifest.permission.ACCESS_FINE_LOCATION
        const val COARSE = Manifest.permission.ACCESS_COARSE_LOCATION

        private fun isGranted(context: Context, permission: String) = context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

        private fun declared(context: Context) = context.packageManager
            .getPackageInfo(context.packageName, PackageManager.GET_PERMISSIONS).requestedPermissions.orEmpty().filter { it == FINE || it == COARSE }

        /** What to ask for: both at once, or Android 12 doesn't ask for the exact one. */
        fun wanted(context: Context) = declared(context).toTypedArray()

        /**
         * As in `TepLocationAccess`. Android may take back what the person allowed, as with "Only this time": then the app
         * may ask again, but not after a refusal.
         */
        fun access(context: Context): String = when {
            context.getSystemService(LocationManager::class.java)?.isLocationEnabled != true -> "denied"
            isGranted(context, FINE) -> "precise"
            isGranted(context, COARSE) -> "approximate"
            COARSE !in declared(context) -> "denied"
            context.getSharedPreferences(FILE, Context.MODE_PRIVATE).getBoolean(REFUSED, false) -> "denied"
            else -> "notDetermined"
        }
    }
}

/** Connects the app's window with a [TepLocation]. */
@Composable
internal fun rememberTepLocation(bridge: TepEventBridge): TepLocation {
    val context = LocalContext.current.applicationContext
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    val location = remember(bridge) { TepLocation(context, bridge) }
    DisposableEffect(location, lifecycle) {
        // The person may have been in the settings.
        val observer = LifecycleEventObserver { _, event -> if (event == Lifecycle.Event.ON_RESUME) location.tellAccess() }
        lifecycle.addObserver(observer)
        onDispose {
            lifecycle.removeObserver(observer)
            location.stop()
        }
    }
    if (LocalActivityResultRegistryOwner.current != null) {
        val launcher = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { location.answered() }
        location.ask = { launcher.launch(TepLocation.wanted(context)) }
    }
    return location
}
