package dev.tepui.android

import android.app.Activity
import android.app.ActivityManager
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.os.SystemClock
import android.provider.Settings
import android.util.Log
import android.view.HapticFeedbackConstants
import android.view.View
import org.json.JSONObject

/** Something the app asks of the system rather than of a widget. */
sealed interface TepHostCommand {
    data class OpenUrl(val url: String) : TepHostCommand
    data class CopyText(val text: String, val imageFile: String? = null, val isLocal: Boolean = false) : TepHostCommand
    data class ExpireClipboard(val milliseconds: Long) : TepHostCommand
    /** The paths of files go with the text. */
    data class Share(val text: String, val files: List<String> = emptyList()) : TepHostCommand
    data class RequestFiles(val request: TepFileRequest) : TepHostCommand
    data class OpenWindow(val sceneId: String, val payload: String? = null, val isNew: Boolean = false) : TepHostCommand
    data class SetFullscreen(val enabled: Boolean) : TepHostCommand
    data class Vibrate(val kind: String) : TepHostCommand
    data class Announce(val text: String) : TepHostCommand
    data class Sound(val request: TepSoundRequest) : TepHostCommand
    data class Notify(val command: JSONObject) : TepHostCommand
    data class Locate(val command: JSONObject) : TepHostCommand
    data object Finish : TepHostCommand
    data object Present : TepHostCommand
}

/** Takes what was copied off the clipboard at its time. Only an app in front may do so: else once it is there again. */
internal object TepClipboardExpiry {
    /** When what is to go was copied, by which it is told from what was copied since without being read. */
    private var copiedAt = 0L
    private var due: Long? = null

    fun start(context: Context, milliseconds: Long) {
        val app = context.applicationContext
        copiedAt = clipboard(app)?.primaryClipDescription?.timestamp ?: return
        due = SystemClock.elapsedRealtime() + milliseconds
        Handler(Looper.getMainLooper()).postDelayed({ check(app) }, milliseconds)
    }

    fun cancel() {
        due = null
    }

    fun check(context: Context) {
        val due = due ?: return
        if (SystemClock.elapsedRealtime() < due) return
        val clipboard = clipboard(context) ?: return
        val description = clipboard.primaryClipDescription ?: return
        if (description.timestamp == copiedAt) clipboard.clearPrimaryClip()
        this.due = null
    }

    private fun clipboard(context: Context) = context.getSystemService(ClipboardManager::class.java)
}

/** [kind] as in `sensoryFeedback` on the wire. Follows the person's setting for touch feedback. */
internal fun View.tepVibrate(kind: String) {
    val isRecent = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
    performHapticFeedback(
        when (kind) {
            "confirm" -> if (isRecent) HapticFeedbackConstants.CONFIRM else HapticFeedbackConstants.CONTEXT_CLICK
            "reject" -> if (isRecent) HapticFeedbackConstants.REJECT else HapticFeedbackConstants.LONG_PRESS
            "tick" -> HapticFeedbackConstants.CLOCK_TICK
            "heavy" -> HapticFeedbackConstants.LONG_PRESS
            else -> HapticFeedbackConstants.CONTEXT_CLICK
        },
    )
}

internal fun openUrlIntent(context: Context, url: String): Intent {
    val intent = when (url.lowercase()) {
        "app-settings:" -> Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", context.packageName, null),
        )
        "app-settings:notifications" -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        else -> Intent(Intent.ACTION_VIEW, Uri.parse(url))
    }
    if (context !is Activity) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    return intent
}

internal fun TepHostCommand.run(context: Context) {
    when (this) {
        is TepHostCommand.OpenUrl -> runCatching {
            context.startActivity(openUrlIntent(context, url))
        }.onFailure { Log.w("TepUI", "No app opens this kind of link", it) }
        is TepHostCommand.CopyText -> {
            TepClipboardExpiry.cancel()
            val clip = imageFile?.let { TepClipboardProvider.clip(context, it, text) } ?: ClipData.newPlainText(null, text)
            // ClipDescription.EXTRA_IS_SENSITIVE, which has a name from API 33 on.
            if (isLocal) clip.description.extras = PersistableBundle().apply { putBoolean("android.content.extra.IS_SENSITIVE", true) }
            context.getSystemService(ClipboardManager::class.java)?.setPrimaryClip(clip)
        }
        is TepHostCommand.ExpireClipboard -> TepClipboardExpiry.start(context, milliseconds)
        is TepHostCommand.Share -> {
            val intent = (if (files.isEmpty()) Intent(Intent.ACTION_SEND).setType("text/plain") else TepClipboardProvider.sending(context, files)) ?: return
            if (text.isNotEmpty()) intent.putExtra(Intent.EXTRA_TEXT, text)
            val chooser = Intent.createChooser(intent, null)
            if (context !is Activity) chooser.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(chooser)
        }
        is TepHostCommand.RequestFiles, is TepHostCommand.Sound, is TepHostCommand.Notify, is TepHostCommand.Locate -> Unit // The host does these, as they have an answer.
        is TepHostCommand.OpenWindow -> (context.findActivity() as? TepActivity)?.openWindow(sceneId, payload, isNew)
        // Android would rather have regions that say what changes in them, but an app that posts a text has none.
        is TepHostCommand.Announce -> @Suppress("DEPRECATION") context.findActivity()?.window?.decorView?.announceForAccessibility(text)
        is TepHostCommand.Vibrate -> context.findActivity()?.window?.decorView?.tepVibrate(kind)
        is TepHostCommand.Finish -> context.findActivity()?.let { activity ->
            // Android 9 would show the home screen, though the app has another window.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q && activity.hasWindowFocus()) activity.appTask { it != activity.taskId }?.moveToFront()
            activity.finishAndRemoveTask()
        }
        is TepHostCommand.Present -> context.findActivity()?.let { activity ->
            activity.appTask { it == activity.taskId }?.moveToFront()
        }
        is TepHostCommand.SetFullscreen -> {
            context.findActivity()?.let { TepFullscreenController.setFullscreen(it, enabled) }
        }
    }
}

/** One of the app's windows. */
@Suppress("DEPRECATION")
private fun Activity.appTask(matches: (Int) -> Boolean) =
    getSystemService(ActivityManager::class.java)?.appTasks?.firstOrNull { task -> task.taskInfo?.let { matches(it.id) } == true }
