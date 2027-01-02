package dev.tepui.android

import android.app.Activity
import android.content.Intent
import android.view.KeyEvent as AndroidKeyEvent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.input.key.KeyEvent
import androidx.compose.ui.input.pointer.PointerButtons
import androidx.compose.ui.input.pointer.PointerEvent
import androidx.compose.ui.input.pointer.PointerEventType
import androidx.compose.ui.input.pointer.PointerId
import androidx.compose.ui.input.pointer.PointerInputChange
import androidx.compose.ui.input.pointer.PointerType
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performMouseInput
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.test.swipeRight
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class TepDesktopWindowAndInputTest {

    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun foldSnapshotResolvesBookTabletopAndFlat() {
        val book = resolveTepFoldSnapshot(
            isHalfOpened = true,
            isSeparating = true,
            isVertical = true,
            leftPx = 1038,
            topPx = 0,
            rightPx = 1050,
            bottomPx = 2152,
            density = 2.0,
        )
        assertEquals(TepFoldSnapshot.POSTURE_BOOK, book.posture)
        assertEquals(519.0, book.hingeStartDp, 0.01)
        assertEquals(525.0, book.hingeEndDp, 0.01)

        val tabletop = resolveTepFoldSnapshot(
            isHalfOpened = true,
            isSeparating = true,
            isVertical = false,
            leftPx = 0,
            topPx = 920,
            rightPx = 2208,
            bottomPx = 920,
            density = 2.0,
        )
        assertEquals(TepFoldSnapshot.POSTURE_TABLETOP, tabletop.posture)
        assertEquals(460.0, tabletop.hingeStartDp, 0.01)

        val flat = resolveTepFoldSnapshot(
            isHalfOpened = false,
            isSeparating = false,
            isVertical = true,
            leftPx = 1038,
            topPx = 0,
            rightPx = 1038,
            bottomPx = 2152,
            density = 2.0,
        )
        assertEquals(TepFoldSnapshot.FLAT, flat)
    }

    /** Android 9 would show the home screen. Later ones go to the app's other window by themselves. */
    @Suppress("DEPRECATION") // `taskId` of a task came with API 29
    @Test
    @Config(sdk = [28])
    fun aWindowThatClosesLeavesTheAppsOther() {
        val controller = Robolectric.buildActivity(Activity::class.java).setup()
        val activity = controller.get()
        val tasks = listOf(activity.taskId, activity.taskId + 1).map { id ->
            org.robolectric.shadows.ShadowAppTask.newInstance().also { task ->
                org.robolectric.Shadows.shadowOf(task).setTaskInfo(android.app.ActivityManager.RecentTaskInfo().also { it.id = id })
            }
        }
        val manager = activity.getSystemService(android.app.ActivityManager::class.java)
        org.robolectric.Shadows.shadowOf(manager).setAppTasks(tasks)
        fun cameForward() = tasks.map { org.robolectric.Shadows.shadowOf(it).hasMovedToFront() }
        controller.windowFocusChanged(false)
        TepHostCommand.Finish.run(activity)
        assertEquals("one that another window closes", listOf(false, false), cameForward())
        controller.windowFocusChanged(true)
        TepHostCommand.Finish.run(activity)
        assertEquals(listOf(false, true), cameForward())
        assertTrue(activity.isFinishing)
    }

    @Test
    fun aWindowIsNamedByItsPage() {
        val store = TepStore()
        fun tell(title: String) = store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [{ "op": "pageTitle", "text": $title }] }""")
        tell("\"Notes\"")
        assertEquals("Notes", store.pageTitle)
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        fun name(): String? =
            org.robolectric.util.ReflectionHelpers.getField<android.app.ActivityManager.TaskDescription?>(activity, "mTaskDescription")?.label
        TepCaptionAppearance.name(activity, 0, store.pageTitle)
        assertEquals("Notes", name())
        // The caption's colors don't take the name away.
        TepCaptionAppearance.apply(activity, 0, isDark = true, name = store.pageTitle)
        assertEquals("Notes", name())
        tell("null")
        TepCaptionAppearance.name(activity, 0, store.pageTitle)
        assertEquals(null, name())
    }

    @Test
    fun aWindowHasItsSceneAndValueAsAddress() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        fun intent(value: String?, isNew: Boolean = false) =
            TepMultiWindowLauncher.intent(activity, "Garden", "create", "work space", value, isNew)
        val value = """{"name":"a&b = ü"}"""
        assertEquals("work space" to value, TepMultiWindowLauncher.scene(intent(value)))
        assertEquals("work space" to null, TepMultiWindowLauncher.scene(intent(null)))
        assertEquals(null, TepMultiWindowLauncher.scene(Intent(Intent.ACTION_VIEW, android.net.Uri.parse("app://scene/x"))))
        assertEquals(0, intent(value).flags and Intent.FLAG_ACTIVITY_MULTIPLE_TASK)
        assertTrue(intent(null, isNew = true).flags and Intent.FLAG_ACTIVITY_MULTIPLE_TASK != 0)
    }

    @Test
    fun storeParsesNativeViewPropsOpenWindowAndSetFullscreen() {
        val store = TepStore()
        val commands = mutableListOf<TepHostCommand>()
        store.onHostCommand = { commands.add(it) }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                {
                  "op": "create",
                  "handle": 1,
                  "widget": {
                    "kind": "nativeHost",
                    "nativeViewType": "CustomSurface",
                    "nativeViewData": { "theme": "slate" }
                  }
                },
                { "op": "setRoot", "handle": 1 },
                { "op": "openWindow", "text": "detail", "payload": "doc-9" },
                { "op": "setFullscreen", "boolValue": true }
              ]
            }
            """.trimIndent(),
        )

        assertEquals("CustomSurface", store.nodes[1L]?.nativeViewType)
        assertEquals(mapOf("theme" to "slate"), store.nodes[1L]?.nativeViewData)
        assertEquals(2, commands.size)
        assertEquals(TepHostCommand.OpenWindow("detail", "doc-9"), commands[0])
        assertEquals(TepHostCommand.SetFullscreen(true), commands[1])
    }

    @Test
    @Config(qualifiers = "w1280dp-h800dp")
    fun splitViewAndTextFieldRenderOnDesktopViewport() {
        val store = TepStore()
        val recorded = mutableListOf<String>()
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) {}
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) { recorded.add(value) }
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "hSplitView" } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Leading Pane" } },
                { "op": "create", "handle": 3, "widget": { "kind": "textField", "text": "Initial", "isMultiline": true } },
                { "op": "setChildren", "handle": 1, "children": [2, 3] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            TepComposeHost(store = store, bridge = bridge)
        }

        composeRule.onNodeWithText("Leading Pane").assertIsDisplayed()
        composeRule.onNodeWithText("Initial").assertIsDisplayed()
        assertNotEquals(null, store.rootHandle)
        assertTrue(recorded.isEmpty())
    }

    @Test
    fun desktopPointerClassificationCoversMouseTrackpadAndExcludesTouchAndStylus() {
        val noButtons = PointerButtons(0)
        val primaryButton = PointerButtons(android.view.MotionEvent.BUTTON_PRIMARY)

        assertTrue(
            "Mouse must classify as desktop pointer",
            tepIsDesktopPointer(listOf(PointerType.Mouse), primaryButton, PointerEventType.Press),
        )
        assertTrue(
            "Trackpad TOOL_TYPE_FINGER + BUTTON_PRIMARY must classify as desktop pointer",
            tepIsDesktopPointer(listOf(PointerType.Touch), primaryButton, PointerEventType.Press),
        )
        assertTrue(
            "Trackpad TOOL_TYPE_FINGER hover Enter must classify as desktop pointer",
            tepIsDesktopPointer(listOf(PointerType.Touch), noButtons, PointerEventType.Enter),
        )
        assertFalse(
            "Touchscreen finger without buttons must stay touch",
            tepIsDesktopPointer(listOf(PointerType.Touch), noButtons, PointerEventType.Press),
        )
        assertFalse(
            "Stylus must stay distinct from desktop pointer",
            tepIsDesktopPointer(listOf(PointerType.Stylus), primaryButton, PointerEventType.Press),
        )
    }

    @Test
    @Config(qualifiers = "w1280dp-h800dp")
    fun helpTooltipShowsOnPointerHoverAndDismissesOnExit() {
        val store = TepStore()
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) {}
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) {}
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                {
                  "op": "create",
                  "handle": 1,
                  "widget": { "kind": "button", "title": "Explained", "helpText": "what it is for" }
                },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            TepComposeHost(store = store, bridge = bridge)
        }

        composeRule.onNodeWithText("Explained").performMouseInput { enter(center) }
        composeRule.mainClock.advanceTimeBy(600L)
        composeRule.waitForIdle()
        composeRule.onNodeWithText("what it is for").assertIsDisplayed()

        composeRule.onNodeWithText("Explained").performMouseInput { exit(Offset(1000f, 1000f)) }
        composeRule.waitForIdle()
        assertTrue(composeRule.onAllNodes(androidx.compose.ui.test.hasText("what it is for")).fetchSemanticsNodes().isEmpty())
    }

    @Test
    @Config(qualifiers = "w1280dp-h800dp")
    fun windowTabsReorderImmediatelyOnPointerAndTouchDrag() {
        val store = TepStore()
        val events = mutableListOf<String>()
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) {}
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) { events.add(value) }
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "body" } },
                {
                  "op": "create",
                  "handle": 1,
                  "widget": {
                    "kind": "group",
                    "gestureKind": "windowTabs",
                    "windowTabs": {
                      "selected": "Ape",
                      "canMove": true,
                      "tabs": [
                        { "key": "Ape", "title": "Ape", "isClosable": true },
                        { "key": "Bee", "title": "Bee", "isClosable": true },
                        { "key": "Cat", "title": "Cat", "isClosable": true }
                      ]
                    }
                  }
                },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            TepComposeHost(store = store, bridge = bridge)
        }

        composeRule.onNodeWithText("Ape").performTouchInput {
            swipeRight(startX = centerX, endX = centerX + 320f, durationMillis = 150L)
        }
        composeRule.waitForIdle()
        assertTrue("Expected immediate touch tab reorder move event, got: $events", events.any { it.startsWith("move Ape ") })

        events.clear()
        composeRule.onNodeWithText("Ape").performMouseInput {
            enter(center)
            press()
            moveTo(Offset(centerX + 320f, centerY), delayMillis = 50L)
            release()
        }
        composeRule.waitForIdle()
        assertTrue("Expected mouse/trackpad tab reorder move event, got: $events", events.any { it.startsWith("move Ape ") })
    }

    @OptIn(ExperimentalTestApi::class)
    @Test
    @Config(qualifiers = "w1280dp-h800dp")
    fun aHeldShortcutRepeatsAsOnAMac() {
        val store = TepStore()
        var clicks = 0
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) { if (handle == 2L) clicks += 1 }
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) {}
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
                {
                  "op": "create",
                  "handle": 2,
                  "widget": { "kind": "button", "title": "Water", "acceleratorKey": "w", "acceleratorModifiers": ["command"] }
                },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        var rootView: android.view.View? = null
        composeRule.setContent {
            rootView = androidx.compose.ui.platform.LocalView.current
            TepComposeHost(store = store, bridge = bridge)
        }

        val initialDown = AndroidKeyEvent(0L, 0L, AndroidKeyEvent.ACTION_DOWN, AndroidKeyEvent.KEYCODE_W, 0, AndroidKeyEvent.META_CTRL_ON)
        val repeatDown1 = AndroidKeyEvent(0L, 50L, AndroidKeyEvent.ACTION_DOWN, AndroidKeyEvent.KEYCODE_W, 1, AndroidKeyEvent.META_CTRL_ON)
        val repeatDown2 = AndroidKeyEvent(0L, 100L, AndroidKeyEvent.ACTION_DOWN, AndroidKeyEvent.KEYCODE_W, 2, AndroidKeyEvent.META_CTRL_ON)
        composeRule.onNodeWithText("Water").performKeyInput {
            keyDown(androidx.compose.ui.input.key.Key.CtrlLeft)
            keyUp(androidx.compose.ui.input.key.Key.CtrlLeft)
        }
        composeRule.runOnIdle {
            val view = requireNotNull(rootView)
            view.requestFocus()
            view.dispatchKeyEvent(initialDown)
            view.dispatchKeyEvent(repeatDown1)
            view.dispatchKeyEvent(repeatDown2)
        }
        composeRule.waitForIdle()
        assertEquals(3, clicks)
    }

    @Test
    @Config(qualifiers = "w1280dp-h800dp")
    fun desktopNavigationBarPlacesLeadingToolbarBeforeTitle() {
        val store = TepStore()
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) {}
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) {}
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } },
                { "op": "create", "handle": 2, "widget": { "kind": "toolbar", "navigationTitle": "Preferences" } },
                { "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Close", "toolbarPlacement": "navigationBarLeading" } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Body" } },
                { "op": "setChildren", "handle": 2, "children": [3, 4] },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            TepComposeHost(store = store, bridge = bridge)
        }
        composeRule.waitForIdle()

        val closeBounds = composeRule.onNodeWithText("Close").fetchSemanticsNode().boundsInRoot
        val titleBounds = composeRule.onNodeWithText("Preferences").fetchSemanticsNode().boundsInRoot
        assertTrue(
            "Expected leading toolbar button ($closeBounds) to sit left of title ($titleBounds)",
            closeBounds.left < titleBounds.left,
        )
    }

    @Test
    @Config(qualifiers = "w1280dp-h800dp")
    fun desktopSearchBarCentersOverGroupedForm() {
        val store = TepStore()
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) {}
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) {}
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "searchBar", "placeholder": "Find option" } },
                { "op": "create", "handle": 2, "widget": { "kind": "form" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Option A" } },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            TepComposeHost(store = store, bridge = bridge)
        }
        composeRule.waitForIdle()

        val searchNode = composeRule.onNodeWithText("Find option").fetchSemanticsNode()
        val formItemNode = composeRule.onNodeWithText("Option A").fetchSemanticsNode()
        assertTrue(
            "Expected desktop search field over a grouped form (${searchNode.boundsInRoot}) to align with the centered form (${formItemNode.boundsInRoot})",
            searchNode.boundsInRoot.left >= formItemNode.boundsInRoot.left - 32f,
        )
    }

    private class CustomSecondaryWindowActivity : TepWindowActivity()

    @Test
    fun multiWindowLauncherTargetsCustomSecondaryActivityClass() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val intent = TepMultiWindowLauncher.intent(
            context = activity,
            library = "DemoLib",
            factory = "demo_create",
            sceneId = "main",
            value = null,
            isNew = true,
            activityClass = CustomSecondaryWindowActivity::class.java,
        )
        assertEquals(CustomSecondaryWindowActivity::class.java.name, intent.component?.className)
        assertEquals("main" to null, TepMultiWindowLauncher.scene(intent))
    }

    @Test
    @OptIn(ExperimentalTestApi::class)
    @Config(qualifiers = "w1280dp-h800dp")
    fun menuDropdownDismissesImmediatelyOnEscape() {
        val store = TepStore()
        val bridge = object : TepEventBridge {
            override fun onClick(handle: Long) {}
            override fun onBoolChanged(handle: Long, value: Boolean) {}
            override fun onTextChanged(handle: Long, value: String) {}
            override fun onDoubleChanged(handle: Long, value: Double) {}
            override fun onSelectionChanged(handle: Long, index: Int) {}
            override fun onFocusChanged(handle: Long, isFocused: Boolean) {}
        }

        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "menu", "title": "Actions" } },
                { "op": "create", "handle": 2, "widget": { "kind": "button", "title": "Export CSV" } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            TepComposeHost(store = store, bridge = bridge)
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Actions").performTouchInput { down(center); up() }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Export CSV").assertIsDisplayed()

        composeRule.onNodeWithText("Export CSV").performKeyInput {
            pressKey(androidx.compose.ui.input.key.Key.Escape)
        }
        composeRule.waitForIdle()
        assertEquals(0, composeRule.onAllNodes(androidx.compose.ui.test.hasText("Export CSV")).fetchSemanticsNodes().size)
    }
}
