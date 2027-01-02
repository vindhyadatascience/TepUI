package dev.tepui.android

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.RemoteInput
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.activity.compose.LocalActivityResultRegistryOwner
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import org.json.JSONArray
import org.json.JSONObject

/** Opened without [action], and [isDismissed]: closed. [text] was typed. */
data class TepNotificationAnswer(val id: String, val action: String? = null, val text: String? = null, val isDismissed: Boolean = false)

/**
 * Shows the app's notifications, and keeps what is planned in a file of its own: Android forgets alarms when it restarts,
 * and the app needn't run when one comes. All on the main thread.
 */
internal object TepNotifications {
    /** The app, while it runs. */
    var bridge: TepEventBridge? = null
        private set
    var isAppActive = false
    private val handler = Handler(Looper.getMainLooper())

    private fun file(context: Context) = context.getSharedPreferences("dev.tepui.notifications", Context.MODE_PRIVATE)
    private fun manager(context: Context) = context.getSystemService(NotificationManager::class.java)

    private fun isDeclared(context: Context) = context.packageManager
        .getPackageInfo(context.packageName, PackageManager.GET_PERMISSIONS).requestedPermissions.orEmpty().contains(Manifest.permission.POST_NOTIFICATIONS)

    /** As in `TepNotificationAccess`. */
    fun access(context: Context): String = when {
        Build.VERSION.SDK_INT < 33 || context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED ->
            if (manager(context).areNotificationsEnabled()) "authorized" else "denied"
        !isDeclared(context) || file(context).getBoolean(ASKED, false) -> "denied"
        else -> "notDetermined"
    }

    fun tellAccess(context: Context) {
        bridge?.onNotificationAccess(access(context), isAppActive)
    }

    /** The person has answered. Not when the question appears: it pauses the app, which tells the access. */
    fun asked(context: Context) {
        file(context).edit().putBoolean(ASKED, true).apply()
        tellAccess(context)
    }

    /** [ask] shows the system's question, and calls [asked] after it. */
    fun perform(context: Context, command: JSONObject, ask: () -> Unit) {
        val app = context.applicationContext
        val ids = command.optJSONArray("ids")?.let { all -> List(all.length()) { all.getString(it) } }.orEmpty()
        when (command.getString("action")) {
            "ask" -> if (access(app) == "notDetermined") ask() else {
                if (!isDeclared(app)) {
                    Log.w("TepUI", "No notifications: AndroidManifest.xml needs <uses-permission android:name=\"android.permission.POST_NOTIFICATIONS\" />")
                }
                tellAccess(app)
            }
            "show" -> show(app, command.getJSONObject("notification"))
            "schedule" -> command.getJSONObject("notification").let {
                file(app).edit().putString(PLAN + it.getString("id"), it.toString()).apply()
                arm(app, it)
            }
            "cancel" -> ids.forEach { id ->
                file(app).edit().remove(PLAN + id).apply()
                app.getSystemService(AlarmManager::class.java).cancel(alarm(app, id))
            }
            "withdraw" -> ids.forEach { manager(app).cancel(it, 0) }
        }
    }

    // MARK: Plans

    private fun alarm(context: Context, id: String) = PendingIntent.getBroadcast(
        context, 0, intent(context, DUE, id), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun arm(context: Context, plan: JSONObject) {
        val date = plan.getJSONArray("dates").optLong(0, -1L).takeIf { it >= 0 } ?: return
        val id = plan.getString("id")
        val alarms = context.getSystemService(AlarmManager::class.java)
        // On time only for apps that may: Android keeps that for clocks and calendars, and lets others be late to save power.
        if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, date, alarm(context, id))
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, date, alarm(context, id))
        }
        // While the app runs there is no reason to be late. Whichever comes second finds nothing to do.
        val wait = date - System.currentTimeMillis()
        if (bridge != null && wait < 3_600_000) handler.postDelayed({ due(context, id) }, maxOf(wait, 0))
    }

    /** Shows [id] if its time has come, and plans its next. */
    fun due(context: Context, id: String) {
        val plan = file(context).getString(PLAN + id, null)?.let(::JSONObject) ?: return
        val dates = plan.getJSONArray("dates").let { all -> List(all.length()) { all.getLong(it) } }
        val now = System.currentTimeMillis()
        if (dates.isEmpty() || dates.first() > now) return
        val next = dates.filter { it > now }
        plan.put("dates", JSONArray(next))
        file(context).edit().apply { if (next.isEmpty()) remove(PLAN + id) else putString(PLAN + id, plan.toString()) }.apply()
        if (next.isNotEmpty()) arm(context, plan)
        val bridge = bridge
        if (bridge != null && isAppActive) bridge.onNotificationDue(id) else show(context, plan)
    }

    /** After a restart of the device, an update of the app, or its start. */
    fun armAll(context: Context) {
        for ((key, value) in file(context).all) {
            if (!key.startsWith(PLAN)) continue
            val plan = JSONObject(value as String)
            if (plan.getJSONArray("dates").optLong(0) <= System.currentTimeMillis()) due(context, plan.getString("id")) else arm(context, plan)
        }
    }

    // MARK: Showing

    private fun channel(context: Context, isSilent: Boolean): String {
        val id = if (isSilent) "dev.tepui.silent" else "dev.tepui.notifications"
        val label = context.applicationInfo.loadLabel(context.packageManager).toString()
        val importance = if (isSilent) NotificationManager.IMPORTANCE_LOW else NotificationManager.IMPORTANCE_HIGH
        // The name is what people see in the settings. Making one again changes only that.
        manager(context).createNotificationChannel(NotificationChannel(id, if (isSilent) "$label \uD83D\uDD15" else label, importance))
        return id
    }

    private fun intent(context: Context, kind: String, id: String, action: String? = null) =
        Intent(context, TepNotificationReceiver::class.java).setAction(kind)
            // So that Android tells them apart.
            .setData(Uri.Builder().scheme("tepui-notification").authority(kind).appendPath(id).apply { action?.let { appendPath(it) } }.build())
            .putExtra(ID, id).putExtra(ACTION, action)

    private fun opening(context: Context, id: String, action: String?): PendingIntent? {
        val start = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        start.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP).putExtra(ID, id).putExtra(ACTION, action)
        start.setIdentifierCompat("$id\n${action.orEmpty()}")
        return PendingIntent.getActivity(context, "$id\n${action.orEmpty()}".hashCode(), start, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun Intent.setIdentifierCompat(name: String) { if (Build.VERSION.SDK_INT >= 29) identifier = name }

    fun show(context: Context, it: JSONObject) {
        if (access(context) != "authorized") return
        val id = it.getString("id")
        val body = it.optString("body")
        val builder = Notification.Builder(context, channel(context, it.optBoolean("isQuiet") || !it.optBoolean("hasSound")))
            .setSmallIcon(R.drawable.tepui_notification)
            .setContentTitle(it.optString("title"))
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(opening(context, id, null))
        it.optString("subtitle").takeIf(String::isNotEmpty)?.let(builder::setSubText)
        it.optString("thread").takeIf(String::isNotEmpty)?.let(builder::setGroup)
        if (it.optBoolean("tellsDismissal")) {
            builder.setDeleteIntent(
                PendingIntent.getBroadcast(context, 0, intent(context, DISMISSED, id), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE),
            )
        }
        val actions = it.optJSONArray("actions") ?: JSONArray()
        for (index in 0 until actions.length()) {
            val action = actions.getJSONObject(index)
            val name = action.getString("id")
            val placeholder = action.optStringOrNull("placeholder")
            // Android writes what was typed into the intent, so that one must be open to change.
            val pending = if (action.optBoolean("opensApp") && placeholder == null) opening(context, id, name) else PendingIntent.getBroadcast(
                context, 0, intent(context, ANSWERED, id, name), PendingIntent.FLAG_UPDATE_CURRENT or
                    if (placeholder != null && Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else if (placeholder == null) PendingIntent.FLAG_IMMUTABLE else 0,
            )
            builder.addAction(
                Notification.Action.Builder(null, action.getString("title"), pending)
                    .apply { if (placeholder != null) addRemoteInput(RemoteInput.Builder(TEXT).setLabel(placeholder).build()) }.build(),
            )
        }
        manager(context).notify(id, 0, builder.build())
    }

    // MARK: Answers

    /** From an intent that starts the app. Once: Android gives an activity the same one again. */
    fun open(intent: Intent): Boolean {
        val id = intent.getStringExtra(ID) ?: return false
        val bridge = bridge
        val answer = TepNotificationAnswer(id, intent.getStringExtra(ACTION))
        intent.removeExtra(ID)
        if (bridge != null) bridge.onNotificationAnswer(answer) else early += answer
        return true
    }

    private val early = mutableListOf<TepNotificationAnswer>()

    /** One that came without the app is kept until it starts: a button that doesn't open it shouldn't make a window. */
    fun answer(context: Context, answer: TepNotificationAnswer) {
        if (!answer.isDismissed) manager(context).cancel(answer.id, 0)
        bridge?.let { return it.onNotificationAnswer(answer) }
        val kept = JSONArray(file(context).getString(ANSWERS, "[]"))
        kept.put(JSONObject().put("id", answer.id).put("action", answer.action).put("text", answer.text).put("isDismissed", answer.isDismissed))
        file(context).edit().putString(ANSWERS, kept.toString()).apply()
    }

    fun attach(context: Context, to: TepEventBridge) {
        bridge = to
        val app = context.applicationContext
        val kept = JSONArray(file(app).getString(ANSWERS, "[]"))
        if (kept.length() > 0) file(app).edit().remove(ANSWERS).apply()
        for (index in 0 until kept.length()) {
            val one = kept.getJSONObject(index)
            to.onNotificationAnswer(TepNotificationAnswer(one.getString("id"), one.optStringOrNull("action"), one.optStringOrNull("text"), one.optBoolean("isDismissed")))
        }
        early.toList().also { early.clear() }.forEach(to::onNotificationAnswer)
        armAll(app)
    }

    fun detach(from: TepEventBridge) {
        if (bridge === from) bridge = null
    }

    const val DUE = "due"
    const val ANSWERED = "answered"
    const val DISMISSED = "dismissed"
    const val ID = "dev.tepui.notification"
    const val ACTION = "dev.tepui.notification.action"
    const val TEXT = "text"
    private const val PLAN = "plan."
    private const val ASKED = "asked"
    private const val ANSWERS = "answers"
}

/** What Android tells an app of its notifications and alarms. */
class TepNotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val id = intent.getStringExtra(TepNotifications.ID)
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> TepNotifications.armAll(app)
            TepNotifications.DUE -> id?.let { TepNotifications.due(app, it) }
            TepNotifications.DISMISSED -> id?.let { TepNotifications.answer(app, TepNotificationAnswer(it, isDismissed = true)) }
            TepNotifications.ANSWERED -> id?.let {
                val text = RemoteInput.getResultsFromIntent(intent)?.getCharSequence(TepNotifications.TEXT)?.toString()
                TepNotifications.answer(app, TepNotificationAnswer(it, intent.getStringExtra(TepNotifications.ACTION), text))
            }
        }
    }
}

/** Connects the app's window with [TepNotifications]; returns what asks the person. */
@Composable
internal fun rememberTepNotifications(bridge: TepEventBridge): () -> Unit {
    val context = LocalContext.current.applicationContext
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    DisposableEffect(bridge, lifecycle) {
        TepNotifications.attach(context, bridge)
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME || event == Lifecycle.Event.ON_PAUSE) {
                TepNotifications.isAppActive = event == Lifecycle.Event.ON_RESUME
                TepNotifications.tellAccess(context)
            }
        }
        lifecycle.addObserver(observer)
        onDispose {
            lifecycle.removeObserver(observer)
            TepNotifications.isAppActive = false
            TepNotifications.detach(bridge)
        }
    }
    if (LocalActivityResultRegistryOwner.current == null) return { TepNotifications.asked(context) }
    val launcher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { TepNotifications.asked(context) }
    return { launcher.launch(Manifest.permission.POST_NOTIFICATIONS) }
}
