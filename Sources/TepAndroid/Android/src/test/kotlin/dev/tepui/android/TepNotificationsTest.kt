package dev.tepui.android

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import androidx.test.core.app.ApplicationProvider
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class TepNotificationsTest {
    private val context: Context = ApplicationProvider.getApplicationContext()
    private val manager = context.getSystemService(NotificationManager::class.java)
    private val alarms = shadowOf(context.getSystemService(AlarmManager::class.java))
    private val dues = mutableListOf<String>()
    private val answers = mutableListOf<TepNotificationAnswer>()
    private val accesses = mutableListOf<String>()
    private val bridge = object : TepEventBridge by TepComposeConformanceTest.RecordingBridge() {
        override fun onNotificationDue(id: String) { dues += id }
        override fun onNotificationAnswer(answer: TepNotificationAnswer) { answers += answer }
        override fun onNotificationAccess(access: String, isAppActive: Boolean) { accesses += access }
    }

    @Before
    fun allow() = shadowOf(context as android.app.Application).grantPermissions(android.Manifest.permission.POST_NOTIFICATIONS)

    @After
    fun detach() {
        TepNotifications.detach(bridge)
        TepNotifications.isAppActive = false
    }

    private fun perform(json: String, ask: () -> Unit = {}) = TepNotifications.perform(context, JSONObject(json), ask)
    private fun content(id: String, more: String = "") = """{ "id": "$id", "title": "Apples", "subtitle": "", "body": "Ripe", "thread": "",
        "hasSound": true, "isQuiet": false, "tellsDismissal": true, "actions": [], "dates": [] $more }"""
    private fun plan(id: String, vararg dates: Long) =
        perform("""{ "action": "schedule", "notification": ${content(id).replace("\"dates\": []", "\"dates\": ${dates.toList()}")} }""")
    private fun shown(id: String): Notification? = manager.activeNotifications.firstOrNull { it.tag == id }?.notification
    private fun receive(intent: Intent) = TepNotificationReceiver().onReceive(context, intent)

    @Test
    fun itShowsWithItsButtonsAndAnswersOnce() {
        // The activity that an app starts with.
        val start = android.content.ComponentName(context, "dev.tepui.test.Start")
        shadowOf(context.packageManager).addActivityIfNotPresent(start)
        shadowOf(context.packageManager).addIntentFilterForActivity(
            start, android.content.IntentFilter(Intent.ACTION_MAIN).apply { addCategory(Intent.CATEGORY_LAUNCHER) },
        )
        TepNotifications.attach(context, bridge)
        perform("""{ "action": "show", "notification": ${content("a").replace("\"actions\": []", """"actions": [
            { "id": "open", "title": "Open", "opensApp": true, "isDestructive": false },
            { "id": "done", "title": "Done", "opensApp": false, "isDestructive": false },
            { "id": "say", "title": "Say", "opensApp": false, "isDestructive": false, "placeholder": "Words" } ]""")} }""")
        val it = shown("a")!!
        assertEquals("Apples", it.extras.getString(Notification.EXTRA_TITLE))
        assertEquals(listOf("Open", "Done", "Say"), it.actions.map { action -> action.title.toString() })
        assertEquals(listOf(true, false, false), it.actions.map { action -> action.actionIntent.isActivity })
        assertEquals("Words", it.actions[2].remoteInputs.single().label)

        receive(shadowOf(it.actions[1].actionIntent).savedIntent)
        assertEquals(listOf(TepNotificationAnswer("a", "done")), answers)
        assertNull(shown("a"))
        receive(shadowOf(it.deleteIntent).savedIntent)
        assertEquals(TepNotificationAnswer("a", isDismissed = true), answers.last())
        perform("""{ "action": "show", "notification": ${content("b")} }""")
        perform("""{ "action": "withdraw", "ids": ["b"] }""")
        assertNull(shown("b"))
    }

    @Suppress("DEPRECATION") // Robolectric has no other way to an alarm's intent.
    @Test
    fun aPlanOutlivesTheAppAndARestart() {
        val now = System.currentTimeMillis()
        plan("a", now - 1_000, now + 60_000, now + 120_000)
        plan("b", now + 90_000)
        // The app is closed and the device starts again: no alarm is left, only the file.
        alarms.scheduledAlarms.toList().forEach { alarm -> context.getSystemService(AlarmManager::class.java).cancel(alarm.operation!!) }
        receive(Intent(Intent.ACTION_BOOT_COMPLETED))
        assertEquals("Apples", shown("a")?.extras?.getString(Notification.EXTRA_TITLE))
        assertNull(shown("b"))
        assertEquals(setOf(now + 60_000, now + 90_000), alarms.scheduledAlarms.map { it.triggerAtMs }.toSet())

        perform("""{ "action": "cancel", "ids": ["b"] }""")
        assertEquals(listOf(now + 60_000), alarms.scheduledAlarms.map { it.triggerAtMs })
        // An alarm that comes twice, or early, does nothing.
        manager.cancelAll()
        receive(shadowOf(alarms.scheduledAlarms.single().operation).savedIntent)
        assertNull(shown("a"))
    }

    @Test
    fun inFrontTheAppIsAsked() {
        TepNotifications.attach(context, bridge)
        TepNotifications.isAppActive = true
        plan("a", System.currentTimeMillis() - 1)
        TepNotifications.due(context, "a")
        assertEquals(listOf("a"), dues)
        assertNull(shown("a"))
    }

    @Test
    fun anAnswerWithoutTheAppWaitsForIt() {
        TepNotifications.answer(context, TepNotificationAnswer("a", "say", "Hello"))
        val opening = Intent().putExtra(TepNotifications.ID, "b")
        assertTrue(TepNotifications.open(opening))
        // The activity gets the same intent again when it is turned.
        assertFalse(TepNotifications.open(opening))
        TepNotifications.attach(context, bridge)
        assertEquals(listOf(TepNotificationAnswer("a", "say", "Hello"), TepNotificationAnswer("b")), answers)
        TepNotifications.attach(context, bridge)
        assertEquals(2, answers.size)
    }

    @Test
    fun withoutTheLineInTheManifestTheAnswerIsNo() {
        shadowOf(context as android.app.Application).denyPermissions(android.Manifest.permission.POST_NOTIFICATIONS)
        TepNotifications.attach(context, bridge)
        var questions = 0
        perform("""{ "action": "ask" }""") { questions += 1 }
        assertEquals(0 to listOf("denied"), questions to accesses)
        val info = shadowOf(context.packageManager).getInternalMutablePackageInfo(context.packageName)
        info.requestedPermissions = arrayOf(android.Manifest.permission.POST_NOTIFICATIONS)
        assertEquals("notDetermined", TepNotifications.access(context))
        perform("""{ "action": "ask" }""") { questions += 1 }
        // The question pauses the app. That is no answer yet.
        TepNotifications.tellAccess(context)
        assertEquals(1 to listOf("denied", "notDetermined"), questions to accesses)
        TepNotifications.asked(context)
        perform("""{ "action": "ask" }""") { questions += 1 }
        assertEquals(1 to listOf("denied", "notDetermined", "denied", "denied"), questions to accesses)
        perform("""{ "action": "show", "notification": ${content("a")} }""")
        assertNull(shown("a"))
    }
}
