package dev.tepui.android

import android.app.Activity
import android.app.ActivityManager
import android.app.assist.AssistContent
import android.content.Context
import android.content.Intent
import android.graphics.Color as AndroidColor
import android.net.Uri
import android.os.Bundle
import android.util.Log
import android.view.KeyEvent
import android.view.KeyboardShortcutGroup
import android.view.Menu
import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.toArgb
import androidx.lifecycle.ViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Shows an app's Swift interface. Subclass it, name the library, and declare the subclass in the
 * manifest; `tepui init` does all three.
 */
abstract class TepActivity : ComponentActivity() {
    /** The dynamic library product of the Swift package, without `lib` and `.so`. */
    protected abstract val libraryName: String

    /** The `@_cdecl` function in it that starts the interface. */
    protected open val sessionFactory: String = "tepui_app_create_android_session"

    /** The activity class launched by `openWindow`. Override when secondary windows need host-specific lifecycle or bridge setup. */
    protected open val secondaryWindowActivityClass: Class<out TepActivity> = TepWindowActivity::class.java

    internal fun openWindow(sceneId: String, value: String?, isNew: Boolean) {
        startActivity(
            TepMultiWindowLauncher.intent(
                this,
                libraryName,
                sessionFactory,
                sceneId,
                value,
                isNew,
                secondaryWindowActivityClass,
            ),
        )
    }

    /** Override to expose the active screen's web/deep-link URI to Android Recents / Assist / Handoff. */
    protected open fun provideAssistContentUri(): Uri? = null

    /**
     * Optional off-main preparation hook (asset extraction, storage migration) invoked on
     * `Dispatchers.IO` while [LaunchSplashOverlay] plays its entry animation. Do NOT load Swift
     * native libraries here: Swift binds `MainActor` to the thread that first loads the runtime.
     */
    protected open fun prepareAssetsOffMain(context: Context) {}

    /**
     * Optional main-thread native runtime preparation hook invoked immediately before TepUI loads
     * [libraryName] and creates the Swift session (on the Android Main Looper thread).
     */
    protected open fun prepareNativeRuntime(context: Context) {}

    /** Invoked on the main thread immediately after the Swift session is bound and synchronized. */
    protected open fun onNativeSessionReady() {}

    /**
     * Override to return `true` when this activity supplies a native Compose launch splash via
     * [LaunchSplashOverlay], allowing frame 1 to render immediately while disk/asset prep runs off
     * the main thread and native libraries + Swift session start on the main thread once the entry
     * animation settles.
     */
    protected open fun showsLaunchSplash(): Boolean = false

    /**
     * Optional native Compose splash drawn over [TepComposeHost] on cold start when
     * [showsLaunchSplash] returns `true`. Call [onSettled] once the entry motion rests so content
     * can initialize and compose underneath before the exit fade, and [onComplete] once dismissed.
     */
    @Composable
    protected open fun LaunchSplashOverlay(
        isContentReady: Boolean,
        onSettled: () -> Unit,
        onComplete: () -> Unit,
    ) {
        LaunchedEffect(Unit) {
            onSettled()
            onComplete()
        }
    }

    private var foldObserver: TepFoldObserver? = null

    /** Keeps the Swift session when Android recreates the activity. */
    internal class Session : ViewModel() {
        val store = TepStore()
        var bridge: TepJniBridge? = null
            private set

        fun preloadAssets(context: Context, prepareOffMain: (Context) -> Unit) {
            prepareOffMain(context)
            TepJniBridge.configureEnvironment(context)
            context.assets.list("").orEmpty()
                .filter { it.endsWith(".resources") || it.endsWith(".bundle") }
                .forEach { TepJniBridge.extractAssetBundleIfNeeded(context, it) }
        }

        fun start(
            context: Context,
            libraryName: String,
            factory: String,
            sceneState: String?,
            activity: Activity,
            prepareOffMain: (Context) -> Unit = {},
            prepareOnMain: (Context) -> Unit = {},
        ): TepJniBridge =
            bridge ?: run {
                preloadAssets(context, prepareOffMain)
                prepareOnMain(context)
                TepJniBridge.loadNativeLibraries(libraryName)
                sceneState?.let(TepJniBridge::restoreScene)
                TepJniBridge.prepareWindow(TepMultiWindowLauncher.scene(activity.intent), TepMultiWindowLauncher.opensWindows(activity), activity)
                TepJniBridge(TepJniBridge.createSession(factory), store).also {
                    it.syncInitialTree()
                    bridge = it
                }
            }

        override fun onCleared() {
            bridge?.destroy()
            bridge = null
        }
    }

    private val session: Session by viewModels()

    private fun attachFoldObserver(bridge: TepJniBridge) {
        if (foldObserver != null) return
        foldObserver = TepFoldObserver(this) { snapshot ->
            bridge.onFoldingFeatureChanged(snapshot.posture, snapshot.hingeStartDp, snapshot.hingeEndDp)
        }.also { it.start() }
        tepObserveHinge(this) { bridge.onHingeAngle(it.toDouble()) }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        // The page makes room for the keyboard itself. Unless the app's manifest chooses something, Android
        // would push the window up as well, and its top would be off the screen.
        if (window.attributes.softInputMode and WindowManager.LayoutParams.SOFT_INPUT_MASK_ADJUST == 0) {
            @Suppress("DEPRECATION")
            window.setSoftInputMode(window.attributes.softInputMode or WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE)
        }
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null && handsOnLink()) return

        val deferWithSplash = showsLaunchSplash() && session.bridge == null && savedInstanceState == null
        val savedSceneState = savedInstanceState?.getString(SCENE_STATE)
        val shouldDeliverLaunchLink =
            savedInstanceState == null && intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0

        val immediateBridge = if (deferWithSplash) {
            null
        } else {
            session.start(
                applicationContext,
                libraryName,
                sessionFactory,
                savedSceneState,
                this,
                ::prepareAssetsOffMain,
                ::prepareNativeRuntime,
            ).also { readyBridge ->
                if (shouldDeliverLaunchLink) openLink(intent)
                attachFoldObserver(readyBridge)
                onNativeSessionReady()
            }
        }

        val ownTitle = title
        setContent {
            var activeBridge by remember { mutableStateOf(immediateBridge) }
            var splashVisible by remember { mutableStateOf(deferWithSplash) }
            var splashSettled by remember { mutableStateOf(!deferWithSplash) }
            var assetsPreloaded by remember { mutableStateOf(!deferWithSplash) }

            if (deferWithSplash) {
                LaunchedEffect(Unit) {
                    withContext(Dispatchers.IO) {
                        session.preloadAssets(applicationContext, ::prepareAssetsOffMain)
                    }
                    assetsPreloaded = true
                }
                LaunchedEffect(assetsPreloaded, splashSettled) {
                    if (!assetsPreloaded || !splashSettled || activeBridge != null) return@LaunchedEffect
                    // Must run on Android's Main Looper thread so Swift's MainActor binds to it.
                    val created = session.start(
                        applicationContext,
                        libraryName,
                        sessionFactory,
                        savedSceneState,
                        this@TepActivity,
                        prepareOffMain = {},
                        prepareOnMain = ::prepareNativeRuntime,
                    )
                    if (shouldDeliverLaunchLink) openLink(intent)
                    attachFoldObserver(created)
                    onNativeSessionReady()
                    activeBridge = created
                }
            }

            val isDark = session.store.preferredColorScheme?.let { it == "dark" } ?: isSystemInDarkTheme()
            val useDarkBars = splashVisible || isDark
            val systemColors = remember(this, isDark) { tepSystemColors(this, isDark) }
            MaterialTheme(colorScheme = systemColors) {
                val bgArgb = MaterialTheme.colorScheme.background.toArgb()
                DisposableEffect(useDarkBars, bgArgb) {
                    val style = if (useDarkBars) {
                        SystemBarStyle.dark(AndroidColor.TRANSPARENT)
                    } else {
                        SystemBarStyle.light(AndroidColor.TRANSPARENT, AndroidColor.TRANSPARENT)
                    }
                    enableEdgeToEdge(statusBarStyle = style, navigationBarStyle = style)
                    TepCaptionAppearance.apply(this@TepActivity, bgArgb, useDarkBars, session.store.pageTitle)
                    onDispose {}
                }
                TepPageTitleEffect(
                    store = session.store,
                    ownTitle = ownTitle,
                    bgArgb = bgArgb,
                    useDarkBars = useDarkBars,
                    activity = this@TepActivity,
                )
                Box(modifier = Modifier.fillMaxSize()) {
                    val readyBridge = activeBridge
                    if (readyBridge != null) {
                        Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                            TepComposeHost(store = session.store, bridge = readyBridge, modifier = Modifier.fillMaxSize())
                        }
                    }
                    if (splashVisible) {
                        LaunchSplashOverlay(
                            isContentReady = activeBridge != null,
                            onSettled = { splashSettled = true },
                            onComplete = { splashVisible = false },
                        )
                    }
                }
            }
        }
    }

    private var heldModifiers = 0

    private fun holds(modifiers: Int) {
        if (modifiers == heldModifiers) return
        heldModifiers = modifiers
        session.bridge?.onModifierKeysChanged(modifiers)
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        holds(tepModifierKeys(event))
        return super.dispatchKeyEvent(event)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) TepClipboardExpiry.check(this)
        // Keys that are let go in another window aren't told.
        if (!hasFocus) holds(0)
    }

    override fun onTopResumedActivityChanged(isTopResumedActivity: Boolean) {
        super.onTopResumedActivityChanged(isTopResumedActivity)
        session.bridge?.onWindowActive(isTopResumedActivity)
    }

    override fun onDestroy() {
        foldObserver?.stop()
        foldObserver = null
        super.onDestroy()
    }

    override fun onProvideAssistContent(outContent: AssistContent) {
        super.onProvideAssistContent(outContent)
        provideAssistContentUri()?.let { outContent.webUri = it }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // "New Window" on a desktop: an activity in front gets it, being `singleTop` for links to the running app.
        if (intent.action == Intent.ACTION_MAIN && intent.flags and Intent.FLAG_ACTIVITY_MULTIPLE_TASK != 0) {
            session.bridge?.onAnotherWindow()
            return
        }
        setIntent(intent)
        openLink(intent)
    }

    /**
     * A link that comes while something of Android's covers the app, such as the share sheet, starts the activity again
     * on top of that. The one below gets the link instead, and what covers it goes.
     */
    private fun handsOnLink(): Boolean {
        if (intent.action != Intent.ACTION_VIEW || isTaskRoot) return false
        val task = getSystemService(ActivityManager::class.java).appTasks.mapNotNull { it.taskInfo }.find {
            @Suppress("DEPRECATION")
            it.id == taskId
        }
        if (task?.baseActivity != componentName) return false
        finish()
        startActivity(Intent(intent).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP))
        return true
    }

    private fun openLink(intent: Intent) {
        if (TepNotifications.open(intent)) return
        val link = intent.data?.takeIf { intent.action == Intent.ACTION_VIEW } ?: return
        val bridge = session.bridge ?: return
        when (link.scheme) {
            "content" -> openFromOtherApp(applicationContext, link, bridge)
            // Android stopped other apps from sending these in version 7: one could name the app's own files.
            "file" -> Log.w("TepUI", "Not opened, as it is no content link: $link")
            else -> bridge.deliverOpenUrl(link.toString())
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        val state = session.store.sceneState ?: return
        // Android ends an app whose saved state is too large, about 1 MB with everything else in it.
        if (state.length <= MAX_SCENE_STATE) {
            outState.putString(SCENE_STATE, state)
        } else {
            Log.w("TepUI", "@SceneStorage has ${state.length} characters, too many to keep. Use a file for large data.")
        }
    }

    private companion object {
        const val SCENE_STATE = "dev.tepui.sceneState"
        const val MAX_SCENE_STATE = 200_000
    }

    override fun onProvideKeyboardShortcuts(data: MutableList<KeyboardShortcutGroup>?, menu: Menu?, deviceId: Int) {
        super.onProvideKeyboardShortcuts(data, menu, deviceId)
        data?.addAll(buildAndroidKeyboardShortcutGroups(session.store))
    }
}

/** A window that `openWindow` opened. Its intent names the library, as Android can start an ended app with it. */
open class TepWindowActivity : TepActivity() {
    override val libraryName get() = intent.getStringExtra(TepMultiWindowLauncher.LIBRARY).orEmpty()
    override val sessionFactory get() = intent.getStringExtra(TepMultiWindowLauncher.FACTORY) ?: super.sessionFactory
}

/**
 * Isolates [TepStore.pageTitle] reads into a leaf composable so page title changes during
 * navigation or tab switches never recompose [MaterialTheme] or [TepComposeHost].
 */
@Composable
private fun TepPageTitleEffect(
    store: TepStore,
    ownTitle: CharSequence?,
    bgArgb: Int,
    useDarkBars: Boolean,
    activity: TepActivity,
) {
    val pageTitle = store.pageTitle
    LaunchedEffect(pageTitle, bgArgb, useDarkBars) {
        TepCaptionAppearance.apply(activity, bgArgb, useDarkBars, pageTitle)
        // For screen readers, and for the list of recent apps.
        if (pageTitle == null && activity.title == ownTitle) return@LaunchedEffect
        activity.title = pageTitle ?: ownTitle
        TepCaptionAppearance.name(activity, bgArgb, pageTitle)
    }
}
