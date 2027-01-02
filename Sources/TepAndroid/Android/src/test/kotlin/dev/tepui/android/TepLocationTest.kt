package dev.tepui.android

import android.app.Application
import android.location.Location
import android.location.LocationManager
import androidx.test.core.app.ApplicationProvider
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28, 34])
class TepLocationTest {
    private val app: Application = ApplicationProvider.getApplicationContext()
    private val heard = mutableListOf<String>()
    private val location = TepLocation(app, object : TepEventBridge by TepComposeConformanceTest.RecordingBridge() {
        override fun onLocationAccess(access: String) { heard += access }
        override fun onAddresses(id: Long, addresses: JSONArray?) { heard += "$id $addresses" }
        override fun onLocation(location: Location?) { heard += location?.let { "${it.latitude}" } ?: "nothing" }
    })
    private val manager = shadowOf(app.getSystemService(LocationManager::class.java))

    @Before
    fun declare() {
        shadowOf(app.packageManager).getInternalMutablePackageInfo(app.packageName).requestedPermissions = arrayOf(TepLocation.FINE, TepLocation.COARSE)
        manager.setLocationEnabled(true)
    }

    private fun perform(action: String) = location.perform(JSONObject().put("action", action).put("accuracy", 0.0))
    private fun isListening() = app.getSystemService(LocationManager::class.java).allProviders.any { manager.getLocationRequests(it).isNotEmpty() }
    private fun at(provider: String, latitude: Double, accuracy: Float, time: Long) =
        location.onLocationChanged(Location(provider).also { it.latitude = latitude; it.accuracy = accuracy; it.time = time })

    @Test
    fun onlyARefusalIsForGood() {
        var asked = 0
        location.ask = { asked++ }
        perform("ask")
        assertEquals(1, asked)
        shadowOf(app).grantPermissions(TepLocation.COARSE)
        location.answered()
        shadowOf(app).grantPermissions(TepLocation.FINE)
        location.answered()
        // "Only this time" is over.
        shadowOf(app).denyPermissions(TepLocation.FINE, TepLocation.COARSE)
        perform("ask")
        assertEquals(2, asked)
        location.answered()
        perform("ask")
        assertEquals(2, asked)
        assertEquals(listOf("approximate", "precise", "denied", "denied"), heard)
    }

    @Test
    fun aBadGuessDoesNotReplaceAGoodOne() {
        at("gps", 1.0, 5f, 1_000)
        at("network", 2.0, 500f, 2_000)
        at("gps", 3.0, 8f, 3_000)
        at("network", 4.0, 500f, 20_000)
        assertEquals(listOf("1.0", "3.0", "4.0"), heard)
    }

    @Test
    @Config(sdk = [28]) // Later ones wait for a service here.
    fun addressesCrossOver() {
        org.robolectric.shadows.ShadowGeocoder.setIsPresent(false)
        fun find(id: Long) {
            location.perform(JSONObject().put("action", "find").put("id", id).put("text", "Berlin"))
            val end = System.currentTimeMillis() + 5_000
            while (heard.size < id && System.currentTimeMillis() < end) {
                Thread.sleep(5)
                shadowOf(android.os.Looper.getMainLooper()).idle()
            }
        }
        find(1)
        org.robolectric.shadows.ShadowGeocoder.setIsPresent(true)
        find(2)
        assertEquals(listOf("1 null", "2 []"), heard)
    }

    @Test
    fun itListensUntilItStops() {
        shadowOf(app).grantPermissions(TepLocation.FINE, TepLocation.COARSE)
        listOf("gps", "network").forEach { manager.setProviderEnabled(it, true) }
        perform("start")
        assertEquals(true, isListening())
        perform("stop")
        assertEquals(false, isListening())
        manager.setLocationEnabled(false)
        location.tellAccess()
        assertEquals("denied", heard.last())
    }
}
