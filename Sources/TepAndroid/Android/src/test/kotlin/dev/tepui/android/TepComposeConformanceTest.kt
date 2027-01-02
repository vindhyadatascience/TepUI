package dev.tepui.android

import androidx.compose.runtime.key
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.geometry.Offset
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.unit.Density
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.runtime.setValue
import androidx.compose.runtime.getValue
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.unit.DpRect
import org.robolectric.annotation.GraphicsMode
import androidx.compose.ui.text.TextLayoutResult
import androidx.compose.ui.text.input.ImeAction
import org.junit.Assert.assertFalse
import androidx.compose.ui.test.performMouseInput
import androidx.compose.ui.test.rightClick
import androidx.compose.ui.test.doubleClick
import androidx.compose.ui.test.longClick
import androidx.compose.ui.test.swipeUp
import androidx.compose.ui.test.swipeDown
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.isHeading
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipe
import androidx.compose.ui.test.click
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsNotDisplayed
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertWidthIsAtLeast
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.getAlignmentLinePosition
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.onLast
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.performMultiModalInput
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.requestFocus
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.test.withKeyDown
import androidx.compose.ui.unit.dp
import androidx.compose.ui.test.hasScrollAction
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import kotlin.math.abs

/**
 * Automated multi-viewport Robolectric + Jetpack Compose UI conformance harness exercising
 * [TepComposeHost] across:
 * - Phone (`w360dp-h800dp`)
 * - Tablet (`w860dp-h800dp`)
 * - Android Desktop / Chromebook (`w1280dp-h800dp` and `w1400dp-h900dp`)
 *
 * Verifies real measured layout bounds, `>= 48dp` minimum touch targets, adaptive navigation/split/
 * presentation chrome, live `sizeClass` sync, hardware keyboard shortcuts + text-input focus guard,
 * immediate modal `Esc` dismissal, `Table` keyboard navigation (`table.keyboard`), live Light/Dark
 * theme switching, and drag-and-drop wiring headlessly in CI.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
class TepComposeConformanceTest {

    @get:Rule
    val composeRule = createComposeRule()

    internal open class RecordingBridge : TepEventBridge {
        val clicks = mutableListOf<Long>()
        val boolChanges = mutableListOf<Pair<Long, Boolean>>()
        val textChanges = mutableListOf<Pair<Long, String>>()
        val doubleChanges = mutableListOf<Pair<Long, Double>>()
        val selectionChanges = mutableListOf<Pair<Long, Int>>()
        val focusChanges = mutableListOf<Pair<Long, Boolean>>()
        val drops = mutableListOf<Pair<Long, List<String>>>()
        val hoverChanges = mutableListOf<Pair<Long, Boolean>>()
        val sizeChanges = mutableListOf<Triple<Long, Double, Double>>()
        val windowSizes = mutableListOf<Pair<Double, Double>>()
        val pinches = mutableListOf<Triple<String, Double, Double>>()

        override fun onMagnification(handle: Long, phase: String, scale: Double, rotation: Double, startX: Double, startY: Double) {
            pinches += Triple(phase, scale, rotation)
        }

        override fun onClick(handle: Long) {
            clicks += handle
        }

        override fun onBoolChanged(handle: Long, value: Boolean) {
            boolChanges += handle to value
            onBool?.invoke(handle, value)
        }

        /** What the app does at once. */
        var onBool: ((Long, Boolean) -> Unit)? = null

        override fun onTextChanged(handle: Long, value: String) {
            textChanges += handle to value
        }

        override fun onDoubleChanged(handle: Long, value: Double) {
            doubleChanges += handle to value
        }

        override fun onSelectionChanged(handle: Long, index: Int) {
            selectionChanges += handle to index
        }

        override fun onFocusChanged(handle: Long, isFocused: Boolean) {
            focusChanges += handle to isFocused
        }

        override fun onDrop(handle: Long, items: List<String>) {
            drops += handle to items
        }

        override fun onHoverChanged(handle: Long, isHovering: Boolean) {
            hoverChanges += handle to isHovering
        }

        val positions = mutableMapOf<Long, Pair<Double, Double>>()
        val longPresses = mutableListOf<Long>()
        val clickPlaces = mutableListOf<Triple<Long, Double, Double>>()
        val drags = mutableListOf<Pair<String, List<Double>>>()
        val accessibilityActions = mutableListOf<Pair<Int, Boolean>>()

        override fun onAccessibilityAction(handle: Long, index: Int, increments: Boolean) {
            accessibilityActions += index to increments
        }

        val hoverPlaces = mutableListOf<Pair<Double, Double>>()

        override fun onHoverAt(handle: Long, xDp: Double, yDp: Double) {
            hoverPlaces += xDp to yDp
        }

        override fun onLongPress(handle: Long) { longPresses += handle }
        val keyPresses = mutableListOf<Pair<Long, String>>()
        val keyPhases = mutableListOf<Int>()
        override fun onKeyPress(handle: Long, key: String, modifiers: Int, phase: Int, typed: String?) { keyPhases.add(phase); keyPresses += handle to key }
        override fun onClickAt(handle: Long, xDp: Double, yDp: Double) {
            clickPlaces += Triple(handle, xDp, yDp)
            onClick(handle)
        }

        override fun onDrag(handle: Long, phase: String, startX: Double, startY: Double, x: Double, y: Double) {
            drags += phase to listOf(startX, startY, x, y)
        }

        override fun onPositionChanged(handle: Long, xDp: Double, yDp: Double) {
            positions[handle] = xDp to yDp
        }

        /** The handle and the size asked for, with the answer. */
        val answers = mutableMapOf<Triple<Long, Double?, Double>, Pair<Double, Double>>()

        override fun onSizeAnswered(handle: Long, askedWidth: Double?, askedHeight: Double, width: Double, height: Double) {
            answers[Triple(handle, askedWidth, askedHeight)] = width to height
        }

        override fun onSizeChanged(handle: Long, widthDp: Double, heightDp: Double) {
            sizeChanges += Triple(handle, widthDp, heightDp)
        }

        val chosenFiles = mutableListOf<Triple<Long, List<TepChosenFile>, String?>>()

        override fun onFilesChosen(id: Long, files: List<TepChosenFile>, error: String?) {
            chosenFiles += Triple(id, files, error)
        }

        override fun setViewportSize(widthDp: Double, heightDp: Double) {
            windowSizes += widthDp to heightDp
        }
    }

    // MARK: - 1. Layout & Spacer Bounds (layout.*) across Phone, Tablet & Desktop

    private fun runLayoutConformanceAssertions(expectedHorizontalRegular: Boolean, minRowWidthDp: Float) {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "scrollView", "scrollAxes": "vertical" } },
                { "op": "create", "handle": 2, "widget": { "kind": "vStack", "horizontalAlignment": "leading", "spacing": 16.0, "padding": { "top": 16, "leading": 16, "bottom": 16, "trailing": 16 } } },

                { "op": "create", "handle": 10, "widget": { "kind": "hStack", "fillMaxWidth": true, "accessibilityIdentifier": "row.pushTrailing" } },
                { "op": "create", "handle": 11, "widget": { "kind": "text", "text": "Leading" } },
                { "op": "create", "handle": 12, "widget": { "kind": "spacer" } },
                { "op": "create", "handle": 13, "widget": { "kind": "text", "text": "Trailing" } },
                { "op": "setChildren", "handle": 10, "children": [11, 12, 13] },

                { "op": "create", "handle": 20, "widget": { "kind": "hStack", "fillMaxWidth": true, "accessibilityIdentifier": "row.centerBetween" } },
                { "op": "create", "handle": 21, "widget": { "kind": "spacer" } },
                { "op": "create", "handle": 22, "widget": { "kind": "text", "text": "Centered by spacers" } },
                { "op": "create", "handle": 23, "widget": { "kind": "spacer" } },
                { "op": "setChildren", "handle": 20, "children": [21, 22, 23] },

                { "op": "create", "handle": 30, "widget": { "kind": "hStack", "spacing": 8.0, "fillMaxWidth": true } },
                { "op": "create", "handle": 31, "widget": { "kind": "text", "text": "Name" } },
                { "op": "create", "handle": 32, "widget": { "kind": "textField", "placeholder": "Flexible field", "accessibilityIdentifier": "field.flex" } },
                { "op": "setChildren", "handle": 30, "children": [31, 32] },

                { "op": "create", "handle": 40, "widget": { "kind": "hStack", "spacing": 8.0, "fillMaxWidth": true } },
                { "op": "create", "handle": 41, "widget": { "kind": "button", "title": "Half A", "fillMaxWidth": true, "accessibilityIdentifier": "btn.halfA" } },
                { "op": "create", "handle": 42, "widget": { "kind": "button", "title": "Half B", "fillMaxWidth": true, "accessibilityIdentifier": "btn.halfB" } },
                { "op": "setChildren", "handle": 40, "children": [41, 42] },

                { "op": "create", "handle": 50, "widget": { "kind": "hStack", "spacing": 0.0, "width": 160.0, "accessibilityIdentifier": "row.minLength" } },
                { "op": "create", "handle": 51, "widget": { "kind": "text", "text": "Cramped label that is wide" } },
                { "op": "create", "handle": 52, "widget": { "kind": "spacer", "minLength": 40.0 } },
                { "op": "create", "handle": 53, "widget": { "kind": "text", "text": "B" } },
                { "op": "setChildren", "handle": 50, "children": [51, 52, 53] },

                { "op": "create", "handle": 60, "widget": { "kind": "vStack", "height": 160.0, "accessibilityIdentifier": "col.pushFooter" } },
                { "op": "create", "handle": 61, "widget": { "kind": "text", "text": "Top" } },
                { "op": "create", "handle": 62, "widget": { "kind": "spacer" } },
                { "op": "create", "handle": 63, "widget": { "kind": "text", "text": "Footer" } },
                { "op": "setChildren", "handle": 60, "children": [61, 62, 63] },

                { "op": "create", "handle": 70, "widget": { "kind": "text", "text": "Framed center", "width": 220.0, "height": 60.0, "padding": { "top": 8, "leading": 8, "bottom": 8, "trailing": 8 }, "paddingInsideFrame": true, "frameHorizontalAlignment": "center", "frameVerticalAlignment": "center", "accessibilityIdentifier": "frame.center" } },
                { "op": "create", "handle": 71, "widget": { "kind": "text", "text": "Framed leading", "width": 220.0, "height": 40.0, "frameHorizontalAlignment": "leading", "frameVerticalAlignment": "center", "accessibilityIdentifier": "frame.leading" } },

                { "op": "setChildren", "handle": 2, "children": [10, 20, 30, 40, 50, 60, 70, 71] },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        // Verify live window sizeClass sync
        assertEquals("The app is told of the window's size once", 1, bridge.windowSizes.size)
        assertEquals(expectedHorizontalRegular, bridge.windowSizes.last().first >= 600)

        // layout.spacer.push-trailing
        val rowPush = composeRule.onNodeWithTag("row.pushTrailing").getUnclippedBoundsInRoot()
        val leading = composeRule.onNodeWithText("Leading").getUnclippedBoundsInRoot()
        val trailing = composeRule.onNodeWithText("Trailing").getUnclippedBoundsInRoot()
        assertTrue("Row width ${rowPush.right - rowPush.left} < $minRowWidthDp", (rowPush.right - rowPush.left).value >= minRowWidthDp)
        assertTrue("Leading should start at row leading edge", abs(leading.left.value - rowPush.left.value) <= 4f)
        assertTrue("Trailing should end at row trailing edge", abs(trailing.right.value - rowPush.right.value) <= 4f)
        assertTrue("Spacer should separate Leading and Trailing", (trailing.left - leading.right).value >= 80f)

        // layout.spacer.center-between
        val rowCenter = composeRule.onNodeWithTag("row.centerBetween").getUnclippedBoundsInRoot()
        val centered = composeRule.onNodeWithText("Centered by spacers").getUnclippedBoundsInRoot()
        val rowCenterX = (rowCenter.left.value + rowCenter.right.value) / 2f
        val textCenterX = (centered.left.value + centered.right.value) / 2f
        assertTrue("Centered text off-center: row=$rowCenterX text=$textCenterX", abs(rowCenterX - textCenterX) <= 6f)

        // layout.flexible.textfield-fills-row
        val nameBounds = composeRule.onNodeWithText("Name").getUnclippedBoundsInRoot()
        val fieldBounds = composeRule.onNodeWithTag("field.flex").getUnclippedBoundsInRoot()
        assertTrue("TextField should start after label", fieldBounds.left.value >= nameBounds.right.value)
        assertTrue("TextField should fill remaining row width", (fieldBounds.right - fieldBounds.left).value >= minRowWidthDp - 120f)

        // layout.flexible.equal-max-width
        val halfA = composeRule.onNodeWithTag("btn.halfA").getUnclippedBoundsInRoot()
        val halfB = composeRule.onNodeWithTag("btn.halfB").getUnclippedBoundsInRoot()
        val widthA = (halfA.right - halfA.left).value
        val widthB = (halfB.right - halfB.left).value
        assertTrue("Half A ($widthA) and Half B ($widthB) should be equal width", abs(widthA - widthB) <= 4f)
        assertTrue("Combined buttons should fill row", widthA + widthB >= minRowWidthDp - 20f)

        // layout.spacer.min-length
        val minRow = composeRule.onNodeWithTag("row.minLength").getUnclippedBoundsInRoot()
        val cramped = composeRule.onNodeWithText("Cramped label that is wide").getUnclippedBoundsInRoot()
        val tailB = composeRule.onNodeWithText("B").getUnclippedBoundsInRoot()
        assertTrue("Row should stay within 160dp", (minRow.right - minRow.left).value <= 162f)
        assertTrue("Gap before B should be >= 40dp, was ${(tailB.left - cramped.right).value}", (tailB.left - cramped.right).value >= 38f)

        // layout.spacer.push-footer
        val topBounds = composeRule.onNodeWithText("Top").getUnclippedBoundsInRoot()
        val footerBounds = composeRule.onNodeWithText("Footer").getUnclippedBoundsInRoot()
        assertTrue("Footer bottom should sit ~160dp below Top top", abs((footerBounds.bottom - topBounds.top).value - 160f) <= 6f)

        // layout.frame.center & layout.frame.alignment
        val frameCenter = composeRule.onNodeWithTag("frame.center").getUnclippedBoundsInRoot()
        assertTrue("Frame center width should be ~220dp", abs((frameCenter.right - frameCenter.left).value - 220f) <= 4f)
        assertTrue("Frame center height should be ~60dp", abs((frameCenter.bottom - frameCenter.top).value - 60f) <= 4f)
        val frameLeading = composeRule.onNodeWithTag("frame.leading").getUnclippedBoundsInRoot()
        assertTrue("Frame leading width should be ~220dp", abs((frameLeading.right - frameLeading.left).value - 220f) <= 4f)
        assertTrue("Frame leading height should be ~40dp", abs((frameLeading.bottom - frameLeading.top).value - 40f) <= 4f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun layoutConformancePhone360dp() {
        runLayoutConformanceAssertions(expectedHorizontalRegular = false, minRowWidthDp = 300f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w860dp-h800dp-mdpi")
    fun layoutConformanceTablet860dp() {
        runLayoutConformanceAssertions(expectedHorizontalRegular = true, minRowWidthDp = 800f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun layoutConformanceDesktop1280dp() {
        runLayoutConformanceAssertions(expectedHorizontalRegular = true, minRowWidthDp = 1200f)
    }

    // MARK: - 2. Grids & Virtualized Table (grid.*, table.*) across Tablet & Desktop + Compact Phone

    private fun runGridAndTableConformanceAssertions(isCompactPhone: Boolean) {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "horizontalAlignment": "leading", "spacing": 12.0, "padding": { "top": 12, "leading": 12, "bottom": 12, "trailing": 12 } } },

                { "op": "create", "handle": 10, "widget": { "kind": "grid", "spacing": 6.0, "gridHorizontalSpacing": 12.0 } },
                { "op": "create", "handle": 11, "widget": { "kind": "gridRow" } },
                { "op": "create", "handle": 12, "widget": { "kind": "text", "text": "Key" } },
                { "op": "create", "handle": 13, "widget": { "kind": "text", "text": "Value" } },
                { "op": "setChildren", "handle": 11, "children": [12, 13] },
                { "op": "create", "handle": 14, "widget": { "kind": "divider" } },
                { "op": "create", "handle": 15, "widget": { "kind": "gridRow" } },
                { "op": "create", "handle": 16, "widget": { "kind": "text", "text": "A much longer key" } },
                { "op": "create", "handle": 17, "widget": { "kind": "text", "text": "1" } },
                { "op": "setChildren", "handle": 15, "children": [16, 17] },
                { "op": "setChildren", "handle": 10, "children": [11, 14, 15] },

                { "op": "create", "handle": 20, "widget": { "kind": "lazyVGrid", "width": 300.0, "spacing": 8.0, "gridHorizontalSpacing": 8.0, "gridColumnSpecs": ["flexible:10:inf", "flexible:10:inf", "flexible:10:inf"] } },
                { "op": "create", "handle": 21, "widget": { "kind": "text", "text": "Cell 1" } },
                { "op": "create", "handle": 22, "widget": { "kind": "text", "text": "Cell 2" } },
                { "op": "create", "handle": 23, "widget": { "kind": "text", "text": "Cell 3" } },
                { "op": "create", "handle": 24, "widget": { "kind": "text", "text": "Cell 4" } },
                { "op": "setChildren", "handle": 20, "children": [21, 22, 23, 24] },

                { "op": "create", "handle": 30, "widget": { "kind": "lazyVGrid", "width": 300.0, "spacing": 8.0, "gridHorizontalSpacing": 8.0, "gridColumnSpecs": ["adaptive:80:inf"] } },
                { "op": "create", "handle": 31, "widget": { "kind": "text", "text": "Tile 1" } },
                { "op": "create", "handle": 32, "widget": { "kind": "text", "text": "Tile 2" } },
                { "op": "create", "handle": 33, "widget": { "kind": "text", "text": "Tile 3" } },
                { "op": "create", "handle": 34, "widget": { "kind": "text", "text": "Tile 4" } },
                { "op": "setChildren", "handle": 30, "children": [31, 32, 33, 34] },

                { "op": "create", "handle": 40, "widget": {
                    "kind": "table",
                    "height": 260.0,
                    "columnTitles": ["Name", "Size", "Kind"],
                    "sortColumnIndex": 0,
                    "sortAscending": true,
                    "tableColumnWidths": [0.0, 90.0, 0.0],
                    "tableColumnIDs": ["name", "size", "kind"],
                    "tableColumnTitles": ["Name", "Size", "Kind"],
                    "tableColumnShown": [true, true, true],
                    "tableSelectionMode": "single",
                    "totalRowCount": 1000,
                    "visibleRowStart": 0,
                    "visibleRowEnd": 5,
                    "accessibilityIdentifier": "table.main"
                } },
                { "op": "create", "handle": 41, "widget": { "kind": "tableRow" } },
                { "op": "create", "handle": 411, "widget": { "kind": "text", "text": "Item 0" } },
                { "op": "create", "handle": 412, "widget": { "kind": "text", "text": "0 KB" } },
                { "op": "create", "handle": 413, "widget": { "kind": "text", "text": "Doc" } },
                { "op": "setChildren", "handle": 41, "children": [411, 412, 413] },

                { "op": "create", "handle": 42, "widget": { "kind": "tableRow" } },
                { "op": "create", "handle": 421, "widget": { "kind": "text", "text": "Item 1" } },
                { "op": "create", "handle": 422, "widget": { "kind": "text", "text": "37 KB" } },
                { "op": "create", "handle": 423, "widget": { "kind": "text", "text": "Image" } },
                { "op": "setChildren", "handle": 42, "children": [421, 422, 423] },

                { "op": "create", "handle": 43, "widget": { "kind": "tableRow" } },
                { "op": "create", "handle": 431, "widget": { "kind": "text", "text": "Item 2" } },
                { "op": "create", "handle": 432, "widget": { "kind": "text", "text": "74 KB" } },
                { "op": "create", "handle": 433, "widget": { "kind": "text", "text": "Archive" } },
                { "op": "setChildren", "handle": 43, "children": [431, 432, 433] },

                { "op": "setChildren", "handle": 40, "children": [41, 42, 43] },
                { "op": "setChildren", "handle": 1, "children": [10, 20, 30, 40] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        // grid.columns-align
        val valueBounds = composeRule.onNodeWithText("Value").getUnclippedBoundsInRoot()
        val oneBounds = composeRule.onNodeWithText("1").getUnclippedBoundsInRoot()
        assertTrue("Grid column 2 should align across rows", abs(valueBounds.left.value - oneBounds.left.value) <= 4f)

        // grid.lazy.flexible-3: Cells 1-3 on first row, Cell 4 wraps
        val c1 = composeRule.onNodeWithText("Cell 1").getUnclippedBoundsInRoot()
        val c2 = composeRule.onNodeWithText("Cell 2").getUnclippedBoundsInRoot()
        val c3 = composeRule.onNodeWithText("Cell 3").getUnclippedBoundsInRoot()
        val c4 = composeRule.onNodeWithText("Cell 4").getUnclippedBoundsInRoot()
        assertTrue("Cell 1 & 2 should share row", abs(c1.top.value - c2.top.value) <= 4f)
        assertTrue("Cell 2 & 3 should share row", abs(c2.top.value - c3.top.value) <= 4f)
        assertTrue("Cell 4 should wrap below Cell 1", c4.top.value > c1.bottom.value)

        // grid.lazy.adaptive: Tiles 1-3 on first row, Tile 4 wraps
        val t1 = composeRule.onNodeWithText("Tile 1").getUnclippedBoundsInRoot()
        val t3 = composeRule.onNodeWithText("Tile 3").getUnclippedBoundsInRoot()
        val t4 = composeRule.onNodeWithText("Tile 4").getUnclippedBoundsInRoot()
        assertTrue("Tile 1 & 3 should share row", abs(t1.top.value - t3.top.value) <= 4f)
        assertTrue("Tile 4 should wrap below Tile 1", t4.top.value > t1.bottom.value)

        // Columns customization button >= 48dp touch target + toggles column:kind
        composeRule.onNodeWithContentDescription("Columns")
            .assertWidthIsAtLeast(48.dp)
            .assertHeightIsAtLeast(48.dp)
            .performClick()
        composeRule.waitForIdle()
        composeRule.onAllNodesWithText("Kind").onLast().performClick()
        composeRule.waitForIdle()
        assertTrue("Expected column:kind toggle", bridge.textChanges.contains(40L to "column:kind"))

        // Header sort click emits doubleChanged(0.0)
        composeRule.onNodeWithText("Name ▲").performClick()
        composeRule.waitForIdle()
        assertTrue("Expected header sort doubleChanged(0.0)", bridge.doubleChanges.contains(40L to 0.0))

        if (isCompactPhone) {
            // Compact phone collapses 3+ column table rows with labeled secondary cells
            composeRule.onAllNodesWithText("Size:").onFirst().assertIsDisplayed()
            composeRule.onAllNodesWithText("Kind:").onFirst().assertIsDisplayed()
        } else {
            // Tablet/Desktop renders full multi-column header with fixed 90dp Size column
            val sizeHeader = composeRule.onNodeWithText("Size").getUnclippedBoundsInRoot()
            assertTrue("Fixed Size column should be ~90dp, was ${(sizeHeader.right - sizeHeader.left).value}", abs((sizeHeader.right - sizeHeader.left).value - 90f) <= 6f)

            // table.keyboard: click row 0, Down twice -> select:2, End -> window:989 + select:999, Space -> selectionChanged(999)
            composeRule.onNodeWithText("Item 0").performClick()
            composeRule.waitForIdle()
            assertTrue("Click row 0 should emit select:0", bridge.textChanges.contains(40L to "select:0"))

            composeRule.onNodeWithTag("table.main").performKeyInput {
                pressKey(Key.DirectionDown)
                pressKey(Key.DirectionDown)
                pressKey(Key.MoveEnd)
                pressKey(Key.Spacebar)
            }
            composeRule.waitForIdle()
            assertTrue("Down 1 -> select:1", bridge.textChanges.contains(40L to "select:1"))
            assertTrue("Down 2 -> select:2", bridge.textChanges.contains(40L to "select:2"))
            assertTrue("End -> window:989", bridge.textChanges.contains(40L to "window:989"))
            assertTrue("End -> select:999", bridge.textChanges.contains(40L to "select:999"))
            assertTrue("Space -> toggle row 999", bridge.selectionChanges.contains(40L to 999))
        }
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun gridAndTableConformancePhone360dp() {
        runGridAndTableConformanceAssertions(isCompactPhone = true)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w860dp-h800dp-mdpi")
    fun gridAndTableConformanceTablet860dp() {
        runGridAndTableConformanceAssertions(isCompactPhone = false)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun gridAndTableConformanceDesktop1280dp() {
        runGridAndTableConformanceAssertions(isCompactPhone = false)
    }

    // MARK: - 3. Presentations (present.*) + Immediate Esc Dismiss across Phone, Tablet & Desktop

    private fun runPresentationConformanceAssertions(isWideViewport: Boolean) {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 10, "widget": { "kind": "alert", "isPresented": false, "alertTitle": "Delete item?", "alertMessage": "This cannot be undone." } },
                { "op": "create", "handle": 11, "widget": { "kind": "button", "title": "Show Alert" } },
                { "op": "create", "handle": 12, "widget": { "kind": "button", "title": "Delete", "buttonRole": "destructive" } },
                { "op": "create", "handle": 13, "widget": { "kind": "button", "title": "Cancel", "buttonRole": "cancel" } },
                { "op": "setChildren", "handle": 10, "children": [11, 12, 13] },

                { "op": "create", "handle": 20, "widget": { "kind": "confirmationDialog", "isPresented": false, "alertTitle": "Choose a color" } },
                { "op": "create", "handle": 21, "widget": { "kind": "button", "title": "Pick Color" } },
                { "op": "create", "handle": 22, "widget": { "kind": "button", "title": "Green" } },
                { "op": "create", "handle": 23, "widget": { "kind": "button", "title": "Cancel", "buttonRole": "cancel" } },
                { "op": "setChildren", "handle": 20, "children": [21, 22, 23] },

                { "op": "create", "handle": 30, "widget": { "kind": "sheet", "isPresented": false } },
                { "op": "create", "handle": 31, "widget": { "kind": "button", "title": "Show Sheet" } },
                { "op": "create", "handle": 32, "widget": { "kind": "vStack", "accessibilityIdentifier": "sheet.body" } },
                { "op": "create", "handle": 33, "widget": { "kind": "text", "text": "Sheet body" } },
                { "op": "setChildren", "handle": 32, "children": [33] },
                { "op": "setChildren", "handle": 30, "children": [31, 32] },

                { "op": "create", "handle": 40, "widget": { "kind": "popover", "isPresented": false } },
                { "op": "create", "handle": 41, "widget": { "kind": "button", "title": "Show Popover" } },
                { "op": "create", "handle": 42, "widget": { "kind": "text", "text": "Popover body", "accessibilityIdentifier": "popover.body" } },
                { "op": "setChildren", "handle": 40, "children": [41, 42] },

                { "op": "setChildren", "handle": 1, "children": [10, 20, 30, 40] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        // present.inline-free: none of the modal bodies appear initially
        composeRule.onNodeWithText("Delete item?").assertDoesNotExist()
        composeRule.onNodeWithText("Choose a color").assertDoesNotExist()
        composeRule.onNodeWithText("Sheet body").assertDoesNotExist()
        composeRule.onNodeWithText("Popover body").assertDoesNotExist()

        // present.alert.actions + present.alert.escape
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":10,"widget":{"kind":"alert","isPresented":true,"alertTitle":"Delete item?","alertMessage":"This cannot be undone."}}]}""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Delete item?").assertIsDisplayed()
        composeRule.onNodeWithText("Delete").performClick()
        assertTrue("Delete action should fire", bridge.clicks.contains(12L))
        composeRule.onNodeWithText("Delete item?").performKeyInput { pressKey(Key.Escape) }
        composeRule.waitForIdle()
        assertTrue("Escape should dismiss alert", bridge.clicks.contains(10L))
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":10,"widget":{"kind":"alert","isPresented":false,"alertTitle":"Delete item?","alertMessage":"This cannot be undone."}}]}""")
        composeRule.waitForIdle()

        // present.confirmation.many-choices
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":20,"widget":{"kind":"confirmationDialog","isPresented":true,"alertTitle":"Choose a color"}}]}""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Choose a color").assertIsDisplayed()
        composeRule.onNodeWithText("Green").assertIsDisplayed()
        if (isWideViewport) {
            composeRule.onNodeWithText("Green").performClick()
        } else {
            composeRule.onNodeWithText("Green").performSemanticsAction(SemanticsActions.OnClick)
        }
        composeRule.waitForIdle()
        assertTrue("Green choice should fire", bridge.clicks.contains(22L))
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":20,"widget":{"kind":"confirmationDialog","isPresented":false,"alertTitle":"Choose a color"}}]}""")
        composeRule.waitForIdle()

        // present.sheet.dismiss + bounded width on wide viewports
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":30,"widget":{"kind":"sheet","isPresented":true}}]}""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Sheet body").assertIsDisplayed()
        if (isWideViewport) {
            val sheetBounds = composeRule.onNodeWithTag("sheet.body").getUnclippedBoundsInRoot()
            assertTrue("Wide sheet should be bounded <= 560dp, was ${(sheetBounds.right - sheetBounds.left).value}", (sheetBounds.right - sheetBounds.left).value <= 560f)
        }
        composeRule.onNodeWithTag("sheet.body").performKeyInput { pressKey(Key.Escape) }
        composeRule.waitForIdle()
        assertTrue("Escape should dismiss sheet", bridge.clicks.contains(30L))
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":30,"widget":{"kind":"sheet","isPresented":false}}]}""")
        composeRule.waitForIdle()

        // present.popover.anchor
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":40,"widget":{"kind":"popover","isPresented":true}}]}""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Popover body").assertIsDisplayed()
        if (isWideViewport) {
            val popBounds = composeRule.onNodeWithTag("popover.body").getUnclippedBoundsInRoot()
            assertTrue("Wide popover should be bounded <= 420dp, was ${(popBounds.right - popBounds.left).value}", (popBounds.right - popBounds.left).value <= 420f)
        }
        composeRule.onNodeWithTag("popover.body").performKeyInput { pressKey(Key.Escape) }
        composeRule.waitForIdle()
        assertTrue("Escape should dismiss popover", bridge.clicks.contains(40L))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun presentationConformancePhone360dp() {
        runPresentationConformanceAssertions(isWideViewport = false)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w860dp-h800dp-mdpi")
    fun presentationConformanceTablet860dp() {
        runPresentationConformanceAssertions(isWideViewport = true)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun presentationConformanceDesktop1280dp() {
        runPresentationConformanceAssertions(isWideViewport = true)
    }

    // MARK: - 4. Adaptive Navigation, 3-Column SplitView & Wide PermanentNavigationDrawer

    @Test
    @Config(sdk = [34], qualifiers = "w1400dp-h900dp-mdpi")
    fun tabViewPromotesToPermanentNavigationDrawerAt1400dp() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "tabView", "tabViewStyle": "automatic", "options": ["Overview", "Controls", "Graphics"], "tabIcons": ["home", "tune", "brush"], "selectedIndex": 0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Overview Pane", "accessibilityIdentifier": "tab.content" } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val navItem = composeRule.onNodeWithText("Controls").getUnclippedBoundsInRoot()
        val pane = composeRule.onNodeWithTag("tab.content").getUnclippedBoundsInRoot()
        assertTrue("PermanentNavigationDrawer should sit to the left of content (${navItem.left} < ${pane.left})", navItem.left.value < pane.left.value)
        assertTrue("PermanentDrawerSheet should be ~240dp wide (${pane.left.value})", pane.left.value >= 220f)
        composeRule.onNodeWithText("Controls").performClick()
        assertTrue("Clicking Controls tab selects index 1", bridge.selectionChanges.contains(1L to 1))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun threeColumnNavigationSplitViewSideBySideAtDesktop1280dp() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationSplitView" } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Sidebar Pane", "navigationTitle": "Folders" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Middle Pane", "navigationTitle": "Messages" } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Detail Pane" } },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val sidebar = composeRule.onNodeWithText("Sidebar Pane").getUnclippedBoundsInRoot()
        val middle = composeRule.onNodeWithText("Middle Pane").getUnclippedBoundsInRoot()
        val detail = composeRule.onNodeWithText("Detail Pane").getUnclippedBoundsInRoot()
        assertTrue("3-column split should place Sidebar < Middle < Detail horizontally", sidebar.right.value <= middle.left.value && middle.right.value <= detail.left.value)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun navigationSplitViewDetailOnlyAndCustomSidebarWidth() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationSplitView", "columnVisibility": "all", "sidebarWidth": 320.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Wide Sidebar" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Main Detail" } },
                { "op": "setChildren", "handle": 1, "children": [2, 3] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val detailWithSidebar = composeRule.onNodeWithText("Main Detail").getUnclippedBoundsInRoot()
        assertTrue("Custom 320dp sidebar should shift detail pane >= 310dp (${detailWithSidebar.left.value})", detailWithSidebar.left.value >= 310f)

        // Collapse to detailOnly (as triggered by SidebarCommands or SplitViewController shim)
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "update", "handle": 1, "widget": { "kind": "navigationSplitView", "columnVisibility": "detailOnly", "sidebarWidth": 320.0 } },
                { "op": "setChildren", "handle": 1, "children": [3] }
              ]
            }
            """.trimIndent(),
        )
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Wide Sidebar").assertDoesNotExist()
        composeRule.onNodeWithText("Main Detail").assertIsDisplayed()
    }

    // MARK: - 5. Hardware Shortcuts, FocusState Guard, 48dp Targets, Theme & DnD

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun hardwareShortcutsFocusGuardTouchTargetsThemeAndDnD() {
        val store = TepStore()
        val bridge = RecordingBridge()
        val darkMode = mutableStateOf(false)
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0, "padding": { "top": 12, "leading": 12, "bottom": 12, "trailing": 12 } } },
                { "op": "create", "handle": 2, "widget": { "kind": "button", "title": "Save", "helpText": "Save document", "acceleratorKey": "s", "acceleratorModifiers": ["Ctrl"], "accessibilityIdentifier": "btn.save" } },
                { "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Refresh", "acceleratorKey": "r", "acceleratorModifiers": [] } },
                { "op": "create", "handle": 4, "widget": { "kind": "textField", "textFieldStyle": "plain", "placeholder": "Plain input", "accessibilityIdentifier": "field.plain" } },
                { "op": "create", "handle": 5, "widget": { "kind": "disclosureGroup", "title": "Advanced", "isExpanded": false, "accessibilityIdentifier": "disc.header" } },
                { "op": "create", "handle": 6, "widget": { "kind": "picker", "pickerStyle": "inline", "title": "Mode", "options": ["Fast", "Thorough"], "selectedIndex": 0 } },
                { "op": "create", "handle": 7, "widget": { "kind": "colorPicker", "title": "Accent", "accessibilityIdentifier": "color.picker" } },
                { "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Drag Source", "dragPayload": "tepui payload", "foreground": { "r": 0.0, "g": 0.0, "b": 0.0, "a": 1.0, "semantic": "primary" } } },
                { "op": "create", "handle": 9, "widget": { "kind": "text", "text": "Drop Zone", "acceptsDrop": true } },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7, 8, 9] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            val scheme = if (darkMode.value) darkColorScheme() else lightColorScheme()
            MaterialTheme(colorScheme = scheme) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        // 48dp minimum touch target checks
        composeRule.onNodeWithTag("field.plain").assertHeightIsAtLeast(48.dp)
        composeRule.onNodeWithTag("disc.header").assertHeightIsAtLeast(48.dp)
        composeRule.onNodeWithTag("color.picker").assertHeightIsAtLeast(48.dp)
        val fastRowBounds = composeRule.onNodeWithText("Fast").getUnclippedBoundsInRoot()
        assertTrue("Inline Picker row should be displayed", fastRowBounds.bottom > fastRowBounds.top)

        // Focus plain TextField -> FocusState sync + unmodified 'r' blocked + Ctrl+S still fires
        composeRule.onNodeWithTag("field.plain").performClick()
        composeRule.waitForIdle()
        assertTrue("Clicking TextField should emit focusChanged(4, true)", bridge.focusChanges.contains(4L to true))

        composeRule.onNodeWithTag("field.plain").performKeyInput {
            pressKey(Key.R)
        }
        composeRule.waitForIdle()
        assertTrue("Unmodified 'r' must not trigger shortcut while typing in TextField", !bridge.clicks.contains(3L))

        composeRule.onNodeWithTag("field.plain").performKeyInput {
            withKeyDown(Key.CtrlLeft) {
                pressKey(Key.S)
            }
        }
        composeRule.waitForIdle()
        assertTrue("Ctrl+S must trigger Save shortcut even while TextField is focused", bridge.clicks.contains(2L))

        // Live light -> dark theme switching preserves tree without crash
        darkMode.value = true
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Drag Source").assertIsDisplayed()
        composeRule.onNodeWithText("Drop Zone").assertIsDisplayed()
    }

    // MARK: - 6. L4 Conformance Scenarios: controls, drawing, gestures (strata-910)

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun controlsConformanceLiveRenderingAndDisclosure() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "slider", "doubleValue": 40.0, "rangeLower": 0.0, "rangeUpper": 100.0 } },
                { "op": "create", "handle": 3, "widget": { "kind": "stepper", "title": "Step: 2", "doubleValue": 2.0, "rangeLower": 0.0, "rangeUpper": 10.0, "stepValue": 1.0 } },
                { "op": "create", "handle": 4, "widget": { "kind": "progress", "doubleValue": 0.65, "hasDoubleValue": true, "progressViewStyle": "linear" } },
                { "op": "create", "handle": 5, "widget": { "kind": "progress", "progressViewStyle": "circular" } },
                { "op": "create", "handle": 6, "widget": { "kind": "gauge", "title": "Load", "doubleValue": 0.72, "rangeLower": 0.0, "rangeUpper": 1.0 } },
                { "op": "create", "handle": 7, "widget": { "kind": "datePicker", "title": "Launch Date", "doubleValue": 1735689600.0 } },
                { "op": "create", "handle": 8, "widget": { "kind": "textEditor", "text": "Editable notes", "height": 60.0 } },
                { "op": "create", "handle": 9, "widget": { "kind": "link", "title": "TepUI Docs", "urlString": "https://example.com/tepui" } },
                { "op": "create", "handle": 10, "widget": { "kind": "groupBox", "title": "Summary" } },
                { "op": "create", "handle": 11, "widget": { "kind": "text", "text": "Grouped metrics" } },
                { "op": "create", "handle": 12, "widget": { "kind": "button", "title": "Disabled Action", "isDisabled": true, "helpText": "Unavailable right now" } },
                { "op": "create", "handle": 13, "widget": { "kind": "disclosureGroup", "title": "Advanced", "isExpanded": false } },
                { "op": "setChildren", "handle": 10, "children": [11] },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Grouped metrics").assertIsDisplayed()
        composeRule.onNodeWithText("TepUI Docs").assertIsDisplayed()
        composeRule.onNodeWithText("Disabled Action").assertIsNotEnabled()
        composeRule.onNodeWithText("Secret detail").assertDoesNotExist()

        // Expand DisclosureGroup and reveal child
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 14, "widget": { "kind": "text", "text": "Secret detail" } },
                { "op": "update", "handle": 13, "widget": { "kind": "disclosureGroup", "title": "Advanced", "isExpanded": true } },
                { "op": "setChildren", "handle": 13, "children": [14] }
              ]
            }
            """.trimIndent(),
        )
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Secret detail").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun drawingAndEffectsConformanceLiveRendering() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 10.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "canvas", "width": 180.0, "height": 60.0, "canvasCommands": [
                    { "op": "fillRect", "x": 4.0, "y": 4.0, "width": 172.0, "height": 52.0, "color": { "r": 0.1, "g": 0.4, "b": 0.9, "a": 1.0 } }
                  ] } },
                { "op": "create", "handle": 3, "widget": { "kind": "radialGradient", "width": 72.0, "height": 48.0, "gradientStops": [
                    { "location": 0.0, "color": { "r": 0.1, "g": 0.4, "b": 0.9, "a": 1.0 } },
                    { "location": 1.0, "color": { "r": 0.6, "g": 0.2, "b": 0.8, "a": 1.0 } }
                  ] } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Glass Card", "glassEffect": true } },
                { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Soft Blur", "blurRadius": 2.0 } },
                { "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Transformed", "scaleX": 1.05, "scaleY": 1.05, "rotationDegrees": 2.0, "offsetX": 4.0 } },
                { "op": "create", "handle": 7, "widget": { "kind": "text", "text": "Priority High", "layoutPriority": 2.0, "fixedSizeHorizontal": true, "matchedGeometryID": "ns:hero" } },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Glass Card").assertIsDisplayed()
        composeRule.onNodeWithText("Soft Blur").assertIsDisplayed()
        composeRule.onNodeWithText("Transformed").assertIsDisplayed()
        composeRule.onNodeWithText("Priority High").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun gesturesAndLifecycleConformanceLiveInteraction() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "tap" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Tap Target" } },
                { "op": "create", "handle": 4, "widget": { "kind": "group", "gestureKind": "drag" } },
                { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Drag Target" } },
                { "op": "create", "handle": 6, "widget": { "kind": "group", "gestureKind": "magnification" } },
                { "op": "create", "handle": 7, "widget": { "kind": "text", "text": "Zoom Target" } },
                { "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Hero Badge", "matchedGeometryID": "ns:hero" } },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "setChildren", "handle": 4, "children": [5] },
                { "op": "setChildren", "handle": 6, "children": [7] },
                { "op": "setChildren", "handle": 1, "children": [2, 4, 6, 8] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Tap Target").performClick()
        composeRule.waitForIdle()
        assertTrue("Tap gesture host should emit onClick(2)", bridge.clicks.contains(2L))
        composeRule.onNodeWithText("Drag Target").assertIsDisplayed()
        composeRule.onNodeWithText("Zoom Target").assertIsDisplayed()
        composeRule.onNodeWithText("Hero Badge").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w800dp-h600dp-mdpi")
    fun theFocusGoesIntoAFocusSectionBesideItAndASwipeAtTheSideCanBeTheViews() {
        fun column(handle: Int, alignment: String, more: String = "") =
            """"handle": $handle, "widget": { "kind": "group", "width": 160.0, "height": 400.0, "frameVerticalAlignment": "$alignment" $more } }"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 0 } }""",
            """{ "op": "create", ${column(2, "bottom")}""", """{ "op": "create", ${column(3, "top")}""", """{ "op": "create", ${column(4, "bottom")}""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Start" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "In it" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "button", "title": "Beside" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [5] }""", """{ "op": "setChildren", "handle": 3, "children": [6] }""",
            """{ "op": "setChildren", "handle": 4, "children": [7] }""", """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun goRight() {
            composeRule.onNodeWithText("Start").requestFocus()
            composeRule.onNodeWithText("Start").performKeyInput { pressKey(Key.DirectionRight) }
        }
        goRight()
        composeRule.onNodeWithText("Beside").assertIsFocused()
        val host = (composeRule.onRoot().fetchSemanticsNode().root as androidx.compose.ui.platform.ViewRootForTest).view
        assertTrue(host.systemGestureExclusionRects.isEmpty())

        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", ${column(3, "top", """, "isFocusSection": true, "keepsSideGestures": true""")} ] }""")
        composeRule.waitForIdle()
        goRight()
        composeRule.onNodeWithText("In it").assertIsFocused()
        val kept = host.systemGestureExclusionRects
        assertEquals("$kept", listOf(160 to 400), kept.map { it.width() to it.height() })
    }

    @Test
    fun aParagraphCanStartWhereItsOwnWritingDoes() {
        val arabic = "\u0627\u0628\u062C\u062F \u0647\u0648\u0632"
        fun text(more: String) = """"handle": 1, "widget": { "kind": "text", "text": "$arabic long\n\u0628", "width": 300.0 $more }"""
        val (store, _) = show("""{ "op": "create", ${text("")} }""", """{ "op": "setRoot", "handle": 1 }""")
        fun startsAtTheRight(): Boolean {
            composeRule.waitForIdle()
            val results = mutableListOf<TextLayoutResult>()
            composeRule.onNodeWithText("long", substring = true).fetchSemanticsNode().config[SemanticsActions.GetTextLayoutResult].action!!(results)
            return results[0].getLineLeft(1) > 0f
        }
        assertFalse(startsAtTheRight())
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", ${text(""", "alignsByWriting": true""")} } ] }""")
        assertTrue(startsAtTheRight())
    }

    @Test
    fun aDialogShowsItsPictureAboveTheTitle() {
        val dot = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="
        fun dialog(kind: String, isPresented: Boolean) =
            """{ "op": "update", "handle": 1, "widget": { "kind": "$kind", "alertTitle": "Delete?", "isPresented": $isPresented } }"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "alert", "alertTitle": "Delete?" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Page" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Yes" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "image", "imageData": "$dot", "width": 48.0, "height": 48.0, "accessibilityLabel": "Bin" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4] }""", """{ "op": "setRoot", "handle": 1 }""",
        )
        for (kind in listOf("alert", "confirmationDialog")) {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${dialog(kind, true)} ] }""")
            composeRule.waitForIdle()
            val picture = composeRule.onAllNodes(androidx.compose.ui.test.hasContentDescription("Bin")).fetchSemanticsNodes().maxBy { it.boundsInRoot.height }.boundsInRoot
            val title = composeRule.onNodeWithText("Delete?").fetchSemanticsNode().boundsInRoot
            assertTrue("$kind: $picture $title", picture.height > 40 && picture.bottom <= title.top)
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${dialog(kind, false)} ] }""")
            composeRule.waitForIdle()
        }
    }

    @Test
    fun aPageCanHideItsBottomBar() {
        fun toolbar(more: String) = """"handle": 2, "widget": { "kind": "toolbar" $more }"""
        fun content(more: String) = """"handle": 4, "widget": { "kind": "text", "text": "Page" $more }"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""", """{ "op": "create", ${toolbar("")} }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Archive", "toolbarPlacement": "bottomBar" } }""",
            """{ "op": "create", ${content("")} }""",
            """{ "op": "setChildren", "handle": 2, "children": [4, 3] }""", """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val hides = """, "hidesBottomBar": true"""
        for ((change, isShown) in listOf(toolbar(hides) to false, toolbar("") to true, content(hides) to false, content("") to true)) {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", $change } ] }""")
            composeRule.waitForIdle()
            composeRule.onNodeWithText("Page").assertIsDisplayed()
            if (isShown) composeRule.onNodeWithText("Archive").assertIsDisplayed() else composeRule.onNodeWithText("Archive").assertDoesNotExist()
        }
    }

    /** Material's controls take the shade of their focus from what is around them. */
    @OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)
    @Test
    fun aViewWithoutTheEffectOfItsFocusShadesNoControlInIt() {
        val shades = mutableMapOf<String, Float?>()
        for (name in listOf("inside", "outside")) TepNativeControls.register(name) { control ->
            val ripple = androidx.compose.material3.LocalRippleConfiguration.current
            shades[name] = (ripple?.rippleAlpha ?: androidx.compose.material3.RippleDefaults.RippleAlpha).focusedAlpha
            control()
        }
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "hidesFocusEffect": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "In", "nativeControl": "inside" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Out", "nativeControl": "outside" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""", """{ "op": "setChildren", "handle": 1, "children": [2, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("In").assertIsDisplayed()
        assertEquals(0f, shades["inside"])
        assertTrue("$shades", shades["outside"]!! > 0f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aZoomingPageGrowsOutOfItsSourceAndShrinksBackIntoIt() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Photo", "zoomID": "zoom:it" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun width(text: String) = composeRule.onNodeWithText(text).fetchSemanticsNode().boundsInRoot.width
        val source = width("Photo")
        composeRule.mainClock.autoAdvance = false
        fun turnTo(page: Long, mutations: String) {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ $mutations { "op": "setChildren", "handle": 1, "children": [$page] } ] }""")
            androidx.compose.runtime.snapshots.Snapshot.sendApplyNotifications()
            repeat(3) { composeRule.mainClock.advanceTimeByFrame() }
        }

        turnTo(4, """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Page", "zoomID": "zoom:it",
            "width": 300.0, "height": 400.0 } },""")
        val first = width("Page")
        composeRule.mainClock.advanceTimeBy(1000)
        val whole = width("Page")
        // The page is 300 wide, its source as wide as its text.
        assertTrue("The page should start about as wide as its source ($first of $whole)", first < whole / 10)

        turnTo(2, "")
        val back = width("Photo")
        composeRule.mainClock.advanceTimeBy(1000)
        assertTrue("The source should start about as wide as the page ($back of $source)", back > source * 10)
        assertEquals(source, width("Photo"), 0.5f)
        composeRule.mainClock.autoAdvance = true
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun stateFlowAndInputConformanceLiveInteraction() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Observed: 0 | EnvObj: 0" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Focused: ActiveDoc | Flag: on" } },
                { "op": "create", "handle": 4, "widget": { "kind": "toggle", "title": "Check Style", "isOn": true, "toggleStyle": "checkbox" } },
                { "op": "create", "handle": 5, "widget": { "kind": "toggle", "title": "Chip Style", "isOn": false, "toggleStyle": "button" } },
                { "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Bump StateObject" } },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Observed: 0 | EnvObj: 0").assertIsDisplayed()
        composeRule.onNodeWithText("Focused: ActiveDoc | Flag: on").assertIsDisplayed()
        composeRule.onNodeWithText("Check Style").assertIsDisplayed()
        composeRule.onNodeWithText("Chip Style").performClick()
        composeRule.waitForIdle()
        assertTrue("Button toggle style should emit boolChanged(5, true)", bridge.boolChanges.contains(5L to true))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun containersAndSplitConformanceLiveInteraction() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "hSplitView", "height": 120.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Left Split" } },
                { "op": "create", "handle": 3, "widget": { "kind": "vSplitView" } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Top Right" } },
                { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Bottom Right" } },
                { "op": "setChildren", "handle": 3, "children": [4, 5] },
                { "op": "setChildren", "handle": 1, "children": [2, 3] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Left Split").assertIsDisplayed()
        composeRule.onNodeWithText("Top Right").assertIsDisplayed()
        composeRule.onNodeWithText("Bottom Right").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aLongLazyRowAsksForMoreNearItsEnd() {
        val asked = mutableListOf<Int>()
        val bridge = object : RecordingBridge() {
            override fun onRowsNeeded(handle: Long, first: Int, end: Int) { asked += end }
        }
        val boxes = (4..6).joinToString { """{ "op": "create", "handle": $it, "widget": { "kind": "color", "width": 200, "height": 40 } }""" }
        val store = TepStore()
        store.applyMutationBatchJson(
            """
            { "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "scrollView", "scrollAxes": "horizontal", "accessibilityIdentifier": "scroll" } },
              { "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 8 } }, $boxes,
              { "op": "create", "handle": 7, "widget": { "kind": "group", "lazyRows": [7, 3, 97, 0, 3, 3, 100] } },
              { "op": "setChildren", "handle": 2, "children": [4, 5, 6, 7] },
              { "op": "setChildren", "handle": 1, "children": [2] },
              { "op": "setRoot", "handle": 1 }
            ] }
            """.trimIndent(),
        )
        composeRule.setContent { MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) } }
        composeRule.waitForIdle()
        // The third box ends at 616; one and a half pages are 540.
        assertEquals(emptyList<Int>(), asked)
        val scroll = composeRule.onNode(hasScrollAction())
        assertEquals(100 * 208f - 8 - 360, scroll.fetchSemanticsNode().config[SemanticsProperties.HorizontalScrollAxisRange].maxValue(), 2f)
        scroll.performSemanticsAction(SemanticsActions.ScrollBy) { it(200f, 0f) }
        composeRule.waitForIdle()
        assertEquals(23, asked.last())
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1000dp-h800dp-mdpi")
    fun partsOfASplitFillItAndTheirLineIsDragged() {
        val store = TepStore()
        store.applyMutationBatchJson(
            """
            { "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "hSplitView" } },
              { "op": "create", "handle": 2, "widget": { "kind": "color", "accessibilityIdentifier": "one" } },
              { "op": "create", "handle": 3, "widget": { "kind": "color", "accessibilityIdentifier": "two" } },
              { "op": "create", "handle": 4, "widget": { "kind": "color", "accessibilityIdentifier": "three" } },
              { "op": "setChildren", "handle": 1, "children": [2, 3, 4] },
              { "op": "setRoot", "handle": 1 }
            ] }
            """.trimIndent(),
        )
        composeRule.setContent { MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = RecordingBridge()) } }
        fun box(tag: String) = composeRule.onNodeWithTag(tag).getUnclippedBoundsInRoot()
        val (one, two, three) = listOf(box("one"), box("two"), box("three"))
        assertEquals(800f, (one.bottom - one.top).value, 1f)
        assertEquals((1000f - 24f) / 3, (one.right - one.left).value, 1f)
        assertEquals(12f, (two.left - one.right).value, 1f)
        assertEquals(1000f, three.right.value, 1f)
        composeRule.onRoot().performTouchInput {
            down(Offset(one.right.value + 6f, 400f)); moveBy(Offset(30f, 0f)); moveBy(Offset(40f, 0f)); up()
        }
        val moved = (box("one").right - one.right).value
        assertTrue("moved by $moved", moved in 40f..70f)
        assertEquals(three.left.value, box("three").left.value, 1f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun scenesAndMediaConformanceLiveRendering() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Async Placeholder" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Phase Ready" } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Material Card", "backgroundColor": { "red": 0.9, "green": 0.9, "blue": 0.95, "opacity": 0.7 } } },
                { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Rename" } },
                { "op": "create", "handle": 6, "widget": { "kind": "nativeHost", "title": "ConformanceHost", "width": 120.0, "height": 32.0 } },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Async Placeholder").assertIsDisplayed()
        composeRule.onNodeWithText("Phase Ready").assertIsDisplayed()
        composeRule.onNodeWithText("Material Card").assertIsDisplayed()
        composeRule.onNodeWithText("Rename").performClick()
        composeRule.waitForIdle()
        assertTrue("RenameButton should emit onClick(5)", bridge.clicks.contains(5L))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun harmonyWave3TypographyHoistedToolbarPillSearchAndDesktopBounds() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationStack", "navigationTitle": "Inbox", "canGoBack": true } },
                { "op": "create", "handle": 2, "widget": { "kind": "toolbar" } },
                { "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Add", "toolbarPlacement": "primaryAction" } },
                { "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Archive", "toolbarPlacement": "bottomBar" } },
                { "op": "create", "handle": 5, "widget": { "kind": "searchBar", "text": "hello", "placeholder": "Search messages" } },
                { "op": "create", "handle": 6, "widget": { "kind": "form" } },
                { "op": "create", "handle": 7, "widget": { "kind": "section", "title": "General" } },
                { "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Hero Title", "fontTextStyle": "largeTitle", "fontWeight": "semibold", "isMonospacedDigit": true } },
                { "op": "create", "handle": 9, "widget": { "kind": "textField", "placeholder": "Standalone input", "accessibilityIdentifier": "field.standalone" } },
                { "op": "setChildren", "handle": 7, "children": [8, 9] },
                { "op": "setChildren", "handle": 6, "children": [7] },
                { "op": "setChildren", "handle": 5, "children": [6] },
                { "op": "setChildren", "handle": 2, "children": [3, 4, 5] },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        // Hoisted toolbar items render inside single TopAppBar / BottomAppBar + AutoMirrored Back button
        composeRule.onNodeWithContentDescription("Back").assertIsDisplayed().performClick()
        composeRule.onNodeWithText("Add").assertIsDisplayed().performClick()
        composeRule.onNodeWithText("Archive").assertIsDisplayed().performClick()
        assertTrue("Back click should fire on navigationStack(1)", bridge.clicks.contains(1L))
        assertTrue("Hoisted trailing action(3) should fire", bridge.clicks.contains(3L))
        assertTrue("Hoisted bottomBar action(4) should fire", bridge.clicks.contains(4L))

        // Pill SearchBar clear button emits empty query
        composeRule.onNodeWithContentDescription("Clear search").assertIsDisplayed().performClick()
        assertTrue("Clear search should emit empty text on searchBar(5)", bridge.textChanges.contains(5L to ""))

        // Form/Section + typography + desktop width bound (<= 560dp on 1280dp viewport)
        composeRule.onNodeWithText("General").assertIsDisplayed()
        composeRule.onNodeWithText("Hero Title").assertIsDisplayed()
        val standaloneBounds = composeRule.onNodeWithTag("field.standalone").getUnclippedBoundsInRoot()
        val standaloneWidth = (standaloneBounds.right - standaloneBounds.left).value
        assertTrue("Standalone desktop textField width ($standaloneWidth dp) should be <= 564dp", standaloneWidth <= 564f)

        // Typography & FontWeight helper mapping sanity
        val m3Type = androidx.compose.material3.Typography()
        assertEquals(m3Type.displaySmall, resolveMaterialTypography("largeTitle", m3Type))
        assertEquals(m3Type.bodyLarge, resolveMaterialTypography(null, m3Type))
        assertEquals(androidx.compose.ui.text.font.FontWeight.SemiBold, resolveComposeFontWeight("semibold", false))
        assertEquals(androidx.compose.ui.text.font.FontWeight.Light, resolveComposeFontWeight("light", false))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun harmonyWave4CanvasChartsColorDialogDateTimeSecureFieldStepperAndSwipeActions() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 2, "widget": {
                  "kind": "canvas", "width": 240.0, "height": 140.0,
                  "canvasCommands": [
                    { "save": {} },
                    { "clip": { "rect": { "origin": { "x": 0.0, "y": 0.0 }, "size": { "width": 240.0, "height": 140.0 } } } },
                    { "fill": { "path": [ { "roundedRect": { "_0": { "origin": { "x": 8.0, "y": 20.0 }, "size": { "width": 40.0, "height": 90.0 } }, "cornerRadius": 6.0 } } ], "color": { "red": 0.2, "green": 0.5, "blue": 0.95, "opacity": 1.0 } } },
                    { "stroke": { "path": [ { "move": { "to": { "x": 10.0, "y": 110.0 } } }, { "quadCurve": { "to": { "x": 120.0, "y": 40.0 }, "control": { "x": 60.0, "y": 20.0 } } }, { "arc": { "center": { "x": 180.0, "y": 70.0 }, "radius": 28.0, "startAngleRadians": 0.0, "endAngleRadians": 3.14159, "clockwise": true } } ], "color": { "red": 0.9, "green": 0.3, "blue": 0.2, "opacity": 1.0 }, "lineWidth": 2.0, "dash": [4.0, 3.0] } },
                    { "drawText": { "text": "Q1 Sales", "at": { "x": 12.0, "y": 4.0 }, "color": { "semantic": "primary", "red": 0.0, "green": 0.0, "blue": 0.0, "opacity": 1.0 }, "fontSize": 13.0 } },
                    { "restore": {} }
                  ]
                } },
                { "op": "create", "handle": 3, "widget": { "kind": "colorPicker", "title": "Accent", "isOn": true, "fillColor": { "red": 0.23, "green": 0.51, "blue": 0.96, "opacity": 1.0 } } },
                { "op": "create", "handle": 4, "widget": { "kind": "datePicker", "title": "Launch", "doubleValue": 1735732800.0, "options": ["date", "hourAndMinute"] } },
                { "op": "create", "handle": 5, "widget": { "kind": "secureField", "text": "s3cr3t", "placeholder": "Password" } },
                { "op": "create", "handle": 6, "widget": { "kind": "stepper", "title": "Maxed", "doubleValue": 10.0, "rangeLower": 0.0, "rangeUpper": 10.0, "stepValue": 1.0 } },
                { "op": "create", "handle": 7, "widget": { "kind": "swipeActions", "subtitle": "trailing" } },
                { "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Swipeable Row" } },
                { "op": "create", "handle": 9, "widget": { "kind": "button", "title": "Delete", "buttonRole": "destructive" } },
                { "op": "setChildren", "handle": 7, "children": [8, 9] },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        // ColorPicker dialog opens, shows opacity slider, and emits #AARRGGBB on OK
        composeRule.onNodeWithText("Accent").assertIsDisplayed().performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Opacity 100%").assertIsDisplayed()
        composeRule.onNodeWithText("OK").performClick()
        composeRule.waitForIdle()
        assertTrue("ColorPicker should emit hex color on OK", bridge.textChanges.any { it.first == 3L && it.second.startsWith("#") })

        // SecureField visibility eye toggle flips contentDescription
        composeRule.onNodeWithContentDescription("Show password").assertIsDisplayed().performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithContentDescription("Hide password").assertIsDisplayed()

        // Stepper at rangeUpper disables Increment button
        composeRule.onNodeWithContentDescription("Increment").assertIsNotEnabled()

        // SwipeActions displays its row content cleanly
        composeRule.onNodeWithText("Swipeable Row").assertIsDisplayed()

        // DatePicker UTC <-> local day round-trip preserves exact local Y/M/D without off-by-one shift
        val sampleLocalMs = 1735732800000L
        val utcMid = localMillisToUtcMidnightMillis(sampleLocalMs)
        val roundTripped = combineUtcDateWithLocalTime(utcMid, sampleLocalMs)
        val calBefore = java.util.Calendar.getInstance().apply { timeInMillis = sampleLocalMs }
        val calAfter = java.util.Calendar.getInstance().apply { timeInMillis = roundTripped }
        assertEquals(calBefore.get(java.util.Calendar.YEAR), calAfter.get(java.util.Calendar.YEAR))
        assertEquals(calBefore.get(java.util.Calendar.MONTH), calAfter.get(java.util.Calendar.MONTH))
        assertEquals(calBefore.get(java.util.Calendar.DAY_OF_MONTH), calAfter.get(java.util.Calendar.DAY_OF_MONTH))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1080dp-h720dp-mdpi")
    fun multiToolbarHoistingThroughAlertAndCustomLabelLink() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } },
                { "op": "create", "handle": 2, "widget": { "kind": "toolbar" } },
                { "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Share", "toolbarPlacement": "navigationBarLeading" } },
                { "op": "create", "handle": 4, "widget": { "kind": "toolbar" } },
                { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Add", "toolbarPlacement": "primaryAction" } },
                { "op": "create", "handle": 6, "widget": { "kind": "alert", "title": "Error", "isPresented": false } },
                { "op": "create", "handle": 7, "widget": { "kind": "vStack", "navigationTitle": "Dashboard" } },
                { "op": "create", "handle": 8, "widget": { "kind": "link", "urlString": "https://github.com/mikaelacaron/Basic-Car-Maintenance" } },
                { "op": "create", "handle": 9, "widget": { "kind": "text", "text": "GitHub Repo" } },
                { "op": "setChildren", "handle": 8, "children": [9] },
                { "op": "setChildren", "handle": 7, "children": [8] },
                { "op": "setChildren", "handle": 6, "children": [7] },
                { "op": "setChildren", "handle": 4, "children": [6, 5] },
                { "op": "setChildren", "handle": 2, "children": [4, 3] },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        // Both chained toolbars hoist into the NavigationStack
        val hoisted = findHoistableToolbars(store.nodes[1L]!!.children, store)
        assertEquals(listOf(2L, 4L), hoisted)
        // Navigation title resolves through nested toolbars + alert base view
        assertEquals("Dashboard", resolveNavigationTitle(store.nodes[1L]!!, store))

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Dashboard").assertIsDisplayed()
        composeRule.onNodeWithText("Share").assertIsDisplayed().performClick()
        composeRule.onNodeWithText("Add").assertIsDisplayed().performClick()
        composeRule.onNodeWithText("GitHub Repo").assertIsDisplayed().performClick()
        assertTrue(bridge.clicks.containsAll(listOf(3L, 5L, 8L)))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1080dp-h720dp-mdpi")
    fun overlaySizingIntrinsicRasterSizeAndGeometryCallback() {
        val store = TepStore()
        val bridge = RecordingBridge()
        // 1x1 red PNG
        val oneByOnePngBase64 =
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "horizontalAlignment": "leading", "spacing": 12.0 } },

                { "op": "create", "handle": 10, "widget": { "kind": "zStack", "stackSizedBy": "first", "alignment": "center", "accessibilityIdentifier": "overlay.sizedByFirst" } },
                { "op": "create", "handle": 11, "widget": { "kind": "color", "width": 180.0, "height": 60.0 } },
                { "op": "create", "handle": 12, "widget": { "kind": "color", "fillMaxWidth": true, "fillMaxHeight": true } },
                { "op": "setChildren", "handle": 10, "children": [11, 12] },

                { "op": "create", "handle": 20, "widget": { "kind": "zStack", "stackSizedBy": "last", "alignment": "center", "accessibilityIdentifier": "background.sizedByLast" } },
                { "op": "create", "handle": 21, "widget": { "kind": "color", "fillMaxWidth": true, "fillMaxHeight": true } },
                { "op": "create", "handle": 22, "widget": { "kind": "color", "width": 160.0, "height": 50.0 } },
                { "op": "setChildren", "handle": 20, "children": [21, 22] },

                { "op": "create", "handle": 30, "widget": { "kind": "group", "gestureKind": "geometry", "width": 240.0, "height": 120.0, "accessibilityIdentifier": "geo.box" } },
                { "op": "create", "handle": 31, "widget": { "kind": "text", "text": "Measured" } },
                { "op": "setChildren", "handle": 30, "children": [31] },

                { "op": "create", "handle": 40, "widget": { "kind": "image", "imageDataBase64": "$oneByOnePngBase64", "imagePointWidth": 64.0, "imagePointHeight": 32.0, "imageInterpolation": "none", "imageResizable": false, "accessibilityIdentifier": "img.pointSized" } },

                { "op": "setChildren", "handle": 1, "children": [10, 20, 30, 40] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val overlayBounds = composeRule.onNodeWithTag("overlay.sizedByFirst").getUnclippedBoundsInRoot()
        assertTrue("stackSizedBy=first width should stay 180dp", abs((overlayBounds.right - overlayBounds.left).value - 180f) <= 2f)
        assertTrue("stackSizedBy=first height should stay 60dp", abs((overlayBounds.bottom - overlayBounds.top).value - 60f) <= 2f)

        val bgBounds = composeRule.onNodeWithTag("background.sizedByLast").getUnclippedBoundsInRoot()
        assertTrue("stackSizedBy=last width should stay 160dp", abs((bgBounds.right - bgBounds.left).value - 160f) <= 2f)
        assertTrue("stackSizedBy=last height should stay 50dp", abs((bgBounds.bottom - bgBounds.top).value - 50f) <= 2f)

        val imgBounds = composeRule.onNodeWithTag("img.pointSized").getUnclippedBoundsInRoot()
        assertTrue("point-sized image width should be 64dp", abs((imgBounds.right - imgBounds.left).value - 64f) <= 2f)
        assertTrue("point-sized image height should be 32dp", abs((imgBounds.bottom - imgBounds.top).value - 32f) <= 2f)

        assertTrue(
            "Expected geometry onSizeChanged(30, 240.0, 120.0), got ${bridge.sizeChanges}",
            bridge.sizeChanges.any { it.first == 30L && abs(it.second - 240.0) <= 2.0 && abs(it.third - 120.0) <= 2.0 },
        )
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1080dp-h720dp-mdpi")
    fun overlayShapeFillsPrimaryAndFlexibleVStackKeepsFooterVisible() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "height": 420.0, "spacing": 0.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "vStack", "fillMaxWidth": true, "fillMaxHeight": true } },
                { "op": "create", "handle": 3, "widget": { "kind": "zStack", "stackSizedBy": "first", "alignment": "center" } },
                { "op": "create", "handle": 4, "widget": { "kind": "color", "width": 200.0, "height": 80.0 } },
                { "op": "create", "handle": 5, "widget": { "kind": "shape", "shapeKind": "roundedRectangle", "cornerRadius": 10.0, "strokeWidth": 1.0, "accessibilityIdentifier": "overlay.strokeShape" } },
                { "op": "setChildren", "handle": 3, "children": [4, 5] },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Continue", "buttonStyle": "borderedProminent" } },
                { "op": "setChildren", "handle": 1, "children": [2, 6] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = darkColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val strokeBounds = composeRule.onNodeWithTag("overlay.strokeShape").getUnclippedBoundsInRoot()
        assertTrue("Overlay shape should match primary width 200dp", abs((strokeBounds.right - strokeBounds.left).value - 200f) <= 2f)
        assertTrue("Overlay shape should match primary height 80dp", abs((strokeBounds.bottom - strokeBounds.top).value - 80f) <= 2f)

        composeRule.onNodeWithText("Continue").assertIsDisplayed().performClick()
        composeRule.waitForIdle()
        assertTrue("Footer button in VStack with fillMaxHeight sibling should remain clickable", bridge.clicks.contains(6L))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1080dp-h720dp-mdpi")
    fun outerPaddingFixedFrameGradientZStackAndUnboundedLayoutMeasureSlot() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "shape", "shapeKind": "circle", "width": 8.0, "height": 8.0, "padding": { "top": 6.0, "leading": 6.0, "bottom": 6.0, "trailing": 6.0 }, "paddingInsideFrame": false, "accessibilityIdentifier": "dot.outerPadding" } },
                { "op": "create", "handle": 3, "widget": { "kind": "zStack", "width": 64.0, "height": 64.0 } },
                { "op": "create", "handle": 4, "widget": { "kind": "linearGradient", "gradientStops": [ { "color": { "r": 0.2, "g": 0.3, "b": 0.8, "a": 1.0 }, "location": 0.0 }, { "color": { "r": 0.6, "g": 0.2, "b": 0.7, "a": 1.0 }, "location": 1.0 } ], "accessibilityIdentifier": "zstack.gradient" } },
                { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "M" } },
                { "op": "setChildren", "handle": 3, "children": [4, 5] },
                { "op": "create", "handle": 6, "widget": { "kind": "zStack", "gestureKind": "geometry", "width": 300.0, "height": 40.0 } },
                { "op": "create", "handle": 7, "widget": { "kind": "group", "gestureKind": "geometry", "width": 300.0 } },
                { "op": "create", "handle": 8, "widget": { "kind": "color", "width": 300.0, "height": 220.0 } },
                { "op": "setChildren", "handle": 7, "children": [8] },
                { "op": "setChildren", "handle": 6, "children": [7] },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 6] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = darkColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val dotBounds = composeRule.onNodeWithTag("dot.outerPadding").getUnclippedBoundsInRoot()
        assertTrue("Dot with outer padding should keep 8dp shape size, got ${dotBounds.right - dotBounds.left}", abs((dotBounds.right - dotBounds.left).value - 8f) <= 2f)
        assertTrue("Dot height should stay 8dp", abs((dotBounds.bottom - dotBounds.top).value - 8f) <= 2f)

        val gradBounds = composeRule.onNodeWithTag("zstack.gradient").getUnclippedBoundsInRoot()
        assertTrue("LinearGradient inside framed ZStack should fill 64dp width", abs((gradBounds.right - gradBounds.left).value - 64f) <= 2f)
        assertTrue("LinearGradient inside framed ZStack should fill 64dp height", abs((gradBounds.bottom - gradBounds.top).value - 64f) <= 2f)

        assertTrue(
            "Custom layout slot inside 40dp geometry ZStack should still report its true 220dp natural height, got ${bridge.sizeChanges}",
            bridge.sizeChanges.any { it.first == 7L && abs(it.third - 220.0) <= 2.0 },
        )
    }

    @Test
    fun aColorThatTellsItsSizeFillsItsStack() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "zStack", "width": 200.0, "height": 150.0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "geometry" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Card" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(Triple(3L, 200.0, 150.0), bridge.sizeChanges.last { it.first == 3L })
    }

    @Test
    fun paddingAroundAFrameAddsToIt() {
        // (The padding of the same view is outside of its frame, and with "paddingInsideBackground" its background covers it.)
        val shown = mutableStateOf<TepStore?>(null)
        val paddedBridge = RecordingBridge()
        val sizes = mutableListOf<String>()
        composeRule.setContent { shown.value?.let { key(it) { TepComposeHost(store = it, bridge = paddedBridge) } } }
        for (frame in listOf(""""height": 40.0, "width": 200.0""", """"height": 40.0, "maxWidth": 200.0""", """"maxHeight": 360.0, "maxWidth": 200.0""")) for (background in listOf("", """, "paddingInsideBackground": true, "backgroundColor": { "r": 1.0, "g": 0.0, "b": 0.0, "a": 1.0 }""")) {
            shown.value = TepStore().apply {
                applyMutationBatchJson(
                    """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
                    { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "geometry" } },
                    { "op": "create", "handle": 3, "widget": { "kind": "color", "padding": { "top": 0.0, "leading": 20.0, "bottom": 0.0, "trailing": 20.0 }, $frame$background } },
                    { "op": "setChildren", "handle": 2, "children": [3] },
                    { "op": "setChildren", "handle": 1, "children": [2] },
                    { "op": "setRoot", "handle": 1 } ] }""",
                )
            }
            composeRule.waitForIdle()
            sizes += "$frame ${background.isNotEmpty()} ${paddedBridge.sizeChanges.last { it.first == 2L }.second}"
        }
        assertEquals(sizes.map { it.substringBeforeLast(' ') + " 240.0" }, sizes)
    }

    @Test
    fun negativePaddingShrinksLayoutFootprintWithoutCrashing() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 0.0, "horizontalAlignment": "leading" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "color", "width": 100.0, "height": 20.0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "geometry" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "width": 100.0, "height": 48.0, "padding": { "top": -4.0, "leading": 8.0, "bottom": 0.0, "trailing": 8.0 } } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "BelowNegativePadding" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(Triple(3L, 116.0, 44.0), bridge.sizeChanges.last { it.first == 3L })
        val belowTop = composeRule.onNodeWithText("BelowNegativePadding").getUnclippedBoundsInRoot().top.value
        assertEquals(64f, belowTop, 1.5f)
    }

    @Test
    fun aColorWithATapFillsItsStackToo() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "zStack", "width": 200.0, "height": 150.0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "geometry" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "group", "gestureKind": "tap" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "color" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Card" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 6] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(Triple(3L, 200.0, 150.0), bridge.sizeChanges.last { it.first == 3L })
    }

    @Test
    fun aFixedFrameLargerThanItsStackSticksOut() {
        val (_, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "zStack", "alignment": "top_leading", "width": 100.0, "height": 100.0, "accessibilityIdentifier": "room" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "hStack", "width": 160.0, "height": 140.0 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "spacer" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "color", "width": 10.0, "height": 140.0, "accessibilityIdentifier": "end" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5, 6] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val room = composeRule.onNodeWithTag("room").getUnclippedBoundsInRoot()
        val end = composeRule.onNodeWithTag("end", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertEquals(100f, (room.right - room.left).value, 1f)
        assertEquals("from the top leading corner of the stack", 160f, (end.right - room.left).value, 1f)
        assertEquals(0f, (end.top - room.top).value, 1f)
        assertEquals(140f, (end.bottom - end.top).value, 1f)
    }

    @Test
    fun aLinkIsAsLargeAsItsLabel() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "link", "urlString": "https://example.com", "accessibilityIdentifier": "link" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "width": 50.0, "height": 12.0 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val link = composeRule.onNodeWithTag("link").getUnclippedBoundsInRoot()
        assertEquals(50f, (link.right - link.left).value, 1f)
        assertEquals(12f, (link.bottom - link.top).value, 1f)
        composeRule.onNodeWithTag("link").performClick()
        composeRule.waitForIdle()
        assertEquals(listOf(2L), bridge.clicks)
    }

    @Test
    fun aBarInARowLeavesRoomForWhatFollows() {
        val bars = listOf(
            """"kind": "slider", "doubleValue": 0.4, "rangeLower": 0.0, "rangeUpper": 1.0""",
            """"kind": "gauge", "doubleValue": 0.4, "rangeLower": 0.0, "rangeUpper": 1.0""",
            """"kind": "progress", "doubleValue": 0.4, "rangeLower": 0.0, "rangeUpper": 1.0""",
        )
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300.0 } }""",
            *bars.flatMapIndexed { i, bar ->
                val row = 10L + i * 10
                listOf(
                    """{ "op": "create", "handle": $row, "widget": { "kind": "hStack" } }""",
                    """{ "op": "create", "handle": ${row + 1}, "widget": { $bar } }""",
                    """{ "op": "create", "handle": ${row + 2}, "widget": { "kind": "color", "width": 40.0, "height": 20.0, "accessibilityIdentifier": "end $i" } }""",
                    """{ "op": "setChildren", "handle": $row, "children": [${row + 1}, ${row + 2}] }""",
                )
            }.toTypedArray(),
            """{ "op": "setChildren", "handle": 1, "children": [10, 20, 30] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        for (i in bars.indices) {
            val end = composeRule.onNodeWithTag("end $i").getUnclippedBoundsInRoot()
            assertEquals("$i $end", 40f, (end.right - end.left).value, 1f)
        }
    }

    @Test
    fun twoFingersTurn() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "magnification", "accessibilityIdentifier": "area" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "color", "width": 200.0, "height": 200.0 } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithTag("area").performTouchInput {
            down(0, center + Offset(-50f, 0f))
            down(1, center + Offset(50f, 0f))
            // A quarter turn, clockwise.
            for (step in 1..9) {
                val angle = Math.toRadians(step * 10.0)
                val arm = Offset((50 * Math.cos(angle)).toFloat(), (50 * Math.sin(angle)).toFloat())
                updatePointerTo(0, center - arm)
                updatePointerTo(1, center + arm)
                move()
            }
            up(0)
            up(1)
        }
        composeRule.waitForIdle()
        val (phase, scale, rotation) = bridge.pinches.last()
        assertEquals("ended", phase)
        assertEquals(1.0, scale, 0.02)
        assertEquals(90.0, rotation, 1.0)
    }

    /** What a view in a scroll view is told that is dragged only after a long press, and how far it scrolled. */
    private fun dragAfter(milliseconds: Long): Pair<List<String>, Float> {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "height": 300.0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "scrollView", "height": 200.0 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "color", "width": 200.0, "height": 600.0, "accessibilityIdentifier": "below" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "drag", "doubleValue": -0.5, "accessibilityIdentifier": "area" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "width": 200.0, "height": 190.0 } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val start = composeRule.onNodeWithTag("area").getUnclippedBoundsInRoot().top
        composeRule.onNodeWithTag("area").performTouchInput {
            down(Offset(50f, 150f))
            advanceEventTime(milliseconds)
            repeat(10) { moveBy(Offset(0f, -8f)) }
            up()
        }
        composeRule.waitForIdle()
        return bridge.drags.map { it.first }.distinct() to (composeRule.onNodeWithTag("below").getUnclippedBoundsInRoot().top - start).value
    }

    @Test
    fun aLongPressHasTheDrag() {
        val (phases, top) = dragAfter(600)
        assertEquals(listOf("changed", "ended"), phases)
        assertTrue("$top", top >= 190f)
    }

    @Test
    fun headersAndFootersStayBesideTheirRows() {
        fun header(scroll: Int) = tepPinShift(true, start = 100f, length = 40, local = 0f, rows = 40..440, scroll = scroll, viewport = 200)
        assertEquals(listOf(0f, 0f, 50f, 400f, 400f), listOf(0, 100, 150, 500, 900).map(::header))
        fun footer(scroll: Int) = tepPinShift(false, start = 540f, length = 20, local = 440f, rows = 40..440, scroll = scroll, viewport = 200)
        assertEquals(listOf(-360f, -10f, 0f, 0f), listOf(0, 350, 360, 900).map(::footer))
        // Its section is still below the view.
        assertEquals(-400f, tepPinShift(false, start = 1000f, length = 20, local = 440f, rows = 40..440, scroll = 0, viewport = 200))
    }

    @Test
    fun sectionsHaveLinesOfTheirOwnInAGrid() {
        val store = TepStore()
        store.applyMutationBatchJson("""{ "protocolVersion": 1, "mutations": [ ${(1..6).joinToString { """{ "op": "create", "handle": $it, "widget": { "kind": "vStack"${if (it == 4) """, "sectionPart": "section"""" else ""} } }""" }} ] }""")
        assertEquals(listOf(listOf(1L, 2L), listOf(3L), listOf(4L), listOf(5L, 6L)), tepGridLines((1L..6L).toList(), 2, store))
        assertEquals(emptyList<List<Long>>(), tepGridLines(emptyList(), 2, store))
    }

    @Test
    fun aQuickDragScrolls() {
        val (phases, top) = dragAfter(20)
        assertEquals(listOf("changed", "cancelled"), phases)
        assertTrue("$top", top < 160f)
    }

    @Test
    fun theScreenStaysOnAsLongAsTheAppAsks() {
        val (store, _) = show("""{ "op": "keepScreenOn", "boolValue": true }""")
        val views = mutableListOf<android.view.View>()
        fun collect(view: android.view.View) {
            views += view
            (view as? android.view.ViewGroup)?.let { group -> (0 until group.childCount).forEach { collect(group.getChildAt(it)) } }
        }
        composeRule.runOnIdle { collect(TepPictures.activity!!.get()!!.window.decorView) }
        assertTrue(views.any { it.keepScreenOn })
        composeRule.runOnIdle { store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [{ "op": "keepScreenOn", "boolValue": false }] }""") }
        composeRule.waitForIdle()
        assertTrue(views.none { it.keepScreenOn })
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun viewsAreDrawnOffScreen() {
        show()
        val activity = TepPictures.activity!!.get()!!
        val red = """{ "r": 1.0, "g": 0.0, "b": 0.0, "a": 1.0 }"""
        fun draw(width: Double, height: Double, scale: Double, vararg mutations: String): android.graphics.Bitmap? {
            val store = TepStore()
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${mutations.joinToString()} ] }""")
            return composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), width, height, scale) }
        }
        val fixed = draw(
            -1.0, -1.0, 2.0,
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 0.0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "color", "width": 20.0, "height": 10.0, "fillColor": $red } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Hello" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""", """{ "op": "setRoot", "handle": 1 }""",
        )!!
        assertTrue("${fixed.width} x ${fixed.height}", fixed.width in 60..160 && fixed.height in 20..80)
        assertEquals(android.graphics.Color.RED, fixed.getPixel(20, fixed.height / 2))
        val color = arrayOf(
            """{ "op": "create", "handle": 1, "widget": { "kind": "color", "fillColor": $red } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(10 to 10, draw(-1.0, -1.0, 1.0, *color)!!.let { it.width to it.height })
        val filled = draw(40.0, 30.0, 1.0, *color)!!
        assertEquals(40 to 30, filled.width to filled.height)
        val bytes = TepPictures.bytes(filled)
        assertEquals(listOf(40, 0, 0, 0, 30, 0, 0, 0, 255, 0, 0, 255), bytes.take(12).map { it.toInt() and 0xFF })
        assertEquals(8 + 40 * 30 * 4, bytes.size)
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aGradientColorsATextAndASymbol() {
        show()
        val activity = TepPictures.activity!!.get()!!
        fun colors(widget: String): Pair<Int, Int> {
            val store = TepStore()
            fun color(r: Int, b: Int) = """{ "semantic": "custom", "r": $r, "g": 0, "b": $b, "a": 1 }"""
            val paint = """{ "isElliptical": false, "paint": { "kind": "linear", "radius": 0, "yScale": 1, "angle": 0,
                "start": { "x": 0, "y": 0.5 }, "end": { "x": 1, "y": 0.5 },
                "stops": [ { "location": 0, "color": ${color(1, 0)} }, { "location": 1, "color": ${color(0, 1)} } ] } }"""
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 1, "widget": { $widget, "foregroundPaint": $paint } }, { "op": "setRoot", "handle": 1 } ] }""",
            )
            val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), -1.0, -1.0, 2.0) }!!
            // The first and the last place that is drawn.
            val row = (0 until picture.width).flatMap { x -> (0 until picture.height).map { picture.getPixel(x, it) } }
                .filter { android.graphics.Color.alpha(it) > 250 }
            return row.first() to row.last()
        }
        for (widget in listOf(""""kind": "text", "text": "HHHHHH", "fontSize": 30""", """"kind": "image", "materialIcon": "star", "systemImage": "star"""")) {
            val (first, last) = colors(widget)
            fun red(color: Int) = android.graphics.Color.red(color) - android.graphics.Color.blue(color)
            assertTrue("$widget ${Integer.toHexString(first)} ${Integer.toHexString(last)}", red(first) > 150 && red(last) < -150)
        }
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aGradientGoesOverThePartsThatHaveIt() {
        show()
        fun color(r: Int, g: Int, b: Int) = """{ "semantic": "custom", "r": $r, "g": $g, "b": $b, "a": 1 }"""
        val paint = """"paint": { "isElliptical": false, "paint": { "kind": "linear", "radius": 0, "yScale": 1, "angle": 0,
            "start": { "x": 0, "y": 0.5 }, "end": { "x": 1, "y": 0.5 },
            "stops": [ { "location": 0, "color": ${color(1, 0, 0)} }, { "location": 1, "color": ${color(0, 0, 1)} } ] } }"""
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "text", "text": "HHHHHHHHH", "fontSize": 30, "textRuns": [
                    { "text": "HHH", "foreground": ${color(0, 1, 0)} }, { "text": "HHH", $paint }, { "text": "HHH", "isItalic": false, $paint } ] } },
                { "op": "setRoot", "handle": 1 } ] }""",
        )
        val picture = composeRule.runOnIdle { TepPictures.draw(TepPictures.activity!!.get()!!, store, RecordingBridge(), -1.0, -1.0, 2.0) }!!
        /** The first color in the columns from this part of the width on. */
        fun colorFrom(part: Double): List<Int> {
            for (x in (picture.width * part).toInt() until picture.width) for (y in 0 until picture.height) {
                val seen = picture.getPixel(x, y)
                if (android.graphics.Color.alpha(seen) > 250) return listOf(android.graphics.Color.red(seen), android.graphics.Color.green(seen), android.graphics.Color.blue(seen))
            }
            return listOf()
        }
        val (_, green, _) = colorFrom(0.0)
        val (firstRed, _, firstBlue) = colorFrom(0.35)
        val (midRed, _, midBlue) = colorFrom(0.67)
        val (lastRed, _, lastBlue) = colorFrom(0.93)
        assertTrue("$green $firstRed $firstBlue $midRed $midBlue $lastRed $lastBlue",
            green > 250 && firstRed - firstBlue > 180 && kotlin.math.abs(midRed - midBlue) < 80 && lastBlue - lastRed > 180)
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun anImageKeepsItsCapsAndRepeatsItsTiles() {
        show()
        val activity = TepPictures.activity!!.get()!!
        val bitmap = android.graphics.Bitmap.createBitmap(12, 12, android.graphics.Bitmap.Config.ARGB_8888)
        for (y in 0 until 12) for (x in 0 until 12) bitmap.setPixel(x, y, android.graphics.Color.rgb(20 * y, 20 * x, 0))
        val data = java.io.ByteArrayOutputStream().also { bitmap.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, it) }
        val base64 = android.util.Base64.encodeToString(data.toByteArray(), android.util.Base64.NO_WRAP)
        /** The column of the image in each column of the view, and the same of rows. */
        fun parts(resizing: String?): Pair<List<Int>, List<Int>> {
            val store = TepStore()
            val how = if (resizing == null) "" else """, "imageResizing": { $resizing }"""
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ { "op": "create", "handle": 1, "widget": { "kind": "image", "imageDataBase64": "$base64",
                    "imageResizable": true, "imageInterpolation": "none", "width": 30, "height": 20 $how } }, { "op": "setRoot", "handle": 1 } ] }""",
            )
            val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
            assertEquals(30 to 20, picture.width to picture.height)
            return (0 until 30).map { (android.graphics.Color.green(picture.getPixel(it, 10)) + 10) / 20 } to
                (0 until 20).map { (android.graphics.Color.red(picture.getPixel(15, it)) + 10) / 20 }
        }
        // All of these are what SwiftUI draws on macOS 27.
        val caps = """"top": 2, "leading": 3, "bottom": 4, "trailing": 5"""
        assertEquals((0 until 30).map { it % 12 } to (0 until 20).map { it % 12 }, parts(""""isTiled": true"""))
        assertEquals(
            listOf(0, 1, 2) + (0 until 22).map { 3 + it % 4 } + listOf(7, 8, 9, 10, 11) to listOf(0, 1) + (0 until 14).map { 2 + it % 6 } + listOf(8, 9, 10, 11),
            parts("""$caps, "isTiled": true"""),
        )
        val (columns, rows) = parts(caps)
        val stretched = listOf(0, 1, 2, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 6, 7, 8, 9, 10, 11)
        // Of these, some pixels' middles are just between two of the image.
        assertTrue("$columns", columns.zip(stretched).count { (found, wanted) -> found != wanted } <= 3)
        assertEquals(listOf(0, 1, 2, 2, 3, 3, 3, 4, 4, 5, 5, 6, 6, 6, 7, 7, 8, 9, 10, 11), rows)
        assertEquals(
            (0 until 30).map { 3 + (it + 3) % 6 } to (0 until 20).map { 6 + it % 6 },
            parts(""""isTiled": true, "x": 0.25, "y": 0.5, "width": 0.5, "height": 0.5"""),
        )
        assertEquals((0 until 30).map { it / 2 % 12 } to (0 until 20).map { it / 2 }, parts(""""isTiled": true, "scale": 2"""))
        // Without any it is stretched, and doesn't keep its proportions.
        val (across, down) = parts(null)
        assertEquals(listOf(0, 11, 0, 11), listOf(across.first(), across.last(), down.first(), down.last()))
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aMeshHasItsColorsAtItsCorners() {
        show()
        val activity = TepPictures.activity!!.get()!!
        fun color(r: Int, b: Int) = """{ "semantic": "custom", "r": $r, "g": 0, "b": $b, "a": 1 }"""
        // Two columns of one patch, the middle at a fifth of the width.
        val corners = listOf(0, 0, 10, 0, 20, 0, 60, 0, 100, 0, 0, 25, 10, 25, 20, 25, 60, 25, 100, 25, 0, 50, 10, 50, 20, 50, 60, 50, 100, 50)
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "create", "handle": 1, "widget": { "kind": "canvas", "width": 100, "height": 50,
                "canvasCommands": [ { "mesh": { "_0": { "columns": 3, "rows": 2, "steps": 2, "isSmooth": false, "corners": $corners,
                "colors": [ ${listOf(color(1, 0), color(0, 1), color(1, 0), color(1, 0), color(0, 1), color(1, 0)).joinToString()} ] } } } ] } },
                { "op": "setRoot", "handle": 1 } ] }""",
        )
        val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
        val blue = listOf(1, 10, 20, 60, 98).map { android.graphics.Color.blue(picture.getPixel(it, 25)) * 100 / 255 }
        assertTrue("$blue", blue.zip(listOf(7, 52, 99, 50, 2)).all { (found, wanted) -> kotlin.math.abs(found - wanted) < 6 })
    }

    private fun placeAfterSwipe(kind: String, disabled: Boolean): Float {
        val rows = (10..60).toList()
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "height": 300.0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "$kind", "height": 200.0, "accessibilityIdentifier": "area", "scrollDisabled": $disabled } }""",
            *rows.map { """{ "op": "create", "handle": $it, "widget": { "kind": "text", "text": "row $it" } }""" }.toTypedArray(),
            """{ "op": "setChildren", "handle": 2, "children": $rows }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithTag("area").performTouchInput { swipe(Offset(20f, 150f), Offset(20f, 100f), 300) }
        composeRule.waitForIdle()
        fun top(node: androidx.compose.ui.test.SemanticsNodeInteraction) = node.getUnclippedBoundsInRoot().top.value
        return top(composeRule.onNodeWithText("row 12", useUnmergedTree = true)) - top(composeRule.onNodeWithTag("area"))
    }

    @Test
    fun aSwipeScrolls() = assertTrue(placeAfterSwipe("scrollView", disabled = false) < 30f)

    @Test
    fun scrollDisabledKeepsAScrollViewStill() = assertTrue(placeAfterSwipe("scrollView", disabled = true) > 30f)

    @Test
    fun aSwipeScrollsAForm() = assertTrue(placeAfterSwipe("form", disabled = false) < 100f)

    @Test
    fun scrollDisabledKeepsAFormStill() = assertTrue(placeAfterSwipe("form", disabled = true) > 100f)

    @Test
    fun scrollDisabledKeepsAListStill() = assertTrue(placeAfterSwipe("list", disabled = true) > 30f)

    @Test
    fun emptyRoomOfAStackLetsTouchesThrough() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "zStack", "width": 200.0, "height": 200.0, "accessibilityIdentifier": "both" } },
                { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "tap", "doubleValue": 1.0 } },
                { "op": "create", "handle": 3, "widget": { "kind": "color", "width": 200.0, "height": 200.0 } },
                { "op": "create", "handle": 4, "widget": { "kind": "vStack", "width": 200.0, "height": 200.0 } },
                { "op": "create", "handle": 5, "widget": { "kind": "spacer" } },
                { "op": "create", "handle": 6, "widget": { "kind": "text", "text": "in front" } },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "setChildren", "handle": 4, "children": [5, 6] },
                { "op": "setChildren", "handle": 1, "children": [2, 4] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )
        composeRule.setContent { MaterialTheme { TepComposeHost(store = store, bridge = bridge) } }
        composeRule.waitForIdle()
        composeRule.onNodeWithTag("both").performTouchInput { click(Offset(width / 2f, height / 2f - 60f)) }
        composeRule.waitForIdle()
        assertEquals("the tap goes to what is behind the spacer", listOf(2L), bridge.clickPlaces.map { it.first })
    }

    @Test
    fun viewThatFitsReportsTheOfferedWidthAlsoInsideIntrinsicSizes() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "proposal", "accessibilityIdentifier": "fits" } },
                { "op": "create", "handle": 2, "widget": { "kind": "color", "width": 80.0, "height": 20.0 } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )
        composeRule.setContent {
            MaterialTheme {
                // As in a menu, which is as wide as its widest item.
                Box(Modifier.width(300.dp)) {
                    Box(Modifier.width(androidx.compose.foundation.layout.IntrinsicSize.Max)) {
                        TepRenderNode(1L, store, bridge)
                    }
                    TepRenderNode(1L, store, bridge)
                }
            }
        }
        composeRule.waitForIdle()
        val widths = bridge.sizeChanges.filter { it.first == 1L }.map { it.second }
        assertTrue("80 dp from the intrinsic size and all 300 dp beside it, got $widths", 80.0 in widths && 300.0 in widths)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1080dp-h720dp-mdpi")
    fun customLayoutHoistsSlotOffsetAndPreservesClickHitTesting() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "zStack", "gestureKind": "geometry", "alignment": "top_leading", "width": 700.0, "height": 260.0, "accessibilityIdentifier": "layout.root" } },
                { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "geometry", "width": 300.0, "frameHorizontalAlignment": "leading", "frameVerticalAlignment": "top" } },
                { "op": "create", "handle": 3, "widget": { "kind": "vStack", "horizontalAlignment": "leading", "offsetX": 20.0, "offsetY": 20.0 } },
                { "op": "create", "handle": 4, "widget": { "kind": "button", "buttonStyle": "plain", "title": "Open Column 1", "accessibilityIdentifier": "col1.button" } },
                { "op": "setChildren", "handle": 3, "children": [4] },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "create", "handle": 5, "widget": { "kind": "group", "gestureKind": "geometry", "width": 300.0, "frameHorizontalAlignment": "leading", "frameVerticalAlignment": "top" } },
                { "op": "create", "handle": 6, "widget": { "kind": "vStack", "horizontalAlignment": "leading", "offsetX": 340.0, "offsetY": 20.0 } },
                { "op": "create", "handle": 7, "widget": { "kind": "button", "buttonStyle": "plain", "title": "Open Column 2", "accessibilityIdentifier": "col2.button" } },
                { "op": "setChildren", "handle": 6, "children": [7] },
                { "op": "setChildren", "handle": 5, "children": [6] },
                { "op": "setChildren", "handle": 1, "children": [2, 5] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = darkColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val rootBounds = composeRule.onNodeWithTag("layout.root").getUnclippedBoundsInRoot()
        val col1Bounds = composeRule.onNodeWithTag("col1.button").getUnclippedBoundsInRoot()
        val col2Bounds = composeRule.onNodeWithTag("col2.button").getUnclippedBoundsInRoot()
        val col1RelX = (col1Bounds.left - rootBounds.left).value
        val col2RelX = (col2Bounds.left - rootBounds.left).value
        assertTrue(
            "Column 1 button should be placed near relative x=20dp (not double-offset), got relX=$col1RelX",
            abs(col1RelX - 20f) <= 4f,
        )
        assertTrue(
            "Column 2 button should be placed near relative x=340dp (not double-offset), got relX=$col2RelX",
            abs(col2RelX - 340f) <= 4f,
        )

        composeRule.onNodeWithTag("col1.button").assertIsDisplayed().performClick()
        composeRule.onNodeWithTag("col2.button").assertIsDisplayed().performClick()
        composeRule.waitForIdle()
        assertTrue("Column 1 button tap must dispatch onClick", bridge.clicks.contains(4L))
        assertTrue("Column 2 button tap must dispatch onClick", bridge.clicks.contains(7L))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1080dp-h720dp-mdpi")
    fun menuExtractsLabelChildrenAndCustomLabelSubmenu() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "menu", "title": "More", "accessibilityIdentifier": "menu.root" } },
                { "op": "create", "handle": 2, "widget": { "kind": "button" } },
                { "op": "create", "handle": 3, "widget": { "kind": "label", "title": "Preferences", "systemImage": "gearshape" } },
                { "op": "setChildren", "handle": 2, "children": [3] },
                { "op": "create", "handle": 4, "widget": { "kind": "menu" } },
                { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Dark Mode" } },
                { "op": "create", "handle": 6, "widget": { "kind": "label", "title": "Appearance", "systemImage": "paintbrush" } },
                { "op": "setChildren", "handle": 4, "children": [5, 6] },
                { "op": "setChildren", "handle": 1, "children": [2, 4] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = darkColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        composeRule.onNodeWithText("More").assertIsDisplayed().performClick()
        composeRule.waitForIdle()

        composeRule.onNodeWithText("Preferences").assertIsDisplayed()
        composeRule.onNodeWithText("Appearance").assertIsDisplayed().performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Dark Mode").assertIsDisplayed()
        composeRule.onNodeWithText("Preferences").performClick()
        composeRule.waitForIdle()
        assertTrue("Clicking Label-backed Menu button should fire onClick", bridge.clicks.contains(2L))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w420dp-h720dp-mdpi")
    fun hStackKeepsTrailingControlsVisibleWithWrappedTextFieldAndLeadingMenu() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 12.0, "horizontalAlignment": "leading", "fillMaxWidth": true } },
                { "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 8.0, "fillMaxWidth": true } },
                { "op": "create", "handle": 3, "widget": { "kind": "popover" } },
                { "op": "create", "handle": 4, "widget": { "kind": "textField", "placeholder": "Search query" } },
                { "op": "setChildren", "handle": 3, "children": [4] },
                { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Analyze", "accessibilityIdentifier": "btn.analyze" } },
                { "op": "setChildren", "handle": 2, "children": [3, 5] },
                { "op": "create", "handle": 6, "widget": { "kind": "hStack", "spacing": 8.0, "fillMaxWidth": true } },
                { "op": "create", "handle": 7, "widget": { "kind": "menu", "title": "Very Long Primary Selection Label That Would Crowd Trailing Button" } },
                { "op": "create", "handle": 8, "widget": { "kind": "spacer" } },
                { "op": "create", "handle": 9, "widget": { "kind": "button", "title": "Options…", "accessibilityIdentifier": "btn.options" } },
                { "op": "setChildren", "handle": 6, "children": [7, 8, 9] },
                { "op": "setChildren", "handle": 1, "children": [2, 6] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = darkColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val analyzeBounds = composeRule.onNodeWithTag("btn.analyze").getUnclippedBoundsInRoot()
        val analyzeWidth = (analyzeBounds.right - analyzeBounds.left).value
        assertTrue("Trailing Analyze button beside popover-wrapped TextField must stay wide, got $analyzeWidth", analyzeWidth >= 56f)

        val optionsBounds = composeRule.onNodeWithTag("btn.options").getUnclippedBoundsInRoot()
        val optionsWidth = (optionsBounds.right - optionsBounds.left).value
        val optionsHeight = (optionsBounds.bottom - optionsBounds.top).value
        assertTrue("Trailing Options button after leading Menu + Spacer must stay full width, got $optionsWidth", optionsWidth >= 54f)
        assertTrue("Trailing Options button must not wrap tall vertically, got $optionsHeight", optionsHeight <= 56f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w600dp-h400dp-mdpi")
    fun zStackSizedByFirstPlacesPrimaryAtLeadingOrigin() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """
            {
              "abiVersion": 1,
              "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "zStack", "alignment": "trailing", "stackSizedBy": "first", "fillMaxWidth": true, "accessibilityIdentifier": "zstack.overlay" } },
                { "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 8.0, "accessibilityIdentifier": "primary.row" } },
                { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Tab One", "lineLimit": 1 } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Tab Two", "lineLimit": 1 } },
                { "op": "setChildren", "handle": 2, "children": [3, 4] },
                { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Badge", "accessibilityIdentifier": "overlay.badge" } },
                { "op": "setChildren", "handle": 1, "children": [2, 5] },
                { "op": "setRoot", "handle": 1 }
              ]
            }
            """.trimIndent(),
        )

        composeRule.setContent {
            MaterialTheme(colorScheme = darkColorScheme()) {
                TepComposeHost(store = store, bridge = bridge)
            }
        }
        composeRule.waitForIdle()

        val rootBounds = composeRule.onNodeWithTag("zstack.overlay").getUnclippedBoundsInRoot()
        val primaryBounds = composeRule.onNodeWithTag("primary.row").getUnclippedBoundsInRoot()
        val badgeBounds = composeRule.onNodeWithTag("overlay.badge").getUnclippedBoundsInRoot()

        assertTrue(
            "Primary child of stackSizedBy=first overlay must stay at leading origin (0dp), got ${(primaryBounds.left - rootBounds.left).value}",
            abs((primaryBounds.left - rootBounds.left).value) <= 4f,
        )
        assertTrue(
            "Trailing overlay badge must stay near trailing edge, got badgeRight=${badgeBounds.right.value} rootRight=${rootBounds.right.value}",
            badgeBounds.left.value > primaryBounds.left.value,
        )
    }

    // MARK: - scrollTo

    /** 60 rows in a 400dp tall window; in the scroll view they are 40dp each, with 36dp of text. */
    private fun scrollFixture(kind: String, extra: String = "", height: () -> androidx.compose.ui.unit.Dp = { 400.dp }): TepStore {
        val store = TepStore()
        val rows = (100L until 160L).toList()
        val content = if (kind == "list") rows else listOf(2L)
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "$kind", "scrollAxes": "vertical"$extra } },
              { "op": "create", "handle": 2, "widget": { "kind": "vStack", "spacing": 0.0 } },
              ${rows.joinToString(",") { """{ "op": "create", "handle": $it, "widget": { "kind": "text", "text": "row $it", "height": 40.0 } }""" }},
              { "op": "setChildren", "handle": 2, "children": [${if (kind == "list") "" else rows.joinToString()}] },
              { "op": "setChildren", "handle": 1, "children": [${content.joinToString()}] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent {
            Box(Modifier.size(300.dp, height())) { TepComposeHost(store = store, bridge = RecordingBridge()) }
        }
        composeRule.waitForIdle()
        return store
    }

    private fun TepStore.scrollTo(handle: Long, anchorY: Double? = null, before: String = "") {
        val anchor = anchorY?.let { """, "anchorX": 0.5, "anchorY": $it""" } ?: ""
        composeRule.runOnIdle {
            applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ $before { "op": "scrollIntoView", "handle": $handle$anchor } ] }""",
            )
        }
        composeRule.waitForIdle()
    }

    private fun rowBounds(handle: Long) = composeRule.onNodeWithText("row $handle").getUnclippedBoundsInRoot()

    @Test
    fun listRowsAreAsHighAsAsked() {
        scrollFixture("list", """, "minListRowHeight": 90.0""")
        // Plain rows are 4 dp apart.
        assertEquals(94f, rowBounds(101).top.value - rowBounds(100).top.value, 1.5f)
    }

    @Test
    fun scrollViewScrollsToAnchorsAndAsLittleAsItTakes() {
        val store = scrollFixture("scrollView")
        store.scrollTo(130, 0.0)
        assertEquals(0f, rowBounds(130).top.value, 2.5f)
        store.scrollTo(131)
        assertEquals("already visible", 0f, rowBounds(130).top.value, 2.5f)
        store.scrollTo(130, 1.0)
        assertEquals(400f, rowBounds(130).bottom.value, 2.5f)
        store.scrollTo(110)
        assertEquals(0f, rowBounds(110).top.value, 2.5f)
        // A row made in the same batch.
        store.scrollTo(
            500, 1.0,
            """{ "op": "create", "handle": 500, "widget": { "kind": "text", "text": "row 500", "height": 40.0 } },
               { "op": "setChildren", "handle": 2, "children": [${(100L until 160L).joinToString()}, 500] },""",
        )
        assertEquals(400f, rowBounds(500).bottom.value, 2.5f)
    }

    @Test
    fun aScrollViewGoesToItsPlaceAtOnceAndLeavesThePageAlone() {
        val store = TepStore()
        val rows = (100L until 160L).toList()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "scrollView", "scrollAxes": "vertical" } },
              { "op": "create", "handle": 2, "widget": { "kind": "vStack", "spacing": 0.0 } },
              { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "above", "height": 350.0 } },
              { "op": "create", "handle": 4, "widget": { "kind": "scrollView", "scrollAxes": "vertical", "height": 200.0 } },
              { "op": "create", "handle": 5, "widget": { "kind": "vStack", "spacing": 0.0 } },
              { "op": "create", "handle": 6, "widget": { "kind": "text", "text": "below", "height": 500.0 } },
              ${rows.joinToString(",") { """{ "op": "create", "handle": $it, "widget": { "kind": "text", "text": "row $it", "height": 40.0 } }""" }},
              { "op": "setChildren", "handle": 5, "children": [${rows.joinToString()}] },
              { "op": "setChildren", "handle": 4, "children": [5] },
              { "op": "setChildren", "handle": 2, "children": [3, 4, 6] },
              { "op": "setChildren", "handle": 1, "children": [2] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { Box(Modifier.size(300.dp, 400.dp)) { TepComposeHost(store = store, bridge = RecordingBridge()) } }
        composeRule.waitForIdle()
        val top = rowBounds(100).top.value
        // Half of the 2,200 points that it can scroll.
        composeRule.mainClock.autoAdvance = false
        composeRule.runOnUiThread {
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ { "op": "scrollIntoView", "handle": 5, "anchorX": 0.0, "anchorY": 0.5, "onlyClosest": true } ] }""",
            )
        }
        androidx.compose.runtime.snapshots.Snapshot.sendApplyNotifications()
        repeat(5) { composeRule.mainClock.advanceTimeByFrame() }
        assertEquals("without an animation it jumps", top - 1100, rowBounds(100).top.value, 2.5f)
        composeRule.mainClock.autoAdvance = true
        composeRule.waitForIdle()
        assertEquals("the page hasn't moved", top - 1100, rowBounds(100).top.value, 2.5f)
        store.scrollTo(159)
        assertEquals("a row is shown in all of them", 400f, rowBounds(159).bottom.value, 2.5f)
    }

    @Test
    fun aRowGoesToTheMiddleOfAScrollViewThatGetsLower() {
        var height by mutableStateOf(400.dp)
        val store = scrollFixture("scrollView") { height }
        store.scrollTo(130, 0.5)
        assertEquals(200f, rowBounds(130).run { (top + bottom) / 2 }.value, 2.5f)
        // As above a keyboard that comes in: lower with each frame, and the app asks again each time.
        composeRule.mainClock.autoAdvance = false
        while (height > 200.dp) {
            composeRule.runOnUiThread {
                height -= 20.dp
                store.applyMutationBatchJson(
                    """{ "abiVersion": 1, "mutations": [ { "op": "scrollIntoView", "handle": 130, "anchorX": 0.5, "anchorY": 0.5 } ] }""",
                )
            }
            androidx.compose.runtime.snapshots.Snapshot.sendApplyNotifications()
            composeRule.mainClock.advanceTimeByFrame()
        }
        composeRule.mainClock.autoAdvance = true
        composeRule.waitForIdle()
        assertEquals(100f, rowBounds(130).run { (top + bottom) / 2 }.value, 2.5f)
    }

    @Test
    fun scrollViewStaysAtItsAnchorUntilScrolledAway() = staysAtItsAnchor("scrollView", rows = 2, padding = 2.5f)

    @Test
    fun listStaysAtItsAnchorUntilScrolledAway() = staysAtItsAnchor("list", rows = 1, padding = 24f)

    private fun staysAtItsAnchor(kind: String, rows: Int, padding: Float) {
        val store = scrollFixture(kind, """, "scrollAnchorX": 0.5, "scrollAnchorY": 1.0""")
        assertEquals("starts at the bottom", 400f, rowBounds(159).bottom.value, padding)
        fun add(row: Long) {
            composeRule.runOnIdle {
                store.applyMutationBatchJson(
                    """{ "abiVersion": 1, "mutations": [
                      { "op": "create", "handle": $row, "widget": { "kind": "text", "text": "row $row", "height": 40.0 } },
                      { "op": "setChildren", "handle": $rows, "children": [${(100L..row).joinToString()}] } ] }""",
                )
            }
            composeRule.waitForIdle()
        }
        add(160)
        assertEquals("follows what is added", 400f, rowBounds(160).bottom.value, padding)
        store.scrollTo(110, 0.0)
        add(161)
        assertEquals("stays where it was scrolled to", 0f, rowBounds(110).top.value, padding)
        store.scrollTo(161, 1.0)
        add(162)
        assertEquals("follows again at the bottom", 400f, rowBounds(162).bottom.value, padding)
    }

    @Test
    fun listComposesAndShowsFarRows() {
        val store = scrollFixture("list")
        composeRule.onNodeWithText("row 150").assertDoesNotExist()
        store.scrollTo(150)
        assertTrue(rowBounds(150).top.value >= 0f && rowBounds(150).bottom.value <= 401f)
        assertTrue("came in from below", rowBounds(150).top.value > 200f)
        store.scrollTo(120, 0.5)
        val middle = (rowBounds(120).top.value + rowBounds(120).bottom.value) / 2
        assertEquals(200f, middle, 2f)
        store.scrollTo(100, 0.0)
        assertTrue(rowBounds(100).top.value >= 0f)
        store.scrollTo(159, 1.0)
        assertTrue(rowBounds(159).bottom.value <= 401f)
    }

    private fun clicksOnOverlap(frontAllowsHits: Boolean): List<Long> {
        val store = TepStore()
        val hits = if (frontAllowsHits) "" else """, "allowsHitTesting": false"""
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "zStack" } },
              { "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "tap" } },
              { "op": "create", "handle": 3, "widget": { "kind": "color", "width": 200.0, "height": 80.0 } },
              { "op": "create", "handle": 4, "widget": { "kind": "group", "gestureKind": "tap"$hits } },
              { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "front", "width": 100.0, "height": 40.0$hits } },
              { "op": "setChildren", "handle": 2, "children": [3] },
              { "op": "setChildren", "handle": 4, "children": [5] },
              { "op": "setChildren", "handle": 1, "children": [2, 4] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        val bridge = RecordingBridge()
        composeRule.setContent { TepComposeHost(store = store, bridge = bridge) }
        composeRule.onNodeWithText("front", useUnmergedTree = true).performTouchInput { click() }
        composeRule.waitForIdle()
        return bridge.clicks
    }

    @Test
    fun touchesGoToTheViewInFront() = assertEquals(listOf(4L), clicksOnOverlap(frontAllowsHits = true))

    @Test
    fun touchesPassThroughWithoutHitTesting() = assertEquals(listOf(2L), clicksOnOverlap(frontAllowsHits = false))

    @Test
    fun accessibilityTraitsAndCombinedElements() {
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
              { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Title", "accessibilityTraits": ["header", "selected"] } },
              { "op": "create", "handle": 3, "widget": { "kind": "vStack", "accessibilityChildren": "combine" } },
              { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "One" } },
              { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Two" } },
              { "op": "create", "handle": 6, "widget": { "kind": "vStack", "accessibilityChildren": "ignore", "accessibilityLabel": "Summary" } },
              { "op": "create", "handle": 7, "widget": { "kind": "text", "text": "Detail" } },
              { "op": "setChildren", "handle": 3, "children": [4, 5] },
              { "op": "setChildren", "handle": 6, "children": [7] },
              { "op": "setChildren", "handle": 1, "children": [2, 3, 6] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { TepComposeHost(store = store, bridge = RecordingBridge()) }
        composeRule.onNodeWithText("Title").assert(isHeading()).assertIsSelected()
        val combined = composeRule.onNodeWithText("One").fetchSemanticsNode().config[SemanticsProperties.Text].map { it.text }
        assertEquals(listOf("One", "Two"), combined)
        composeRule.onNodeWithContentDescription("Summary").assertExists()
        composeRule.onNodeWithText("Detail").assertDoesNotExist()
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aShadowHasTheShapeOfWhatIsDrawnUnlessTheViewHasABackground() {
        show("""{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "page" } }""", """{ "op": "setRoot", "handle": 1 }""")
        val activity = TepPictures.activity!!.get()!!
        val (red, blue, white) = listOf(Triple(1, 0, 0), Triple(0, 0, 1), Triple(1, 1, 1)).map { (r, g, b) -> """{ "r": $r, "g": $g, "b": $b, "a": 1 }""" }
        val shadow = """"shadowColor": $red, "shadowRadius": 0"""
        fun picture(vararg widgets: String): (Int, Int) -> String {
            val store = TepStore()
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 1, "widget": { "kind": "group", "width": 80, "height": 80 } }, ${widgets.joinToString()},
                    { "op": "setChildren", "handle": 1, "children": [2] }, { "op": "setRoot", "handle": 1 } ] }""",
            )
            val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
            assertEquals(80 to 80, picture.width to picture.height)
            return { x, y ->
                when (picture.getPixel(x, y)) {
                    android.graphics.Color.RED -> "red"
                    android.graphics.Color.BLUE -> "blue"
                    android.graphics.Color.WHITE -> "white"
                    android.graphics.Color.TRANSPARENT -> "clear"
                    else -> "other"
                }
            }
        }
        // The square is from 20 to 60, and its shadow from 35 to 75.
        fun square(more: String) = """{ "op": "create", "handle": 2, "widget": { "kind": "color", "width": 40, "height": 40, "fillColor": $blue, $shadow, "shadowX": 15, "shadowY": 15,
            "padding": { "top": 20, "leading": 20, "bottom": 20, "trailing": 20 } $more } }"""
        val plain = picture(square(""))
        assertEquals(listOf("blue", "red", "red", "clear", "clear"), listOf(plain(40, 40), plain(70, 50), plain(50, 70), plain(70, 25), plain(10, 10)))
        val onWhite = picture(square(""", "paddingInsideBackground": true, "background": $white"""))
        assertEquals(listOf("blue", "white", "white"), listOf(onWhite(40, 40), onWhite(70, 50), onWhite(10, 10)))
        // Each view of a stack has one.
        val stack = picture(
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 40, $shadow, "shadowX": 0, "shadowY": 30 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "width": 20, "height": 20, "fillColor": $blue } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "width": 20, "height": 20, "fillColor": $blue } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
        )
        val top = (0 until 80).first { stack(10, it) == "blue" }
        assertEquals(listOf("red", "clear", "red", "clear"), listOf(stack(10, top + 40), stack(40, top + 40), stack(70, top + 40), stack(40, top + 10)))
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aViewTurnsAndFadesWithItsBackground() {
        show("""{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "page" } }""", """{ "op": "setRoot", "handle": 1 }""")
        /** How opaque the pixels across the middle and down the middle are, where there are any. */
        fun alphas(more: String): Pair<List<Int>, List<Int>> {
            val store = TepStore()
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 1, "widget": { "kind": "zStack", "width": 100, "height": 100 } },
                    { "op": "create", "handle": 2, "widget": { "kind": "color", "width": 40, "height": 20, "fillColor": { "r": 0, "g": 0, "b": 1, "a": 1 }, "background": { "r": 1, "g": 1, "b": 1, "a": 1 },
                        "paddingInsideBackground": true, "padding": { "top": 10, "leading": 10, "bottom": 10, "trailing": 10 }, $more } },
                    { "op": "setChildren", "handle": 1, "children": [2] }, { "op": "setRoot", "handle": 1 } ] }""",
            )
            val picture = composeRule.runOnIdle { TepPictures.draw(TepPictures.activity!!.get()!!, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
            fun Iterable<Pair<Int, Int>>.seen() = map { (x, y) -> android.graphics.Color.alpha(picture.getPixel(x, y)) }.filter { it > 0 }
            return (0 until 100).map { it to 50 }.seen() to (0 until 100).map { 50 to it }.seen()
        }
        val (across, down) = alphas(""""rotationDegrees": 90""")
        assertEquals(40 to 60, across.size to down.size)
        val (faded, _) = alphas(""""opacity": 0.5""")
        assertEquals(60, faded.size)
        assertTrue("$faded", faded.all { it in 126..129 })
    }

    @Test
    fun aScreenReaderGetsLabelsValuesAndHintsAndNothingOfHiddenViews() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "42", "accessibilityLabel": "Used", "accessibilityValue": "42 percent", "accessibilityIdentifier": "used" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "text": "Save", "accessibilityHint": "Keeps the note", "accessibilityIdentifier": "save" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "vStack", "accessibilityHidden": true } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Ornament" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val used = composeRule.onNodeWithTag("used").fetchSemanticsNode().config
        assertEquals(listOf("Used"), used[SemanticsProperties.ContentDescription])
        assertEquals("42 percent", used[SemanticsProperties.StateDescription])
        val save = composeRule.onNodeWithTag("save").fetchSemanticsNode().config
        assertEquals("Keeps the note", save[androidx.compose.ui.semantics.SemanticsActions.OnClick].label)
        assertNotNull(save[androidx.compose.ui.semantics.SemanticsActions.OnClick].action)
        composeRule.onNodeWithText("Ornament").assertDoesNotExist()
    }

    @Test
    fun partOfAnAppCanHaveTheOtherDirection() {
        val store = TepStore()
        val rtl = """"layoutDirection": "rightToLeft""""
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
              { "op": "create", "handle": 2, "widget": { "kind": "hStack" } },
              { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "A" } },
              { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "B" } },
              { "op": "create", "handle": 5, "widget": { "kind": "hStack", $rtl } },
              { "op": "create", "handle": 6, "widget": { "kind": "text", "text": "C", $rtl } },
              { "op": "create", "handle": 7, "widget": { "kind": "text", "text": "D", $rtl, "accessibilitySortPriority": 3 } },
              { "op": "setChildren", "handle": 2, "children": [3, 4] },
              { "op": "setChildren", "handle": 5, "children": [6, 7] },
              { "op": "setChildren", "handle": 1, "children": [2, 5] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { TepComposeHost(store = store, bridge = RecordingBridge()) }
        fun left(text: String) = composeRule.onNodeWithText(text).getUnclippedBoundsInRoot().left
        assertTrue(left("A") < left("B"))
        assertTrue(left("D") < left("C"))
        assertEquals(-3f, composeRule.onNodeWithText("D").fetchSemanticsNode().config[SemanticsProperties.TraversalIndex])
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun sheetIsAsTallAsItsDetent() {
        val bounds = sheetBounds(""""detentHeights": [180]""")
        assertEquals(180f, (bounds.bottom - bounds.top).value, 1f)
    }

    @Test
    fun sheetInALargeWindowIsAsTallAsItsDetent() {
        val bounds = sheetBounds(""""detentHeights": [180]""")
        assertEquals(180f, (bounds.bottom - bounds.top).value, 1f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun sheetWithSeveralDetentsStartsHalfOpen() {
        // The drag handle is above the content.
        assertEquals(420f, sheetBounds(""""detentFractions": [0.5, 1.0]""").top.value, 40f)
    }

    private fun sheetBounds(detents: String): DpRect {
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } },
              { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } },
              { "op": "create", "handle": 3, "widget": { "kind": "vStack" } },
              { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Inside", $detents } },
              { "op": "setChildren", "handle": 3, "children": [4] },
              { "op": "setChildren", "handle": 1, "children": [2, 3] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { TepComposeHost(store = store, bridge = RecordingBridge()) }
        composeRule.waitForIdle()
        return composeRule.onNodeWithTag("tepui.sheet").getUnclippedBoundsInRoot()
    }

    @Test
    fun controlSizeChangesButtonHeights() {
        val sizes = listOf("mini", "small", "regular", "large", "extraLarge")
        val creates = sizes.mapIndexed { i, size ->
            """{ "op": "create", "handle": ${i + 2}, "widget": { "kind": "button", "title": "$size", "buttonStyle": "bordered", "controlSize": "$size", "accessibilityIdentifier": "$size" } }"""
        }.joinToString()
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "create", "handle": 1, "widget": { "kind": "vStack" } }, $creates,
              { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6] }, { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { TepComposeHost(store = store, bridge = RecordingBridge()) }
        val heights = sizes.map { size ->
            composeRule.onNodeWithTag(size).getUnclippedBoundsInRoot().let { (it.bottom - it.top).value }
        }
        assertEquals("$heights", listOf(28f, 32f), heights.take(2))
        // Robolectric's font is taller than a real one, so only the order of the rest is certain.
        assertTrue("$heights", heights[2] >= 40f && heights[3] >= heights[2] + 8f && heights[4] >= heights[3] + 8f)
    }

    @Test
    fun aSmallButtonIsAsHighAsItsOwnLabel() {
        fun button(handle: Int, name: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "button", "buttonStyle": "bordered", "controlSize": "small", "accessibilityIdentifier": "$name" } }"""
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            button(2, "low"), button(3, "high"),
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "width": 30.0, "height": 10.0 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "color", "width": 30.0, "height": 60.0 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [4] }""",
            """{ "op": "setChildren", "handle": 3, "children": [5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun height(name: String) = composeRule.onNodeWithTag(name).getUnclippedBoundsInRoot().let { (it.bottom - it.top).value }
        assertEquals(32f, height("low"), 1f)
        assertTrue("${height("high")}", height("high") >= 60f)
    }

    @Test
    fun controlSizeChangesProgressSpinnerSizes() {
        val sizes = listOf("mini", "small", "regular", "large", "extraLarge")
        val creates = sizes.mapIndexed { i, size ->
            """{ "op": "create", "handle": ${i + 2}, "widget": { "kind": "progress", "progressViewStyle": "circular", "controlSize": "$size", "accessibilityIdentifier": "progress-$size" } }"""
        }.joinToString()
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "create", "handle": 1, "widget": { "kind": "vStack" } }, $creates,
              { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6] }, { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { TepComposeHost(store = store, bridge = RecordingBridge()) }
        val heights = sizes.map { size ->
            composeRule.onNodeWithTag("progress-$size").getUnclippedBoundsInRoot().let { (it.bottom - it.top).value }
        }
        assertEquals("$heights", listOf(16f, 24f, 40f, 48f, 56f), heights)
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE) // with real fonts
    fun textShrinksToFitDownToItsMinimum() {
        val store = TepStore()
        fun text(handle: Int, text: String, width: Int, minimum: Double) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "text", "text": "$text", "fontSize": 20, "lineLimit": 1, "width": $width, "minimumScaleFactor": $minimum } }"""
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
              ${text(2, "Fits", 300, 0.5)}, ${text(3, "A little too long", 120, 0.5)}, ${text(4, "Much too long for the room it has", 60, 0.5)},
              { "op": "setChildren", "handle": 1, "children": [2, 3, 4] }, { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { TepComposeHost(store = store, bridge = RecordingBridge()) }
        composeRule.waitForIdle()
        val sizes = listOf("Fits", "A little too long", "Much too long for the room it has").map { text ->
            val results = mutableListOf<TextLayoutResult>()
            composeRule.onNodeWithText(text).fetchSemanticsNode().config[SemanticsActions.GetTextLayoutResult].action!!(results)
            results[0].layoutInput.style.fontSize.value to results[0].hasVisualOverflow
        }
        assertEquals("$sizes", 20f to false, sizes[0])
        assertTrue("$sizes", sizes[1].first > 10f && sizes[1].first < 20f && !sizes[1].second)
        assertEquals("$sizes", 10f to true, sizes[2])
    }

    private fun show(vararg mutations: String): Pair<TepStore, RecordingBridge> {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${mutations.joinToString()} ] }""")
        composeRule.setContent { TepComposeHost(store = store, bridge = bridge) }
        composeRule.waitForIdle()
        return store to bridge
    }

    /** An endless measuring would hang it: Compose measures a view again that is asked for a size after that. */
    @Test(timeout = 60_000)
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aLayoutHearsTheHeightItIsOfferedAndAsksItsViewsForTheirs() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "width": 100, "height": 200 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "zStack", "gestureKind": "geometry", "fillMaxWidth": true, "fillMaxHeight": true, "alignment": "top_leading", "layoutHeights": [0, 40, 1000000, -1, 40] } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "geometry", "measuresIdealHeight": true, "width": 100, "placedHeight": 120, "askedSizes": [100, 80] } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "accessibilityIdentifier": "fills" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "group", "gestureKind": "geometry", "measuresIdealHeight": true, "width": 100, "placedHeight": 80, "askedSizes": [100, 80, 100, 0] } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "vStack", "spacing": 0 } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "color", "height": 30, "width": 20 } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "color", "aspectRatio": 1, "aspectRatioContentMode": "fit", "accessibilityIdentifier": "square" } }""",
            """{ "op": "setChildren", "handle": 6, "children": [7, 8] }""",
            """{ "op": "setChildren", "handle": 5, "children": [6] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(Triple(2L, 100.0, 200.0), bridge.sizeChanges.last { it.first == 2L })
        assertEquals(100.0 to 80.0, bridge.answers[Triple(3L, 100.0, 80.0)])
        composeRule.onNodeWithTag("fills").assertHeightIsEqualTo(120.dp)
        // A square under 30 dp: 50 in a room of 80, and none of it in a room of 0.
        assertEquals(50.0 to 80.0, bridge.answers[Triple(5L, 100.0, 80.0)])
        assertEquals(30.0, bridge.answers[Triple(5L, 100.0, 0.0)]!!.second, 0.5)
        composeRule.onNodeWithTag("square").assertHeightIsEqualTo(50.dp)
        // Its own height, whatever it was given.
        assertEquals(130.0, bridge.sizeChanges.last { it.first == 5L }.third, 0.5)
        assertEquals(0, (1L..9L).count { it != 2L && store.nodes[it]?.bars?.own?.layoutHeights != null })
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aViewInALayoutTellsItsNewWidthWhenItsTextGrows() {
        fun text(words: String) = """"handle": 4, "widget": { "kind": "text", "text": "$words" }"""
        var first: Pair<TepStore, RecordingBridge>? = null
        for (width in listOf("", """, "width": 30""")) {
            val (store, bridge) = first ?: show(
                    """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 0 } }""",
                    """{ "op": "create", "handle": 2, "widget": { "kind": "zStack", "gestureKind": "geometry", "maxWidth": 30, "alignment": "top_leading" } }""",
                    """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "geometry", "measuresIdealHeight": true, "askedSizes": [10000, 10000] } }""",
                    """{ "op": "create", ${text("row")} }""",
                    """{ "op": "create", "handle": 5, "widget": { "kind": "color", "fillMaxWidth": true, "height": 20 } }""",
                    """{ "op": "setChildren", "handle": 3, "children": [4] }""",
                    """{ "op": "setChildren", "handle": 2, "children": [3] }""",
                    """{ "op": "setChildren", "handle": 1, "children": [2, 5] }""",
                    """{ "op": "setRoot", "handle": 1 }""",
                ).also { first = it }
            fun update(change: String) {
                store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", $change } ] }""")
                composeRule.waitForIdle()
            }
            update(""""handle": 3, "widget": { "kind": "group", "gestureKind": "geometry", "measuresIdealHeight": true, "askedSizes": [10000, 10000] $width }""")
            update(text("row"))
            val short = bridge.answers[Triple(3L, 10000.0, 10000.0)]!!.first
            update(text("much longer text"))
            val long = bridge.answers[Triple(3L, 10000.0, 10000.0)]!!.first
            assertTrue("$width: $short $long", long > 2 * short)
            for (widest in listOf(30, 130)) {
                update(""""handle": 2, "widget": { "kind": "zStack", "gestureKind": "geometry", "maxWidth": $widest, "alignment": "top_leading" }""")
                assertEquals("$width", widest.toDouble(), bridge.sizeChanges.last { it.first == 2L }.second, 0.5)
            }
            update(""""handle": 2, "widget": { "kind": "zStack", "gestureKind": "geometry", "maxWidth": 30, "alignment": "top_leading" }""")
        }
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aFullScreenCoverFillsAPhoneAndOnlyTheAppClosesIt() = fullScreenCover(360f)

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun aFullScreenCoverFillsAWideWindowTooAndItsExitCommandGetsBack() = fullScreenCover(1280f, exits = true)

    private fun fullScreenCover(width: Float, exits: Boolean = false) {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true, "coversWindow": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "keyPress", "subtitle": "exitCommand", "isOn": $exits } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Cover" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val bounds = composeRule.onNodeWithTag("tepui.sheet").getUnclippedBoundsInRoot()
        assertEquals(width to 800f, (bounds.right - bounds.left).value to (bounds.bottom - bounds.top).value)
        composeRule.onNodeWithTag("tepui.sheet").performTouchInput { swipeDown(durationMillis = 100) }
        composeRule.runOnUiThread { (org.robolectric.shadows.ShadowDialog.getLatestDialog() as androidx.activity.ComponentDialog).onBackPressedDispatcher.onBackPressed() }
        composeRule.waitForIdle()
        assertEquals(emptyList<Long>(), bridge.clicks)
        assertEquals(if (exits) listOf(3L to "escape") else emptyList(), bridge.keyPresses)
        composeRule.onNodeWithText("Cover").assertExists()
    }

    @Test
    fun aCoverHasTheSchemeItsContentAsksFor() = assertEquals(false, coverHasDarkIcons(cover = "dark"))

    @Test
    fun aCoverHasTheSchemeItsWindowsViewsAskForUnlessItAsksForAnother() = assertEquals(false, coverHasDarkIcons(window = "dark"))

    @Test
    fun aCoverInALightWindowIsLight() = assertEquals(true, coverHasDarkIcons())

    /** Those of the status bar, which are chosen by the theme in the cover. */
    private fun coverHasDarkIcons(window: String? = null, cover: String? = null): Boolean {
        show(
            """{ "op": "preferredColorScheme", "text": ${window?.let { "\"$it\"" }} }""",
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true, "coversWindow": true, "preferredColorScheme": ${cover?.let { "\"$it\"" }} } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Cover" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val dialog = org.robolectric.shadows.ShadowDialog.getLatestDialog().window!!
        return androidx.core.view.WindowCompat.getInsetsController(dialog, dialog.decorView).isAppearanceLightStatusBars
    }

    private fun lockedSheet(locked: Boolean): RecordingBridge = show(
        """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } }""",
        """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
        """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Form", "interactiveDismissDisabled": $locked } }""",
        """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
        """{ "op": "setRoot", "handle": 1 }""",
    ).second.also {
        composeRule.onNodeWithText("Form").assertExists()
        composeRule.onNodeWithTag("tepui.sheet").performTouchInput { swipeDown(startY = 0f, endY = 3000f, durationMillis = 100) }
        composeRule.waitForIdle()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSwipeClosesASheet() {
        assertTrue(lockedSheet(false).clicks.contains(1L))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSwipeDoesNotCloseALockedSheet() {
        assertFalse(lockedSheet(true).clicks.contains(1L))
        composeRule.onNodeWithText("Form").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSheetHasTheHeightThatTheAppChoosesAndTellsTheOneItIsDraggedTo() {
        fun content(detent: Double) = """{ "kind": "group", "detentHeights": [120], "detentFractions": [0.5, 1], "sheetDetent": $detent, "hidesSheetHandle": true }"""
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": ${content(0.5)} }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Form" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun height() = composeRule.onNodeWithTag("tepui.sheet").getUnclippedBoundsInRoot().let { 800f - it.top.value }
        assertEquals(400f, height(), 1f)
        // A screen reader finds only what is in the sheet.
        composeRule.onNodeWithText("Base").assertDoesNotExist()
        store.applyMutationBatchJson("""{"abiVersion":1,"mutations":[{"op":"update","handle":3,"widget":${content(120.0)}}]}""")
        composeRule.waitForIdle()
        assertEquals(120f, height(), 1f)
        composeRule.onNodeWithTag("tepui.sheet").performTouchInput { swipe(center, center - androidx.compose.ui.geometry.Offset(0f, 290f), durationMillis = 2000) }
        composeRule.waitForIdle()
        assertEquals(400f, height(), 1f)
        assertEquals(3L to 0.5, bridge.doubleChanges.last())
        assertTrue(bridge.clicks.isEmpty())
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSheetGrowsBeforeItsContentScrolls() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "scrollView", "detentFractions": [0.5, 1], "sheetDetent": 0.5 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Long", "height": 3000.0 } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun sheet() = composeRule.onNodeWithTag("tepui.sheet").getUnclippedBoundsInRoot().top.value
        fun scrolled() = sheet() - composeRule.onNodeWithText("Long").getUnclippedBoundsInRoot().top.value
        val (low, start) = sheet() to scrolled()
        fun drag() {
            composeRule.onNodeWithTag("tepui.sheet").performTouchInput { swipe(Offset(180f, 300f), Offset(180f, 20f), durationMillis = 2000) }
            composeRule.waitForIdle()
        }
        drag()
        assertTrue("${sheet()} was $low", sheet() < low - 250)
        assertEquals(start, scrolled(), 30f)
        drag()
        assertTrue("${scrolled()}", scrolled() > start + 200)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1000dp-h900dp-mdpi")
    fun aSheetInAWideWindowHasTheSizeThatTheAppAsksFor() {
        fun content(more: String) = """"handle": 3, "widget": { "kind": "text", "text": "Form" $more }"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", ${content("")} }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun size(): Pair<Float, Float> {
            composeRule.waitForIdle()
            // The content is 16 dp inside the sheet.
            return composeRule.onNodeWithTag("tepui.sheet").getUnclippedBoundsInRoot().let { (it.right - it.left).value to (it.bottom - it.top).value }
        }
        assertEquals(360f, size().first, 34f)
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", ${content(""", "sheetWidth": 840, "sheetHeight": 760""")} } ] }""")
        assertEquals(840f, size().first, 34f)
        assertEquals(760f, size().second, 34f)
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", ${content(""", "sheetWidth": 0, "sheetHeight": 0""")} } ] }""")
        assertTrue("${size()}", size().first < 200)
    }

    @Test
    fun aScrollViewThatIsLetGoAsksWhereToStop() {
        val asked = mutableListOf<Offset>()
        val speeds = mutableListOf<Offset>()
        val bridge = object : RecordingBridge() {
            override fun whereToStop(handle: Long, end: Offset, velocity: Offset): Offset {
                asked.add(end)
                speeds.add(velocity)
                return Offset(0f, 210f)
            }
        }
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
            { "op": "create", "handle": 1, "widget": { "kind": "scrollView", "scrollAxes": "vertical", "scrollSnap": "own", "width": 200, "height": 200, "accessibilityIdentifier": "scroller" } },
            { "op": "create", "handle": 2, "widget": { "kind": "color", "fillColor": { "r": 1, "g": 0, "b": 0, "a": 1 }, "width": 200, "height": 2000, "accessibilityIdentifier": "content" } },
            { "op": "setChildren", "handle": 1, "children": [2] }, { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { MaterialTheme { TepComposeHost(store = store, bridge = bridge) } }
        fun top(tag: String) = composeRule.onNodeWithTag(tag, useUnmergedTree = true).fetchSemanticsNode().positionInRoot.y / composeRule.density.density
        composeRule.onNodeWithTag("scroller").performTouchInput { swipeUp(durationMillis = 80) }
        composeRule.waitForIdle()
        assertEquals("$asked", 1, asked.size)
        assertTrue("$asked $speeds", asked[0].x == 0f && asked[0].y > 200 && speeds[0].y > 400)
        assertEquals(210f, top("scroller") - top("content"), 1.5f)
    }

    @Test
    fun submitLabelSetsTheKeyboardActionAndStillSubmits() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "textField", "text": "abc", "submitLabel": "search", "textContentType": "emailAddress" } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val field = composeRule.onNodeWithText("abc")
        assertEquals(ImeAction.Search, field.fetchSemanticsNode().config[SemanticsProperties.ImeAction])
        field.performImeAction()
        assertTrue(bridge.clicks.contains(1L))
    }

    @Test
    fun navigationBarCanBeHidden() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Page", "navigationTitle": "Title", "navigationBarHidden": true } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Page").assertExists()
        composeRule.onNodeWithText("Title").assertDoesNotExist()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 2, "widget": { "kind": "text", "text": "Page", "navigationTitle": "Title" } } ] }""",
        )
        composeRule.onNodeWithText("Title").assertExists()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aPageCanHaveALargeTitle() {
        fun page(large: Boolean) =
            """{ "kind": "text", "text": "Page", "navigationTitle": "Title", "hasLargeTitle": $large }"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": ${page(false)} }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun top() = composeRule.onNodeWithText("Page").getUnclippedBoundsInRoot().top
        val inline = top()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 2, "widget": ${page(true)} } ] }""")
        composeRule.onNodeWithText("Title").assertExists()
        assertTrue(top() > inline + 40.dp)
    }

    @Test
    fun rowsInASectionAreAsTallAsOtherRows() {
        fun text(handle: Int, text: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "text", "text": "$text" } }"""
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list", "listStyle": "insetGrouped" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "section", "title": "Head", "sectionHasFooterView": true } }""",
            text(3, "One"), text(4, "Two"),
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Three" } }""",
            text(6, "Foot"), text(7, "Loose"),
            """{ "op": "setChildren", "handle": 2, "children": [3, 4, 5, 6] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 7] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun top(text: String) = composeRule.onNodeWithText(text).getUnclippedBoundsInRoot().top.value
        val one = top("One")
        val two = top("Two")
        assertTrue("$one $two", two - one >= 48f)
        assertTrue(top("Head") < one && top("Three") - two >= 48f && top("Foot") > top("Three") && top("Loose") > top("Foot"))
        composeRule.onNodeWithText("Three").performClick()
        assertTrue(bridge.clicks.contains(5L))
    }

    @Test
    fun positionsAreReportedWhenAskedForAndWhileScrolling() {
        fun box(handle: Int, reports: Boolean) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "group", "gestureKind": "geometry", "height": 300, "width": 100, "reportsPosition": $reports } }"""
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "scrollView", "height": 400, "width": 200, "accessibilityIdentifier": "scroll" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack", "spacing": 0 } }""",
            box(3, false), box(4, true), box(5, false),
            """{ "op": "setChildren", "handle": 2, "children": [3, 4, 5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(setOf(4L), bridge.positions.keys)
        val before = bridge.positions.getValue(4).second
        composeRule.onNodeWithTag("scroll").performTouchInput { swipeUp(startY = 350f, endY = 150f, durationMillis = 400) }
        composeRule.waitForIdle()
        assertTrue("$before ${bridge.positions}", before - bridge.positions.getValue(4).second > 50)
    }

    private fun gestureBox(kind: String, value: Int, child: String = "") = arrayOf(
        """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
        """{ "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "$kind", "doubleValue": $value } }""",
        """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Target", "width": 100, "height": 100 } }""",
        """{ "op": "setChildren", "handle": 2, "children": [3] }""",
        """{ "op": "setChildren", "handle": 1, "children": [2] }""",
        """{ "op": "setRoot", "handle": 1 }""",
    )

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-xhdpi")
    fun tapsSayWhereTheyWereInDp() {
        val (_, bridge) = show(*gestureBox("tap", 1))
        composeRule.onNodeWithText("Target").performTouchInput { click(Offset(40f, 60f)) }
        composeRule.waitForIdle()
        assertEquals(listOf(Triple(2L, 20.0, 30.0)), bridge.clickPlaces)
    }

    @Test
    fun aRowWithAMenuIsStillSelectedByATapAndOpensItWhenHeld() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "contextMenu", "listRowIndex": 7 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Row" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Delete" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "contextMenu", "gestureKind": "tap", "doubleValue": 1, "listRowIndex": 8 } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Opens" } }""",
            """{ "op": "setChildren", "handle": 5, "children": [6] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Row").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(listOf(1L to 7), bridge.selectionChanges)
        composeRule.onNodeWithText("Delete").assertDoesNotExist()
        composeRule.onNodeWithText("Row").performTouchInput { longClick() }
        composeRule.waitForIdle()
        assertEquals("holding selects nothing", listOf(1L to 7), bridge.selectionChanges)
        composeRule.onNodeWithText("Delete").performClick()
        composeRule.onNodeWithText("Opens").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(listOf(4L, 5L), bridge.clicks)
    }

    @Test
    fun aViewStaysCenteredOnItsPositionWhateverItsSize() {
        fun view(width: Int) =
            """"widget": { "kind": "color", "color": { "r": 1.0, "g": 0.0, "b": 0.0, "a": 1.0 }, "accessibilityIdentifier": "it", "offsetX": 200.0, "offsetY": 100.0, "shiftX": -0.5, "shiftY": -0.5, "width": $width.0, "height": 60.0 }"""
        val space = """"accessibilityIdentifier": "space", "alignment": "top_leading", "fillMaxWidth": true, "fillMaxHeight": true"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "zStack", $space } }""",
            """{ "op": "create", "handle": 2, ${view(100)} }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun check(width: Float, isMirrored: Boolean = false) {
            val (space, it) = listOf("space", "it").map { composeRule.onNodeWithTag(it).fetchSemanticsNode().boundsInRoot }
            assertEquals(width, it.width, 1f)
            assertEquals(200f, if (isMirrored) space.right - it.center.x else it.center.x - space.left, 1f)
            assertEquals(100f, it.center.y - space.top, 1f)
        }
        check(100f)
        composeRule.runOnIdle { store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [{ "op": "update", "handle": 2, ${view(300)} }] }""") }
        check(300f)
        composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [{ "op": "update", "handle": 1, "widget": { "kind": "zStack", "layoutDirection": "rightToLeft", $space } }] }""")
        }
        check(300f, isMirrored = true)
    }

    @Test
    fun aPartOfTheWindowHasAColorSchemeOfItsOwn() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Light" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "vStack", "preferredColorScheme": "dark" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Dark" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Again", "preferredColorScheme": "light" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun luminance(text: String): Float {
            val results = mutableListOf<androidx.compose.ui.text.TextLayoutResult>()
            composeRule.onNodeWithText(text).fetchSemanticsNode().config[androidx.compose.ui.semantics.SemanticsActions.GetTextLayoutResult].action!!(results)
            return results.single().layoutInput.style.color.luminance()
        }
        val (outside, inside, again) = listOf("Light", "Dark", "Again").map(::luminance)
        assertTrue("$outside $inside $again", outside < 0.3f && inside > 0.7f && again < 0.3f)
    }

    @Test
    fun aTableRowIsOpenedByATapWhereTheAppSaysWhatThatDoes() {
        fun row(first: Int, action: String) = arrayOf(
            """{ "op": "create", "handle": $first, "widget": { "kind": "tableRow" } }""",
            """{ "op": "create", "handle": ${first + 1}, "widget": { "kind": "contextMenu" $action } }""",
            """{ "op": "create", "handle": ${first + 2}, "widget": { "kind": "text", "text": "Row $first" } }""",
            """{ "op": "setChildren", "handle": ${first + 1}, "children": [${first + 2}] }""",
            """{ "op": "setChildren", "handle": $first, "children": [${first + 1}] }""",
        )
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "table", "columnTitles": ["Name"], "totalRowCount": 2, "visibleRowEnd": 2 } }""",
            *row(10, """, "gestureKind": "tap", "doubleValue": 1"""),
            *row(20, ""),
            """{ "op": "setChildren", "handle": 1, "children": [10, 20] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Row 10").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(listOf(11L), bridge.clicks)
        fun selected() = bridge.textChanges.filter { it.second.startsWith("select:") }
        assertEquals(emptyList<Pair<Long, String>>(), selected())
        composeRule.onNodeWithText("Row 20").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(listOf(1L to "select:1"), selected())
    }

    @Test
    fun aDisabledFieldLosesTheFocusForGood() {
        // Without touch, as here, Android gives the focus to the first view when none has it. The device test sees to that.
        fun changes(bridge: RecordingBridge) = bridge.focusChanges.filter { it.first == 3L }
        fun held(more: String) = """{ "kind": "textField", "placeholder": "held", "text": "", "accessibilityIdentifier": "held", $more }"""
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "textField", "placeholder": "other", "text": "", "accessibilityIdentifier": "other" } }""",
            """{ "op": "create", "handle": 3, "widget": ${held(""""isFocused": false""")} }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun update(more: String) {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 3, "widget": ${held(more)} } ] }""")
            composeRule.waitForIdle()
        }
        composeRule.onNodeWithTag("held", useUnmergedTree = true).performClick()
        update(""""isFocused": true""")
        assertEquals(listOf(3L to true), changes(bridge))
        update(""""isFocused": true, "isDisabled": true""")
        assertEquals(listOf(3L to true, 3L to false), changes(bridge))
        update(""""isFocused": false, "isDisabled": true""")
        update(""""isFocused": false""")
        assertEquals("it doesn't come back", listOf(3L to true, 3L to false), changes(bridge))
    }

    @Test
    fun aTapGivesTheFocusToAFocusableView() {
        val focusable = """"isFocused": false, "takesFocusOnClick": true"""
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "textField", "placeholder": "first", "text": "" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "vStack", $focusable } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Page" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Inside" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "scrollView", $focusable } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "text", "text": "Scrolls" } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Keyboard only", "isFocused": false } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 5] }""",
            """{ "op": "setChildren", "handle": 6, "children": [7] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 8, 6] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun tap(text: String) {
            composeRule.onNodeWithText(text).performTouchInput { click() }
            composeRule.waitForIdle()
        }
        val taken = { bridge.focusChanges.filter { it.second && it.first in listOf(3L, 6L, 8L) }.map { it.first } }
        tap("Inside")
        tap("Keyboard only")
        assertEquals("a button takes its own taps", listOf(5L) to emptyList<Long>(), bridge.clicks to taken())
        tap("Page")
        assertEquals(listOf(3L), taken())
        tap("Scrolls")
        assertEquals(listOf(3L, 6L), taken())
    }

    @Test
    fun aWindowKeepsTheFrameOfItsView() {
        val corner = """"frameHorizontalAlignment": "leading", "frameVerticalAlignment": "top""""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "width": 200, "height": 100, $corner } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Inside" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val window = composeRule.onRoot().getUnclippedBoundsInRoot()
        fun check(left: Float) = composeRule.onNodeWithText("Inside").getUnclippedBoundsInRoot().let {
            assertEquals(left, it.left.value, 1f)
            assertEquals("the frame is in the middle", (window.bottom.value - 100) / 2, it.top.value, 1f)
        }
        check((window.right.value - 200) / 2)
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 1, "widget": { "kind": "group", "height": 100, $corner } } ] }""")
        composeRule.waitForIdle()
        check(0f)
    }

    /** A chart or a shape of the app's own is drawn at the size that was read last, which isn't what it needs. */
    @Test
    fun aViewThatReadsItsSizeShrinksWithTheStack() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 0, "width": 60, "height": 40 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "zStack", "gestureKind": "geometry", "fillMaxWidth": true, "fillMaxHeight": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "drawn", "width": 60, "height": 500 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(listOf(40.0), bridge.sizeChanges.map { it.third }.distinct())
    }

    /** A page with something that scrolls takes what is left of a stack, but no less than the rows beside that need. */
    @Test
    fun aPageInAStackThatIsTooLowStaysBelowWhatIsBeforeIt() {
        fun row(handle: Int) = arrayOf(
            """{ "op": "create", "handle": $handle, "widget": { "kind": "hStack", "minHeight": 48, "accessibilityIdentifier": "row $handle" } }""",
            """{ "op": "create", "handle": ${handle + 1}, "widget": { "kind": "text", "text": "in $handle" } }""",
            """{ "op": "setChildren", "handle": $handle, "children": [${handle + 1}] }""",
        )
        fun page(handle: Int, height: Int) = arrayOf(
            *row(handle), *row(handle + 2), *row(handle + 4),
            """{ "op": "create", "handle": ${handle + 6}, "widget": { "kind": "vStack", "spacing": 0, "width": 200, "height": $height } }""",
            """{ "op": "create", "handle": ${handle + 7}, "widget": { "kind": "zStack" } }""",
            """{ "op": "create", "handle": ${handle + 8}, "widget": { "kind": "vStack", "spacing": 0 } }""",
            """{ "op": "create", "handle": ${handle + 9}, "widget": { "kind": "scrollView", "scrollAxes": "vertical", "accessibilityIdentifier": "scroll $handle" } }""",
            """{ "op": "create", "handle": ${handle + 10}, "widget": { "kind": "color", "width": 50, "height": 1000 } }""",
            """{ "op": "setChildren", "handle": ${handle + 9}, "children": [${handle + 10}] }""",
            """{ "op": "setChildren", "handle": ${handle + 8}, "children": [${handle + 2}, ${handle + 9}, ${handle + 4}] }""",
            """{ "op": "setChildren", "handle": ${handle + 7}, "children": [${handle + 8}] }""",
            """{ "op": "setChildren", "handle": ${handle + 6}, "children": [$handle, ${handle + 7}] }""",
        )
        show(
            *page(10, 80), *page(30, 300),
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [16, 36] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun place(tag: String) = composeRule.onNodeWithTag(tag).getUnclippedBoundsInRoot().let { it.top.value to it.bottom.value }
        for (first in listOf(10, 30)) {
            val rows = listOf(first, first + 2, first + 4).map { place("row $it") }
            assertTrue("$rows", rows.zipWithNext().all { (above, below) -> above.second <= below.first + 1 } && rows.all { it.second - it.first > 47 })
        }
        val scroll = place("scroll 30")
        assertEquals("what is left of 300", 300f - 3 * 48, scroll.second - scroll.first, 1f)
    }

    @Test
    fun rowsAndAFormShareTheHeightOfAStack() {
        fun row(handle: Int) = arrayOf(
            """{ "op": "create", "handle": $handle, "widget": { "kind": "hStack", "accessibilityIdentifier": "row $handle" } }""",
            """{ "op": "create", "handle": ${handle + 1}, "widget": { "kind": "zStack", "fillMaxWidth": true, "fillMaxHeight": true } }""",
            """{ "op": "create", "handle": ${handle + 2}, "widget": { "kind": "text", "text": "in $handle" } }""",
            """{ "op": "setChildren", "handle": ${handle + 1}, "children": [${handle + 2}] }""",
            """{ "op": "setChildren", "handle": $handle, "children": [${handle + 1}] }""",
        )
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 200, "height": 300, "spacing": 0 } }""",
            *row(10), *row(20), *row(30), *row(40),
            """{ "op": "create", "handle": 4, "widget": { "kind": "vStack", "width": 200, "height": 200, "spacing": 0 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "vStack" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [30, 40] }""",
            """{ "op": "setChildren", "handle": 5, "children": [1, 4] }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "form", "accessibilityIdentifier": "form" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "width": 50, "height": 1000 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [10, 20, 2] }""",
            """{ "op": "setRoot", "handle": 5 }""",
        )
        val heights = listOf("row 10", "row 20", "form", "row 30", "row 40").map { tag ->
            composeRule.onNodeWithTag(tag).getUnclippedBoundsInRoot().let { it.bottom.value - it.top.value }
        }
        assertTrue("$heights", heights.all { it in 99f..101f })
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aStackThatIsTooLowCutsNothing() {
        val long = "Many lines that give way first, since a text of several lines can do with fewer of them and still be read"
        fun text(handle: Int, text: String) = """{ "op": "create", "handle": $handle, "widget": { "kind": "text", "text": "$text" } }"""
        fun button(handle: Int, title: String) = """{ "op": "create", "handle": $handle, "widget": { "kind": "button", "title": "$title" } }"""
        fun framed(handle: Int, height: Int, down: String, children: String, measured: Boolean = false) = arrayOf(
            """{ "op": "create", "handle": $handle, "widget": { "kind": "group", "width": 160, "height": $height, "frameVerticalAlignment": "$down" } }""",
            """{ "op": "create", "handle": ${handle + 1}, "widget": { "kind": "vStack", "spacing": 4 } }""",
            """{ "op": "setChildren", "handle": ${handle + 1}, "children": [$children] }""",
            """{ "op": "create", "handle": ${handle + 60}, "widget": { "kind": "group", "gestureKind": "geometry" } }""",
            """{ "op": "setChildren", "handle": ${handle + 60}, "children": [${handle + 1}] }""",
            """{ "op": "setChildren", "handle": $handle, "children": [${if (measured) handle + 60 else handle + 1}] }""",
        )
        show(
            text(10, "Line"), text(20, "First"), button(21, "Tight"), text(22, "Third"), text(30, long), text(31, "Last"),
            text(40, "Top one"), text(41, "Top two"), text(42, "Top three"),
            text(50, "Page"), """{ "op": "create", "handle": 51, "widget": { "kind": "spacer" } }""", button(52, "Done"),
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 40 } }""",
            *framed(2, 60, "center", "20, 21, 22", measured = true), *framed(4, 80, "center", "30, 31"), *framed(6, 30, "top", "40, 41, 42"), *framed(8, 40, "center", "50, 51, 52"),
            """{ "op": "setChildren", "handle": 1, "children": [10, 2, 4, 6, 8] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun place(text: String) = composeRule.onNodeWithText(text).getUnclippedBoundsInRoot().let { it.top.value to it.bottom.value }
        fun height(text: String) = place(text).let { it.second - it.first }
        val line = height("Line")
        for (text in listOf("First", "Third", "Last", "Top one", "Top two", "Top three", "Page")) assertEquals(text, line, height(text), 1f)
        assertTrue("a button keeps its height: ${height("Tight")} ${height("Done")}", height("Tight") >= 39f && height("Done") >= 39f)
        // The frames are at 40 below what comes before, and as high as they say.
        val first = place("Line").second + 40
        val (above, below) = first - place("First").first to place("Third").second - (first + 60)
        assertTrue("it sticks out at both ends: $above $below", above > 5 && kotlin.math.abs(above - below) < 2)
        val lines = height(long) / line
        assertTrue("several lines give way: $lines", lines > 0.9f && lines < 4f && place(long).second <= place("Last").first && height(long) + 4 + line <= 81)
        assertEquals("at the top only the bottom sticks out", first + 60 + 40 + 80 + 40, place("Top one").first, 2f)
        assertTrue("in order: ${place("Page")} ${place("Done")}", place("Page").second <= place("Done").first + 1)
    }

    /** Two rows in a list; the content of each comes when it is asked for, as from the app. */
    private fun showFilledWhenOpened(): RecordingBridge {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "contextMenu", "fillsWhenOpened": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Held" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "swipeActions", "subtitle": "trailing", "isOn": true, "fillsWhenOpened": true } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Swiped" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        bridge.onBool = { handle, _ ->
            val (kind, title, base, button) = if (handle == 2L) listOf("contextMenu", "Copy", 3, 6) else listOf("swipeActions", "Toss", 5, 7)
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": $button, "widget": { "kind": "button", "title": "$title" } },
                    { "op": "update", "handle": $handle, "widget": { "kind": "$kind", "subtitle": "trailing", "isOn": true } },
                    { "op": "setChildren", "handle": $handle, "children": [$base, $button] }
                ] }""",
            )
        }
        return bridge
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE) // with real fonts
    fun controlsTakeTheRoomTheyShowAndAFingerFindsThemBesideIt() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "toggle", "labelsHidden": true, "accessibilityIdentifier": "switch" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "button", "title": "One", "buttonStyle": "bordered", "accessibilityIdentifier": "one" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "stepper", "accessibilityIdentifier": "stepper" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "spacer", "height": 30 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "vStack", "spacing": 0 } }""",
            """{ "op": "setChildren", "handle": 5, "children": [1, 4, 2, 3] }""",
            """{ "op": "setRoot", "handle": 5 }""",
        )
        fun height(tag: String) = composeRule.onNodeWithTag(tag, useUnmergedTree = true).getUnclippedBoundsInRoot().run { (bottom - top).value }
        assertEquals("a switch", 32f, height("switch"), 1f)
        assertEquals("a button", 40f, height("one"), 1f)
        assertEquals("a stepper", 40f, height("stepper"), 1f)
        fun tap(tag: String, x: Float, y: Float) {
            composeRule.onNodeWithTag(tag, useUnmergedTree = true).performTouchInput { down(Offset(x, y)); up() }
            composeRule.waitForIdle()
        }
        // Above and below there is nothing else.
        tap("switch", 20f, 37f)
        tap("one", 20f, -3f)
        assertEquals(listOf(1L to true) to listOf(2L), bridge.boolChanges to bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE) // with real fonts
    fun theTabBarHasMaterialsHeightAndGrowsWithTheText() {
        val scale = mutableStateOf(1f)
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["Home", "More"], "tabIcons": ["home", "settings"], "selectedIndex": 0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "color", "accessibilityIdentifier": "page" } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent {
            CompositionLocalProvider(LocalDensity provides androidx.compose.ui.unit.Density(1f, scale.value)) { TepComposeHost(store = store, bridge = RecordingBridge()) }
        }
        fun height() = composeRule.onNodeWithText("Home", useUnmergedTree = false).getUnclippedBoundsInRoot().run { (bottom - top).value }
        assertEquals(64f, height(), 1f)
        scale.value = 2f
        composeRule.waitForIdle()
        assertTrue("${height()}", height() > 70f)
    }

    @Test
    fun aPullDownMenuIsFilledWhenItOpensOrForAShortcutInIt() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "menu", "fillsWhenOpened": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "More" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "menu", "title": "Other", "fillsWhenOpened": true } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "vStack" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setChildren", "handle": 4, "children": [1, 3] }""",
            """{ "op": "setRoot", "handle": 4 }""",
        )
        bridge.onBool = { handle, _ ->
            val (title, item, children) = if (handle == 1L) Triple("", 5, "5, 2") else Triple("Other", 6, "6")
            val key = if (handle == 3L) """, "acceleratorKey": "k", "acceleratorModifiers": ["Ctrl"]""" else ""
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": $item, "widget": { "kind": "button", "title": "Item $item"$key } },
                    { "op": "update", "handle": $handle, "widget": { "kind": "menu", "title": "$title" } },
                    { "op": "setChildren", "handle": $handle, "children": [$children] }
                ] }""",
            )
        }
        composeRule.onNodeWithText("More").performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Item 5").performClick()
        composeRule.waitForIdle()
        assertEquals(listOf(5L), bridge.clicks)
        assertEquals(listOf(1L to true), bridge.boolChanges)
        composeRule.onNodeWithText("Other").requestFocus()
        composeRule.onNodeWithText("Other").performKeyInput { withKeyDown(Key.CtrlLeft) { pressKey(Key.K) } }
        composeRule.waitForIdle()
        assertEquals("the button in the menu that was never open", listOf(5L, 6L), bridge.clicks)
    }

    @Test
    fun aMenuIsFilledWhenItOpens() {
        val bridge = showFilledWhenOpened()
        assertEquals(emptyList<Pair<Long, Boolean>>(), bridge.boolChanges)
        composeRule.onNodeWithText("Held").performTouchInput { longClick() }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Copy").performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Held").performTouchInput { longClick() }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Copy").performClick()
        composeRule.waitForIdle()
        assertEquals(listOf(6L, 6L), bridge.clicks)
        assertEquals("asked for only once", listOf(2L to true), bridge.boolChanges)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun swipeActionsAreFilledWhenTheRowIsTouched() {
        val bridge = showFilledWhenOpened()
        val row = composeRule.onNodeWithText("Swiped")
        row.performTouchInput { down(center) }
        composeRule.waitForIdle() // the app answers between two movements
        row.performTouchInput {
            repeat(10) { moveBy(Offset(-30f, 0f)) }
            up()
        }
        composeRule.waitForIdle()
        assertEquals(listOf(4L to true), bridge.boolChanges)
        assertEquals(listOf(7L), bridge.clicks)
        row.performTouchInput { swipe(center, center - Offset(2000f, 0f), durationMillis = 300) }
        composeRule.waitForIdle()
        assertEquals("a quick swipe acts once too", listOf(7L, 7L), bridge.clicks)
        row.performTouchInput { swipe(center, center - Offset(100f, 0f), durationMillis = 600) }
        composeRule.waitForIdle()
        val button = composeRule.onNodeWithText("Toss").assertIsDisplayed().getUnclippedBoundsInRoot()
        assertTrue("the button only has its own room: $button", button.right - button.left < 200.dp)
        assertEquals("both quick swipes and this one show the actions", listOf(true, false, true, false, true), bridge.hoverChanges.filter { it.first == 4L }.map { it.second })
    }

    @Test
    fun negativeSpacingMakesViewsOverlap() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": -10 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "shape", "shapeKind": "rectangle", "width": 30, "height": 30, "accessibilityIdentifier": "one" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "shape", "shapeKind": "rectangle", "width": 30, "height": 30, "accessibilityIdentifier": "two" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val one = composeRule.onNodeWithTag("one", useUnmergedTree = true).getUnclippedBoundsInRoot()
        val two = composeRule.onNodeWithTag("two", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertEquals(20f, (two.left - one.left).value, 0.6f)
    }

    @Test
    fun aDoubleTapNeedsTwoTaps() {
        val (_, bridge) = show(*gestureBox("tap", 2))
        composeRule.onNodeWithText("Target").performTouchInput { click() }
        composeRule.mainClock.advanceTimeBy(1000)
        composeRule.waitForIdle()
        assertTrue("${bridge.clicks}", bridge.clicks.isEmpty())
        composeRule.onNodeWithText("Target").performTouchInput { doubleClick() }
        composeRule.waitForIdle()
        assertEquals(listOf(2L), bridge.clicks)
    }

    @Test
    fun aSingleTapReachesTheTapAroundADoubleTap() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "tap", "doubleValue": 1 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "tap", "doubleValue": 2 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Target" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Target").performTouchInput { click() }
        composeRule.mainClock.advanceTimeBy(1000)
        composeRule.waitForIdle()
        assertEquals(listOf(1L), bridge.clicks)
        composeRule.onNodeWithText("Target").performTouchInput { doubleClick() }
        composeRule.mainClock.advanceTimeBy(1000)
        composeRule.waitForIdle()
        assertEquals(listOf(1L, 2L), bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-xhdpi")
    fun dragsAreInDpAndZeroDistanceBeginsAtTouchDown() {
        val (_, bridge) = show(*gestureBox("drag", 0))
        composeRule.onNodeWithText("Target").performTouchInput { down(Offset(20f, 20f)) }
        composeRule.waitForIdle()
        val (phase, at) = bridge.drags.single()
        assertEquals("changed", phase)
        assertEquals(at.take(2), at.drop(2))
        composeRule.onNodeWithText("Target").performTouchInput { moveTo(Offset(80f, 20f)); up() }
        composeRule.waitForIdle()
        assertEquals("ended" to listOf(at[0], at[1], at[0] + 30, at[1]), bridge.drags.last())
    }

    @Test
    fun aScrollViewTakesADragThatBeganInsideIt() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "scrollView", "height": 200, "width": 200 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack", "spacing": 0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "drag", "doubleValue": 0 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Target", "width": 200, "height": 900, "frameVerticalAlignment": "top" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Target").performTouchInput {
            down(Offset(50f, 150f))
            repeat(10) { moveBy(Offset(0f, -10f)) }
            up()
        }
        composeRule.waitForIdle()
        println("drags ${bridge.drags.map { it.first }}")
        assertEquals(1, bridge.drags.count { it.first != "changed" })
    }

    @OptIn(androidx.compose.ui.test.ExperimentalTestApi::class)
    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-xhdpi")
    fun continuousHoverSaysWhereThePointerIs() {
        val (_, bridge) = show(*gestureBox("hover", 1))
        composeRule.onNodeWithText("Target").performMouseInput { moveTo(Offset(20f, 20f)); moveBy(Offset(10f, 0f)) }
        composeRule.waitForIdle()
        assertTrue("${bridge.hoverChanges}", bridge.hoverChanges.none { it == 2L to true })
        val (first, last) = bridge.hoverPlaces.first() to bridge.hoverPlaces.last()
        assertEquals(first.first + 5, last.first, 0.01)
        assertEquals(first.second, last.second, 0.01)
    }

    @Test
    fun pagesShowTheirDotsUnlessTheAppHidesThem() {
        fun tabs(dots: String) =
            """{ "kind": "tabView", "tabViewStyle": "page", "options": ["", ""], "selectedIndex": 0, "pageDots": "$dots" }"""
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "One" } }""",
            """{ "op": "create", "handle": 2, "widget": ${tabs("never")} }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        composeRule.onNodeWithText("One").assertExists()
        composeRule.onNodeWithContentDescription("Page 2").assertDoesNotExist()
        for (dots in listOf("always", "background")) {
            composeRule.runOnIdle {
                store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 2, "widget": ${tabs(dots)} } ] }""")
            }
            composeRule.onNodeWithContentDescription("Page 2").assertExists()
        }
    }

    @Test
    fun aSidebarOfTabsHasTitlesActionsAndViewsAroundTheTabs() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Page" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Above" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Below" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Add" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0,
                "prefersTabSidebar": true, "tabSections": ["", "Library"], "tabParts": ["header", "bottomBar", "actions:1"] } }""",
            """{ "op": "setChildren", "handle": 5, "children": [1, 2, 3, 4] }""",
            """{ "op": "setRoot", "handle": 5 }""",
        )
        val places = listOf("Above", "One", "Library", "Two", "Below").map { composeRule.onNodeWithText(it).fetchSemanticsNode().boundsInRoot }
        assertEquals(places.sortedBy { it.top }, places)
        val title = places[2]
        val add = composeRule.onNodeWithText("Add").fetchSemanticsNode().boundsInRoot
        assertTrue("$add $title", add.left > title.left && add.center.y in title.top - 12..title.bottom + 12)
        assertTrue(composeRule.onNodeWithText("Page").fetchSemanticsNode().boundsInRoot.left > add.right)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSmallSearchFieldIsAButtonUntilItIsUsed() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Results" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "searchBar", "text": "", "placeholder": "Find", "isSearchMinimized": true } }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        composeRule.onNode(hasSetTextAction()).assertDoesNotExist()
        composeRule.onNodeWithContentDescription("Find").performClick()
        composeRule.onNode(hasSetTextAction()).assertIsFocused()
        composeRule.onNode(hasSetTextAction()).performTextInput("a")
        composeRule.waitForIdle()
        assertEquals("a", bridge.textChanges.last().second)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h700dp-mdpi")
    fun aBottomBarGoesAwayOnScrollingDownAndComesBack() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "scrollView", "navigationTitle": "Page", "bottomBarMinimizes": "onScrollDown", "accessibilityIdentifier": "area" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "height": 3000, "width": 100 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Archive", "toolbarPlacement": "bottomBar" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "toolbar" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 5, "children": [2, 4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Archive").assertIsDisplayed()
        composeRule.onNodeWithTag("area").performTouchInput { swipeUp() }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Archive").assertDoesNotExist()
        composeRule.onNodeWithText("Page").assertIsDisplayed()
        composeRule.onNodeWithTag("area").performTouchInput { swipeDown() }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Archive").assertIsDisplayed()
    }

    /** One of 100 by 100 in the middle of 300 by 300, with 1000 of red in it. */
    private fun smallScrollView(axes: String, shows: Boolean): Array<String> {
        val length = if (axes == "horizontal") """"width": 1000, "height": 50""" else """"width": 50, "height": 1000"""
        return arrayOf(
            """{ "op": "create", "handle": 1, "widget": { "kind": "zStack", "width": 300, "height": 300 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "scrollView", "scrollAxes": "$axes", "scrollShowsOverflow": $shows, "width": 100, "height": 100, "accessibilityIdentifier": "area" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", $length, "fillColor": { "r": 1.0, "g": 0.0, "b": 0.0, "a": 1.0 }, "accessibilityIdentifier": "red" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""", """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aScrollViewShowsWhatIsBeyondItsEdgesIfItShould() {
        show()
        val activity = TepPictures.activity!!.get()!!
        for (axes in listOf("horizontal", "vertical")) for (shows in listOf(false, true)) {
            val store = TepStore()
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${smallScrollView(axes, shows).joinToString()} ] }""")
            val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), 300.0, 300.0, 1.0) }!!
            fun isRed(along: Int): Boolean {
                val places = (100 until 200).map { if (axes == "horizontal") picture.getPixel(along, it) else picture.getPixel(it, along) }
                return places.any { android.graphics.Color.alpha(it) > 200 && android.graphics.Color.red(it) > 200 && android.graphics.Color.blue(it) < 50 }
            }
            assertEquals("$axes $shows", listOf(false, true, shows), listOf(isRed(50), isRed(150), isRed(250)))
        }
    }

    @Test
    fun aScrollViewThatShowsMoreScrollsToItsEndAndNoFurther() {
        show(*smallScrollView("vertical", true))
        fun top() = composeRule.onNodeWithTag("red").getUnclippedBoundsInRoot().top.value
        val start = top()
        composeRule.onNodeWithTag("area").performTouchInput { swipeUp() }
        composeRule.waitForIdle()
        assertTrue("${top()}", top() < start - 50)
        repeat(20) { composeRule.onNodeWithTag("area").performTouchInput { swipeUp() } }
        composeRule.waitForIdle()
        assertEquals(start - 900, top(), 1f)
    }

    /** Points go from (x, y) to (x + 2y + 30, 5 - y), so the view leans over, stands on its head and is moved. */
    private val leaningPage = arrayOf(
        """{ "op": "create", "handle": 1, "widget": { "kind": "zStack", "width": 200, "height": 100, "alignment": "top_leading", "accessibilityIdentifier": "room" } }""",
        """{ "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "tap", "projection": [1, 0, 0, 2, -1, 0, 30, 45, 1] } }""",
        """{ "op": "create", "handle": 3, "widget": { "kind": "color", "width": 40, "height": 40, "fillColor": { "r": 1.0, "g": 0.0, "b": 0.0, "a": 1.0 } } }""",
        """{ "op": "setChildren", "handle": 2, "children": [3] }""", """{ "op": "setChildren", "handle": 1, "children": [2] }""",
        """{ "op": "setRoot", "handle": 1 }""",
    )

    @Test
    fun aFingerFindsAViewWhereItsProjectionShowsIt() {
        val (_, bridge) = show(*leaningPage)
        val room = composeRule.onNodeWithTag("room").getUnclippedBoundsInRoot()
        fun tap(x: Int, y: Int) = composeRule.onRoot().performTouchInput { click(Offset((room.left + x.dp).toPx(), (room.top + y.dp).toPx())) }
        // (10, 35) of the view is shown at (110, 10); at (10, 10) there is nothing of it any more.
        tap(10, 10)
        composeRule.runOnIdle { assertEquals(0, bridge.clicks.size) }
        tap(110, 10)
        composeRule.runOnIdle { assertEquals(listOf(2L), bridge.clicks.toList()) }
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aLeaningProjectionIsDrawnInItsPlace() {
        show()
        val store = TepStore()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${leaningPage.joinToString()} ] }""")
        val picture = composeRule.runOnIdle { TepPictures.draw(TepPictures.activity!!.get()!!, store, RecordingBridge(), 200.0, 100.0, 1.0) }!!
        fun isRed(x: Int, y: Int) = picture.getPixel(x, y).let { android.graphics.Color.alpha(it) > 200 && android.graphics.Color.red(it) > 200 }
        // Its rows go from the left at the bottom, 45, to the right at the top, 5.
        assertEquals(listOf(true, false, true, false, true), listOf(isRed(110, 10), isRed(50, 10), isRed(60, 38), isRed(110, 38), isRed(85, 25)))
    }

    @Test
    fun ctrlFGoesToTheSearchField() = ctrlF(isMinimized = false)

    @Test
    fun ctrlFOpensASmallSearchField() = ctrlF(isMinimized = true)

    private fun ctrlF(isMinimized: Boolean) {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "button", "title": "Result" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "searchBar", "text": "", "isSearchMinimized": $isMinimized } }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        composeRule.onNodeWithText("Result").requestFocus()
        composeRule.onNodeWithText("Result").performKeyInput {
            keyDown(Key.CtrlLeft)
            pressKey(Key.F)
            keyUp(Key.CtrlLeft)
        }
        composeRule.waitForIdle()
        composeRule.onNode(hasSetTextAction()).assertIsFocused()
    }

    /// A button in a wrapper with a gesture that goes first.
    private fun buttonIn(gesture: String): RecordingBridge = show(
        """{ "op": "create", "handle": 1, "widget": { "kind": "button", "title": "Inside" } }""",
        """{ "op": "create", "handle": 2, "widget": { "kind": "group", $gesture, "gestureGoesFirst": true } }""",
        """{ "op": "setChildren", "handle": 2, "children": [1] }""",
        """{ "op": "setRoot", "handle": 2 }""",
    ).second

    @Test
    fun aTapOfHighPriorityTakesTheButtonsClick() {
        val bridge = buttonIn(""""gestureKind": "tap", "doubleValue": 1""")
        composeRule.onNodeWithText("Inside").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(1, bridge.clickPlaces.count { it.first == 2L })
        assertEquals(0, bridge.clicks.count { it == 1L })
    }

    @Test
    fun aDragOfHighPriorityLeavesTheClickToTheButton() {
        val bridge = buttonIn(""""gestureKind": "drag", "doubleValue": 10""")
        composeRule.onNodeWithText("Inside").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(1, bridge.clicks.count { it == 1L })
        composeRule.onNodeWithText("Inside").performTouchInput { down(center); moveBy(Offset(40f, 0f)); moveBy(Offset(-40f, 0f)); up() }
        composeRule.waitForIdle()
        assertEquals(1, bridge.clicks.count { it == 1L })
    }

    @Test
    fun aLongPressOfHighPriorityTakesTheTouchOnlyOnceItIsLong() {
        val bridge = buttonIn(""""gestureKind": "longPress"""")
        composeRule.onNodeWithText("Inside").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(1, bridge.clicks.count { it == 1L })
        composeRule.onNodeWithText("Inside").performTouchInput { longClick() }
        composeRule.waitForIdle()
        assertEquals(1, bridge.clicks.count { it == 1L })
        assertEquals(listOf(2L), bridge.longPresses)
    }

    @Test
    fun aBarSaysHowManyRowsAreSelected() {
        val store = TepStore()
        val bridge = RecordingBridge()
        var dispatcher: androidx.activity.OnBackPressedDispatcher? = null
        val mutations = listOf(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "list", "navigationTitle": "Names", "title": "2 selected" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Ada" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${mutations.joinToString()} ] }""")
        composeRule.setContent {
            dispatcher = androidx.activity.compose.LocalOnBackPressedDispatcherOwner.current?.onBackPressedDispatcher
            TepComposeHost(store = store, bridge = bridge)
        }
        composeRule.onNodeWithText("2 selected").assertIsDisplayed()
        composeRule.onNodeWithText("Names").assertDoesNotExist()
        composeRule.onNodeWithContentDescription("Close").performClick()
        composeRule.runOnIdle { dispatcher!!.onBackPressed() }
        composeRule.waitForIdle()
        assertEquals(listOf(2L to -1, 2L to -1), bridge.selectionChanges)
        composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 2, "widget": { "kind": "list", "navigationTitle": "Names" } } ] }""")
        }
        composeRule.onNodeWithText("Names").assertIsDisplayed()
        composeRule.onNodeWithContentDescription("Close").assertDoesNotExist()
    }

    @Test
    fun aLongPressTakesAsLongAsTheAppSays() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Hold" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "longPress", "doubleValue": 2 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        val text = composeRule.onNodeWithText("Hold")
        text.performTouchInput { down(center); advanceEventTime(1200); up() }
        composeRule.waitForIdle()
        assertEquals(emptyList<Long>(), bridge.longPresses)
        text.performTouchInput { down(center); advanceEventTime(2200); up() }
        composeRule.waitForIdle()
        assertEquals(listOf(2L), bridge.longPresses)
    }

    @Test
    fun screenReadersGetTheActions() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Row", "accessibilityActions": ["named:Delete", "default", "adjustable", "escape", "scroll"] } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val row = composeRule.onNodeWithText("Row")
        val actions = row.fetchSemanticsNode().config[androidx.compose.ui.semantics.SemanticsActions.CustomActions]
        assertEquals(listOf("Delete"), actions.map { it.label })
        composeRule.runOnIdle { actions.single().action() }
        row.performSemanticsAction(androidx.compose.ui.semantics.SemanticsActions.OnClick)
        row.performSemanticsAction(androidx.compose.ui.semantics.SemanticsActions.SetProgress) { it(1f) }
        row.performSemanticsAction(androidx.compose.ui.semantics.SemanticsActions.SetProgress) { it(0f) }
        row.performSemanticsAction(androidx.compose.ui.semantics.SemanticsActions.Dismiss)
        row.performSemanticsAction(androidx.compose.ui.semantics.SemanticsActions.ScrollBy) { it(0f, 100f) }
        row.performSemanticsAction(androidx.compose.ui.semantics.SemanticsActions.ScrollBy) { it(0f, -100f) }
        assertEquals(
            listOf(0 to false, 1 to false, 2 to true, 2 to false, 3 to false, 4 to true, 4 to false), bridge.accessibilityActions,
        )
    }

    @Test
    fun aSoundPlaysAsOftenAsAskedAndTellsOfItsEnd() {
        val file = java.io.File.createTempFile("tone", ".wav")
        org.robolectric.shadows.ShadowMediaPlayer.addMediaInfo(
            org.robolectric.shadows.util.DataSource.toDataSource(file.path), org.robolectric.shadows.ShadowMediaPlayer.MediaInfo(100, 0),
        )
        val ends = mutableListOf<Pair<Long, Boolean>>()
        val bridge = object : TepEventBridge by RecordingBridge() {
            override fun onSoundFinished(id: Long, isWhole: Boolean) { ends += id to isWhole }
        }
        val store = TepStore()
        composeRule.setContent { TepComposeHost(store, bridge) }
        fun ask(id: Int, action: String, path: String, loops: Int = 0) = composeRule.runOnIdle {
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ { "op": "sound", "sound":
                    { "id": $id, "action": "$action", "path": "$path", "volume": 0.5, "loops": $loops, "position": 0 } } ] }""",
            )
        }
        val looper = org.robolectric.Shadows.shadowOf(android.os.Looper.getMainLooper())
        ask(1, "play", file.path, loops = 2)
        looper.idleFor(java.time.Duration.ofMillis(250))
        assertEquals(emptyList<Pair<Long, Boolean>>(), ends)
        looper.idleFor(java.time.Duration.ofMillis(500))
        assertEquals(listOf(1L to true), ends)

        ask(2, "play", file.path)
        ask(2, "stop", file.path)
        ask(3, "play", "/no/such/file")
        looper.idleFor(java.time.Duration.ofMillis(500))
        assertEquals(listOf(1L to true, 3L to false), ends)
    }

    @Test
    fun aFileThatAnotherAppOpensIsCopiedForTheApp() {
        val activity = (composeRule as androidx.compose.ui.test.junit4.AndroidComposeTestRule<*, *>).activity
        fun provide(authority: String, owner: String) = org.robolectric.Shadows.shadowOf(activity.packageManager).addOrUpdateProvider(
            android.content.pm.ProviderInfo().apply { this.authority = authority; packageName = owner; name = "$owner.Files" },
        )
        provide("org.mail.files", "org.mail")
        provide("own.files", activity.packageName)
        val mail = android.net.Uri.parse("content://org.mail.files/1")
        val own = android.net.Uri.parse("content://own.files/secret")
        for (uri in listOf(mail, own)) {
            org.robolectric.Shadows.shadowOf(activity.contentResolver).registerInputStream(uri, "Dear Ada".byteInputStream())
        }
        val received = java.util.concurrent.CopyOnWriteArrayList<Pair<Long, TepChosenFile>>()
        val bridge = object : TepEventBridge by RecordingBridge() {
            override fun onFilesChosen(id: Long, files: List<TepChosenFile>, error: String?) { files.forEach { received += id to it } }
        }
        composeRule.runOnIdle {
            openFromOtherApp(activity, own, bridge)
            openFromOtherApp(activity, mail, bridge)
        }
        composeRule.waitUntil(10_000) {
            org.robolectric.Shadows.shadowOf(android.os.Looper.getMainLooper()).idle()
            received.isNotEmpty()
        }
        val (id, file) = received.single()
        assertEquals(0L, id)
        assertEquals(mail.toString(), file.uri)
        assertEquals("Dear Ada", java.io.File(file.path).readText())
    }

    @Test
    fun theAppHearsWhatIsSetUpForAccessibility() {
        val activity = (composeRule as androidx.compose.ui.test.junit4.AndroidComposeTestRule<*, *>).activity
        val manager = activity.getSystemService(android.content.Context.ACCESSIBILITY_SERVICE) as android.view.accessibility.AccessibilityManager
        val told = mutableListOf<Int>()
        val bridge = object : TepEventBridge by RecordingBridge() {
            override fun setAccessibility(settings: Int) { told += settings }
        }
        composeRule.setContent { TepAccessibilitySettings(bridge) }
        composeRule.runOnIdle { org.robolectric.Shadows.shadowOf(manager).setTouchExplorationEnabled(true) }
        composeRule.runOnIdle {
            android.provider.Settings.Global.putFloat(activity.contentResolver, android.provider.Settings.Global.ANIMATOR_DURATION_SCALE, 0f)
        }
        composeRule.runOnIdle {
            android.provider.Settings.Secure.putInt(activity.contentResolver, "high_text_contrast_enabled", 1)
        }
        composeRule.runOnIdle { assertEquals(listOf(0, 1, 3, 7), told) }
        composeRule.runOnIdle { activity.resources.configuration.fontScale = 2f }
        assertEquals("the text size in percent comes with it", 7 + 200 * 256, tepAccessibilitySettings(activity))
        activity.resources.configuration.fontScale = 1f
    }

    @Test
    fun theScreenReadersFocusMovesAndIsReported() {
        val activity = (composeRule as androidx.compose.ui.test.junit4.AndroidComposeTestRule<*, *>).activity
        val manager = activity.getSystemService(android.content.Context.ACCESSIBILITY_SERVICE) as android.view.accessibility.AccessibilityManager
        fun turnOn(isOn: Boolean) = org.robolectric.Shadows.shadowOf(manager).run {
            // Compose wants a service that speaks, too.
            setEnabledAccessibilityServiceList(if (isOn) listOf(android.accessibilityservice.AccessibilityServiceInfo()) else emptyList())
            setTouchExplorationEnabled(isOn)
            setEnabled(isOn)
        }
        fun text(handle: Int, focus: Boolean) =
            """{ "op": "%s", "handle": $handle, "widget": { "kind": "text", "text": "text $handle", "accessibilityActions": ["focus:$focus"] } }"""
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            text(2, false).format("create"), text(3, false).format("create"),
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun update(handle: Int, focus: Boolean) = composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${text(handle, focus).format("update")} ] }""")
        }
        // Nobody has the focus without a screen reader.
        update(2, true)
        composeRule.waitUntil(5000) { composeRule.waitForIdle(); bridge.accessibilityActions.isNotEmpty() }
        assertEquals(listOf(0 to false), bridge.accessibilityActions)
        update(2, false)
        turnOn(true)
        try {
            update(2, true)
            composeRule.waitUntil(5000) { composeRule.waitForIdle(); bridge.accessibilityActions.size == 2 }
            update(3, true)
            composeRule.waitUntil(5000) { composeRule.waitForIdle(); bridge.accessibilityActions.size == 4 }
            // The other lost it.
            assertEquals(0 to true, bridge.accessibilityActions[1])
            assertEquals(setOf(0 to false, 0 to true), bridge.accessibilityActions.drop(2).toSet())
        } finally {
            turnOn(false)
        }
    }

    private fun rows(first: Long, count: Int) = (first until first + count).map {
        """{ "op": "create", "handle": $it, "widget": { "kind": "text", "text": "row $it", "height": 40.0 } }"""
    }

    private fun children(handle: Long, children: Iterable<Long>) =
        """{ "op": "setChildren", "handle": $handle, "children": [${children.joinToString()}] }"""

    @Test
    fun scrollingViewsInsideAScrollViewDoNotCrash() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "scrollView", "scrollAxes": "vertical" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack", "spacing": 0.0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "list" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "scrollView", "scrollAxes": "vertical" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Last" } }""",
            *rows(100, 5).toTypedArray(), *rows(200, 60).toTypedArray(),
            children(3, 100L until 105L), children(4, 200L until 260L),
            children(2, listOf(3L, 4L, 5L)), children(1, listOf(2L)),
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("row 104").assertExists()
        // The inner scroll view is as tall as its content, as in SwiftUI.
        assertEquals(60 * 40f, rowBounds(259).bottom.value - rowBounds(200).top.value, 130f * 8)
        composeRule.runOnIdle {
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ ${rows(300, 900).joinToString()}, ${children(3, 300L until 1200L)} ] }""",
            )
        }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("row 300").assertExists()
        composeRule.onNodeWithText("row 1100").assertDoesNotExist()
    }

    @Test
    fun aHorizontalScrollViewInsideAnotherDoesNotCrash() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "scrollView", "scrollAxes": "horizontal" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "scrollView", "scrollAxes": "horizontal" } }""",
            *rows(100, 1).toTypedArray(), children(2, listOf(100L)), children(1, listOf(2L)),
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("row 100").assertExists()
    }

    @Test
    fun aViewKeepsItsStateWhenAnotherIsPutBeforeIt() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 0.0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "scrollView", "scrollAxes": "vertical", "height": 100.0 } }""",
            *rows(100, 30).toTypedArray(), children(2, 100L until 130L), children(1, listOf(2L)),
            """{ "op": "setRoot", "handle": 1 }""",
        )
        store.scrollTo(120, 0.0)
        val top = rowBounds(120).top.value
        composeRule.runOnIdle {
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ ${rows(50, 1).single()}, ${children(1, listOf(50L, 2L))} ] }""",
            )
        }
        composeRule.waitForIdle()
        assertEquals("still scrolled, 40 lower", 40f, rowBounds(120).top.value - top, 3f)
    }

    @Test
    fun aPageIsStillScrolledWhenComingBackToIt() {
        for (kind in listOf("scrollView", "list")) {
            val store = pages
            fun apply(vararg mutations: String) = composeRule.runOnIdle {
                store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${mutations.joinToString()} ] }""")
            }
            apply(
                """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
                """{ "op": "create", "handle": 2, "widget": { "kind": "$kind", "scrollAxes": "vertical" } }""",
                """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Pushed" } }""",
                *rows(100, 60).toTypedArray(), children(2, 100L until 160L), children(1, listOf(2L)),
                """{ "op": "setRoot", "handle": 1 }""",
            )
            if (kind == "scrollView") composeRule.setContent { MaterialTheme { TepComposeHost(store = store, bridge = RecordingBridge()) } }
            composeRule.waitForIdle()
            store.scrollTo(140, 0.0)
            val top = rowBounds(140).top.value
            apply(children(1, listOf(3L)))
            composeRule.onNodeWithText("Pushed").assertIsDisplayed()
            apply(children(1, listOf(2L)))
            composeRule.waitForIdle()
            assertEquals("$kind keeps its place", top, rowBounds(140).top.value, 1f)
            apply(*(listOf(1L, 2L, 3L) + (100L until 160L)).map { """{ "op": "destroy", "handle": $it }""" }.toTypedArray())
        }
    }

    /** Robolectric has no environment to look at, but the same call makes the folders. */
    @Test
    fun theEnvironmentIsSetBeforeAnActivityStarts() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        org.robolectric.Robolectric.buildContentProvider(TepClipboardProvider::class.java).create(
            android.content.pm.ProviderInfo().apply {
                authority = "${app.packageName}.tepui.clipboard"
                grantUriPermissions = true
            }
        )
        assertTrue(java.io.File(app.filesDir, "data").isDirectory)
    }

    private val pages = TepStore()

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun textsOfCanvasesAreMeasured() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        TepJniBridge.configureEnvironment(app)
        fun measured(text: String) = org.json.JSONObject(String(TepJniBridge.measureText(text.toByteArray())!!))
        val runs = """"runs": [{ "text": "one two ", "size": 20, "weight": 400 }, { "text": "thré 👋", "size": 30, "weight": 700, "isItalic": true }]"""
        val wide = measured("{ $runs }")
        val line = wide.getJSONArray("lines").getJSONObject(0)
        assertEquals(1, wide.getJSONArray("lines").length())
        assertEquals(15, line.getInt("end"))
        val edges = line.getJSONArray("edges")
        assertEquals(16, edges.length())
        assertEquals(wide.getDouble("width"), edges.getDouble(15), 1.0)
        assertTrue(edges.getDouble(3) < edges.getDouble(8))
        assertEquals(wide.getDouble("height"), line.getDouble("ascent") + line.getDouble("descent"), 1.0)
        val narrow = measured("""{ $runs, "width": ${wide.getDouble("width") * 0.6}, "alignment": 2 }""")
        assertTrue(narrow.getJSONArray("lines").length() >= 2)
        assertFalse(narrow.getBoolean("isTruncated"))
        val cut = measured("""{ $runs, "width": ${wide.getDouble("width") * 0.6}, "lineLimit": 1 }""")
        assertEquals(1, cut.getJSONArray("lines").length())
        assertTrue(cut.getBoolean("isTruncated"))
    }

    @Test
    fun textFromOtherAppsCanBeRead() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        TepJniBridge.configureEnvironment(app)
        val clipboard = app.getSystemService(android.content.ClipboardManager::class.java)
        clipboard.setPrimaryClip(android.content.ClipData.newPlainText(null, "héllo 👋"))
        assertEquals("", TepJniBridge.readClipboard(1))
        assertEquals("héllo 👋", TepJniBridge.readClipboard(0))
        clipboard.setPrimaryClip(android.content.ClipData("", arrayOf("image/png"), android.content.ClipData.Item(android.net.Uri.EMPTY)))
        assertNull(TepJniBridge.readClipboard(1))
        clipboard.clearPrimaryClip()
        assertNull(TepJniBridge.readClipboard(0))
    }

    @Test
    fun segmentsShowPicturesCalledByTheirText() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "picker", "pickerStyle": "segmented", "options": ["Table", "Lines", "Both"], "tabIcons": ["home", "settings", ""], "selectedIndex": 0 } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Table").assertDoesNotExist()
        composeRule.onNodeWithText("Both").assertExists()
        composeRule.onNodeWithContentDescription("Lines").performClick()
        assertEquals(listOf(1L to 1), bridge.selectionChanges)
    }

    @Test
    fun aScreenReaderHearsWhatTheAppAnnounces() {
        val activity = org.robolectric.Robolectric.buildActivity(androidx.activity.ComponentActivity::class.java).setup().visible().get()
        val manager = org.robolectric.Shadows.shadowOf(activity.getSystemService(android.view.accessibility.AccessibilityManager::class.java))
        manager.setEnabled(true)
        TepHostCommand.Announce("Saved").run(activity)
        @Suppress("DEPRECATION")
        assertTrue(manager.sentAccessibilityEvents.any { it.eventType == android.view.accessibility.AccessibilityEvent.TYPE_ANNOUNCEMENT && "Saved" in it.text.map { text -> text.toString() } })
    }

    @Test
    fun aSecretIsMarkedAndExpires() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        val clipboard = app.getSystemService(android.content.ClipboardManager::class.java)
        fun later() = org.robolectric.shadows.ShadowLooper.idleMainLooper(2, java.util.concurrent.TimeUnit.SECONDS)
        TepHostCommand.CopyText("pin", isLocal = true).run(app)
        assertTrue(clipboard.primaryClipDescription!!.extras.getBoolean("android.content.extra.IS_SENSITIVE"))
        TepHostCommand.ExpireClipboard(1000).run(app)
        assertTrue(clipboard.hasPrimaryClip())
        later()
        assertFalse(clipboard.hasPrimaryClip())
        TepHostCommand.CopyText("pin", isLocal = true).run(app)
        TepHostCommand.ExpireClipboard(1000).run(app)
        TepHostCommand.CopyText("something else").run(app)
        later()
        assertEquals("something else", clipboard.primaryClip!!.getItemAt(0).text)
        assertNull(clipboard.primaryClipDescription!!.extras)
    }

    @Test
    fun imagesAreSharedThroughTheProvider() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        TepJniBridge.configureEnvironment(app)
        val clipboard = app.getSystemService(android.content.ClipboardManager::class.java)
        val image = java.io.File(app.cacheDir, "tmp/tepui-clipboard/a.png").apply { parentFile!!.mkdirs(); writeBytes(byteArrayOf(1, 2, 3)) }
        for (text in listOf("words", "")) {
            TepHostCommand.CopyText(text, image.path).run(app)
            val description = clipboard.primaryClipDescription!!
            assertTrue(description.hasMimeType("image/png"))
            assertEquals(text.isNotEmpty(), description.hasMimeType("text/plain"))
            assertEquals(if (text.isEmpty()) null else text, TepJniBridge.readClipboard(0))
            assertEquals("", TepJniBridge.readClipboard(3))
            val copy = java.io.File(TepJniBridge.readClipboard(2)!!)
            assertFalse(copy.path == image.path)
            assertTrue(copy.readBytes().contentEquals(image.readBytes()))
        }
        // Other files of the app are not for the clipboard.
        val secret = java.io.File(app.filesDir, "secret.png").apply { writeBytes(byteArrayOf(4)) }
        assertNull(TepClipboardProvider.clip(app, secret.path, ""))
        fun offered(uri: String) = clipboard.setPrimaryClip(
            android.content.ClipData("", arrayOf("image/png"), android.content.ClipData.Item(android.net.Uri.parse(uri))),
        )
        offered("file://${secret.path}")
        assertNull(TepJniBridge.readClipboard(2))
        offered("content://nobody/1")
        assertNull(TepJniBridge.readClipboard(2))
        clipboard.clearPrimaryClip()
        assertNull(TepJniBridge.readClipboard(3))
    }

    @Test
    fun filesAreOpenedSavedAndWrittenBack() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Files" } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val activity = (composeRule as androidx.compose.ui.test.junit4.AndroidComposeTestRule<*, *>).activity
        val shadow = org.robolectric.Shadows.shadowOf(activity)
        val folder = java.io.File(activity.cacheDir, "theirs").apply { mkdirs() }
        fun ask(request: String) = composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "requestFiles", "files": $request } ] }""")
        }
        fun answer(asked: android.content.Intent, result: Int, data: android.content.Intent?) {
            composeRule.runOnIdle { shadow.receiveResult(asked, result, data) }
        }
        fun chosen(count: Int): Triple<Long, List<TepChosenFile>, String?> {
            composeRule.waitUntil(5000) { composeRule.waitForIdle(); bridge.chosenFiles.size == count }
            return bridge.chosenFiles.last()
        }

        // Two files, of which the app gets copies.
        val theirs = listOf("a.txt", "b.txt").map { name -> java.io.File(folder, name).apply { writeText("in $name") } }
        ask("""{ "id": 1, "kind": "open", "mimeTypes": ["text/plain"], "suffixes": [], "allowsMultiple": true }""")
        val open = shadow.nextStartedActivityForResult.intent
        assertEquals(android.content.Intent.ACTION_OPEN_DOCUMENT, open.action)
        assertEquals(listOf("text/plain"), open.getStringArrayExtra(android.content.Intent.EXTRA_MIME_TYPES)!!.toList())
        assertTrue(open.getBooleanExtra(android.content.Intent.EXTRA_ALLOW_MULTIPLE, false))
        // One dialog at a time.
        ask("""{ "id": 2, "kind": "open", "mimeTypes": [], "suffixes": [], "allowsMultiple": false }""")
        assertEquals(2L, chosen(1).first)
        assertNotNull(bridge.chosenFiles.last().third)
        val clip = android.content.ClipData.newRawUri(null, android.net.Uri.fromFile(theirs[0]))
        clip.addItem(android.content.ClipData.Item(android.net.Uri.fromFile(theirs[1])))
        answer(open, android.app.Activity.RESULT_OK, android.content.Intent().apply { clipData = clip })
        val opened = chosen(2)
        assertEquals(1L to null, opened.first to opened.third)
        assertEquals(listOf("in a.txt", "in b.txt"), opened.second.map { java.io.File(it.path).readText() })
        assertFalse(opened.second.any { java.io.File(it.path) in theirs })

        // A shorter text leaves nothing of the longer one.
        java.io.File(opened.second[0].path).writeText("new")
        ask("""{ "id": 3, "kind": "write", "mimeTypes": [], "suffixes": [], "allowsMultiple": false,
            "path": "${opened.second[0].path}", "uri": "${opened.second[0].uri}" }""")
        assertEquals(3L to null, chosen(3).let { it.first to it.third })
        assertEquals("new", theirs[0].readText())

        // Cancelled, with a type that Android doesn't know: all files show.
        ask("""{ "id": 4, "kind": "open", "mimeTypes": ["text/plain"], "suffixes": ["tepuitest"], "allowsMultiple": false }""")
        val any = shadow.nextStartedActivityForResult.intent
        assertNull(any.getStringArrayExtra(android.content.Intent.EXTRA_MIME_TYPES))
        answer(any, android.app.Activity.RESULT_CANCELED, null)
        assertEquals(Triple(4L, emptyList<TepChosenFile>(), null), chosen(4))

        val ours = java.io.File(activity.cacheDir, "ours/file").apply { parentFile!!.mkdirs(); writeText("saved") }
        ask("""{ "id": 5, "kind": "save", "mimeTypes": ["text/plain"], "suffixes": ["txt"], "allowsMultiple": false,
            "name": "Notes.txt", "path": "${ours.path}", "uri": "content://a/tree/primary%3ANotes" }""")
        val save = shadow.nextStartedActivityForResult.intent
        assertEquals("the folder of `.fileDialogDefaultDirectory`", "content://a/tree/primary%3ANotes/document/primary%3ANotes",
            save.getParcelableExtra(android.provider.DocumentsContract.EXTRA_INITIAL_URI, android.net.Uri::class.java).toString())
        assertEquals(android.content.Intent.ACTION_CREATE_DOCUMENT, save.action)
        assertEquals("text/plain" to "Notes.txt", save.type to save.getStringExtra(android.content.Intent.EXTRA_TITLE))
        val place = java.io.File(folder, "place.txt").apply { writeText("") }
        answer(save, android.app.Activity.RESULT_OK, android.content.Intent().setData(android.net.Uri.fromFile(place)))
        val saved = chosen(5)
        assertEquals(5L to null, saved.first to saved.third)
        assertEquals("saved", place.readText())
        assertEquals("Notes.txt", java.io.File(saved.second.single().path).name)

        // The kinds with dialogs of their own.
        for ((request, action) in listOf(
            """"folder", "mimeTypes": []""" to android.content.Intent.ACTION_OPEN_DOCUMENT_TREE,
            """"photos", "mimeTypes": ["image/*"]""" to null,
        )) {
            val before = bridge.chosenFiles.size
            ask("""{ "id": 9, "kind": $request, "suffixes": [], "allowsMultiple": true }""")
            val asked = shadow.nextStartedActivityForResult.intent
            if (action != null) assertEquals(action, asked.action) else assertEquals("image/*", asked.type)
            answer(asked, android.app.Activity.RESULT_CANCELED, null)
            chosen(before + 1)
            composeRule.runOnIdle { bridge.chosenFiles.removeAt(before) }
        }

        ask("""{ "id": 6, "kind": "write", "mimeTypes": [], "suffixes": [], "allowsMultiple": false,
            "path": "${ours.path}", "uri": "content://nobody/1" }""")
        assertNotNull("a failure is told", chosen(6).third)
    }

    @Test
    fun linksAndCopiesReachTheSystem() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        val (store, bridge) = show(
            """{ "op": "copyText", "text": "before anything is shown" }""",
            """{ "op": "create", "handle": 1, "widget": { "kind": "link", "title": "Site", "urlString": "https://example.com/a" } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val clipboard = app.getSystemService(android.content.ClipboardManager::class.java)
        assertEquals("before anything is shown", clipboard.primaryClip!!.getItemAt(0).text)
        composeRule.onNodeWithText("Site").performClick()
        assertEquals(listOf(1L), bridge.clicks)
        composeRule.runOnIdle {
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ { "op": "openURL", "text": "https://example.com/a" }, { "op": "copyText", "text": "x" } ] }""",
            )
        }
        val started = org.robolectric.Shadows.shadowOf(app).nextStartedActivity
        assertEquals(android.content.Intent.ACTION_VIEW, started.action)
        assertEquals("https://example.com/a", started.dataString)
        assertEquals("x", clipboard.primaryClip!!.getItemAt(0).text)
        composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "openURL", "text": "app-settings:" } ] }""")
        }
        val appSettings = org.robolectric.Shadows.shadowOf(app).nextStartedActivity
        assertEquals(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, appSettings.action)
        assertEquals("package:${app.packageName}", appSettings.dataString)
        composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "openURL", "text": "app-settings:notifications" } ] }""")
        }
        val notificationSettings = org.robolectric.Shadows.shadowOf(app).nextStartedActivity
        assertEquals(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS, notificationSettings.action)
        assertEquals(app.packageName, notificationSettings.getStringExtra(android.provider.Settings.EXTRA_APP_PACKAGE))
        composeRule.runOnIdle {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "share", "text": "words" } ] }""")
        }
        val chooser = org.robolectric.Shadows.shadowOf(app).nextStartedActivity
        assertEquals(android.content.Intent.ACTION_CHOOSER, chooser.action)
        @Suppress("DEPRECATION")
        val sent = chooser.getParcelableExtra<android.content.Intent>(android.content.Intent.EXTRA_INTENT)!!
        assertEquals("words", sent.getStringExtra(android.content.Intent.EXTRA_TEXT))
    }

    @Test
    fun filesAreSharedAsAddressesThatAnotherAppMayRead() {
        val app = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.app.Application>()
        val made = java.io.File(app.cacheDir, "tmp/tepui-share/1/A report.csv").apply { parentFile!!.mkdirs(); writeText("a,b") }
        val own = java.io.File(app.filesDir, "notes.txt").apply { writeText("notes") }
        val (store, _) = show("""{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Page" } }""", """{ "op": "setRoot", "handle": 1 }""")
        @Suppress("DEPRECATION")
        fun send(text: String, vararg files: java.io.File): android.content.Intent? {
            composeRule.runOnIdle {
                store.applyMutationBatchJson(
                    """{ "abiVersion": 1, "mutations": [ { "op": "share", "text": "$text", "shared": [${files.joinToString { "\"$it\"" }}] } ] }""",
                )
            }
            return org.robolectric.Shadows.shadowOf(app).nextStartedActivity?.getParcelableExtra(android.content.Intent.EXTRA_INTENT)
        }
        fun read(uri: android.net.Uri) = app.contentResolver.openInputStream(uri)!!.use { String(it.readBytes()) }

        val one = send("", made)!!
        @Suppress("DEPRECATION")
        val uri = one.getParcelableExtra<android.net.Uri>(android.content.Intent.EXTRA_STREAM)!!
        assertEquals(android.content.Intent.ACTION_SEND, one.action)
        assertEquals("content", uri.scheme)
        assertEquals("A report.csv", uri.lastPathSegment)
        assertEquals("a,b", read(uri))
        assertFalse(one.hasExtra(android.content.Intent.EXTRA_TEXT))
        assertTrue(one.flags and android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION != 0)

        val both = send("Look", made, own)!!
        assertEquals(android.content.Intent.ACTION_SEND_MULTIPLE, both.action)
        assertEquals("Look", both.getStringExtra(android.content.Intent.EXTRA_TEXT))
        assertEquals(listOf("a,b", "notes"), (0 until both.clipData!!.itemCount).map { read(both.clipData!!.getItemAt(it).uri) })
        assertEquals("a file that isn't there", null, send("", java.io.File(app.filesDir, "gone.txt")))
    }

    @Test
    fun partsOfATextHaveTheirOwnStyleAndLinksInItOpen() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "text", "text": "a bold link", "textRuns": [
                { "text": "a " }, { "text": "bold ", "fontWeight": "bold", "foreground": { "r": 1, "g": 0, "b": 0, "a": 1 } },
                { "text": "link", "link": "https://example.com" } ] } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val node = composeRule.onNodeWithText("a bold link").fetchSemanticsNode()
        val shown = node.config[androidx.compose.ui.semantics.SemanticsProperties.Text].single()
        val bold = shown.spanStyles.single { it.item.fontWeight == androidx.compose.ui.text.font.FontWeight.Bold }
        assertEquals("bold ", shown.text.substring(bold.start, bold.end))
        assertEquals(androidx.compose.ui.graphics.Color.Red, bold.item.color)
        val link = shown.getLinkAnnotations(0, shown.length).single()
        assertEquals("link", shown.text.substring(link.start, link.end))
        composeRule.runOnIdle { link.item.linkInteractionListener!!.onClick(link.item) }
        assertEquals(listOf(1L to "https://example.com"), bridge.textChanges)
    }

    @Test
    fun aBarShowsTheSubtitleOfItsPage() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "page", "navigationTitle": "Title", "navigationSubtitle": "Below" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val title = composeRule.onNodeWithText("Title").getUnclippedBoundsInRoot()
        val subtitle = composeRule.onNodeWithText("Below").getUnclippedBoundsInRoot()
        assertTrue("$title $subtitle", subtitle.top >= title.bottom - 1.dp && abs((subtitle.left - title.left).value) < 1f)
        assertTrue(composeRule.onNodeWithText("page").getUnclippedBoundsInRoot().top >= subtitle.bottom)
    }

    @Test
    fun aFlingGoesOnePageOn() {
        assertEquals(0f, tepSnapPage(40f, 0f, 100, false))
        assertEquals(100f, tepSnapPage(60f, 0f, 100, false))
        assertEquals(100f, tepSnapPage(10f, 900f, 100, true))
        assertEquals(100f, tepSnapPage(190f, -900f, 100, true))
        assertEquals(7f, tepSnapPage(7f, 900f, 0, true))
    }

    @Test
    fun columnsShareTheRoomThatNarrowOnesLeave() {
        assertEquals(listOf(50, 100), tepShareWidth(listOf(50, 100), 300))
        assertEquals(listOf(50, 125, 125), tepShareWidth(listOf(50, null, null), 300))
        assertEquals(listOf(50, 150), tepShareWidth(listOf(50, 400), 200))
        assertEquals(listOf(0, 0), tepShareWidth(listOf(50, null), -10))
    }

    @Test
    fun aGridHasColumnsAsWideAsTheirWidestCell() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "grid", "spacing": 0, "gridHorizontalSpacing": 10, "alignment": "center_leading" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "gridRow" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "accessibilityIdentifier": "a", "width": 100, "height": 20 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "accessibilityIdentifier": "b", "width": 40, "height": 20 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "gridRow" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "color", "accessibilityIdentifier": "c", "width": 20, "height": 20 } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "color", "accessibilityIdentifier": "d", "width": 20, "height": 20, "gridColumnAlignment": "trailing" } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "gridRow" } }""",
            """{ "op": "create", "handle": 9, "widget": { "kind": "color", "accessibilityIdentifier": "wide", "width": 30, "height": 20, "gridCellColumns": 2,
                "gridCellAnchorX": 1, "gridCellAnchorY": 0 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 5, "children": [6, 7] }""",
            """{ "op": "setChildren", "handle": 8, "children": [9] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 5, 8] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun left(text: String) = composeRule.onNodeWithTag(text).getUnclippedBoundsInRoot().left.value
        val start = left("a")
        assertEquals(110f, left("b") - start, 1f)
        assertEquals(0f, left("c") - start, 1f)
        assertEquals("the end of the column", 130f, left("d") - start, 1f)
        assertEquals("the end of the grid", 120f, left("wide") - start, 1f)
    }

    @Test
    fun aLeavingViewTakesNoRoomInItsStack() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "leaving" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "stays" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun top(text: String) = composeRule.onNodeWithText(text).fetchSemanticsNode().positionInRoot.y
        val before = top("leaving")
        assertTrue(top("stays") > before)
        composeRule.runOnIdle {
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 2,
                    "widget": { "kind": "text", "text": "leaving", "collapses": "vertical" } } ] }""",
            )
        }
        composeRule.waitForIdle()
        assertEquals(before, top("stays"), 0.5f)
        composeRule.onNodeWithText("leaving").assertExists()
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aLargeImageIsDecodedOffTheMainThreadAndKeepsItsPlace() {
        val noise = java.util.Random(1)
        val pixels = IntArray(300 * 300) { noise.nextInt() or (0xFF shl 24) }
        val bytes = java.io.ByteArrayOutputStream()
        android.graphics.Bitmap.createBitmap(pixels, 300, 300, android.graphics.Bitmap.Config.ARGB_8888)
            .compress(android.graphics.Bitmap.CompressFormat.PNG, 100, bytes)
        val data = android.util.Base64.encodeToString(bytes.toByteArray(), android.util.Base64.NO_WRAP)
        assertTrue(data.length > 100_000)
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 0.0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "image", "imageDataBase64": "$data",
                 "imagePointWidth": 150.0, "imagePointHeight": 150.0, "accessibilityLabel": "Noise" } }""",
            *rows(100, 1).toTypedArray(), children(1, listOf(2L, 100L)),
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val top = rowBounds(100).top.value
        composeRule.waitUntil(5000) { composeRule.onAllNodesWithContentDescription("Noise").fetchSemanticsNodes().isNotEmpty() }
        assertEquals("nothing moves when it arrives", top, rowBounds(100).top.value, 0.5f)
        assertTrue(top >= 150f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aViewOfHigherPriorityLeavesTheOthersOfItsRowTheirLeastWidth() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 12, "fillMaxWidth": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "image", "materialIcon": "star", "width": 28.0, "accessibilityLabel": "Icon" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "vStack", "horizontalAlignment": "leading", "layoutPriority": 1.0 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Title" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "${"A second line that is long. ".repeat(6)}" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "spacer", "minLength": 8.0 } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "image", "materialIcon": "chevron_right", "accessibilityLabel": "Arrow" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 6, 7] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val icon = composeRule.onAllNodesWithContentDescription("Icon")[0].getUnclippedBoundsInRoot()
        val arrow = composeRule.onAllNodesWithContentDescription("Arrow")[0].getUnclippedBoundsInRoot()
        assertEquals(28f, (icon.right - icon.left).value, 0.5f)
        assertTrue("$arrow", (arrow.right - arrow.left).value >= 16f && arrow.right.value <= 360.5f)
        assertEquals(40f, composeRule.onNodeWithText("Title").getUnclippedBoundsInRoot().left.value, 0.5f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h891dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun labelsOfATabBarStopGrowingWhereTheLongestFits() {
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["Home", "Repertoire", "Games", "Train", "More"], "selectedIndex": 0 } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Page" } },
                { "op": "setChildren", "handle": 1, "children": [2] },
                { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent {
            androidx.compose.runtime.CompositionLocalProvider(
                androidx.compose.ui.platform.LocalDensity provides androidx.compose.ui.unit.Density(1f, fontScale = 2f),
            ) { TepComposeHost(store = store, bridge = RecordingBridge()) }
        }
        fun layoutOf(text: String): androidx.compose.ui.text.TextLayoutResult {
            val results = mutableListOf<androidx.compose.ui.text.TextLayoutResult>()
            composeRule.onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().config[androidx.compose.ui.semantics.SemanticsActions.GetTextLayoutResult].action!!(results)
            return results.first()
        }
        layoutOf("Repertoire").let { assertFalse("${it.size} ${it.layoutInput.style.fontSize} ${it.layoutInput.constraints}", it.isLineEllipsized(0)) }
        val size = layoutOf("Repertoire").layoutInput.style.fontSize
        assertEquals("all have one size", size, layoutOf("More").layoutInput.style.fontSize)
        assertTrue("$size", size.value in 6f..12f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w700dp-h900dp-mdpi")
    fun threeColumnsWithoutRoomTakeTurnsBesideTheDetail() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationSplitView" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Folders pane", "navigationTitle": "Folders" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Messages pane", "navigationTitle": "Messages" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Detail pane" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Folders pane").assertIsDisplayed()
        composeRule.onNodeWithText("Messages pane").assertDoesNotExist()
        composeRule.onNodeWithText("Detail pane").assertIsDisplayed()
        composeRule.onNodeWithContentDescription("Back").assertDoesNotExist()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 1, "widget": { "kind": "navigationSplitView", "compactColumn": 2 } } ] }""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Folders pane").assertDoesNotExist()
        composeRule.onNodeWithText("Messages pane").assertIsDisplayed()
        composeRule.onNodeWithText("Detail pane").assertIsDisplayed()
        composeRule.onNodeWithContentDescription("Back").performClick()
        assertEquals("from the detail to the content, and from there to the sidebar", listOf(1L, 1L), bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun theDetailOfAWideSplitViewHasItsTitleAndToolbarInABar() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationSplitView" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Sidebar" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "toolbar" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "scrollView", "scrollAxes": "vertical", "navigationTitle": "Page" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Content" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Add", "toolbarPlacement": "primaryAction" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 6] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun bounds(text: String) = composeRule.onNodeWithText(text).getUnclippedBoundsInRoot()
        assertTrue(bounds("Page").left.value > 200f && bounds("Page").bottom <= bounds("Content").top && bounds("Add").bottom <= bounds("Content").top)
        assertTrue("one bar for both", bounds("Add").top < bounds("Page").bottom && bounds("Page").top < bounds("Add").bottom)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun backInASheetLeavesAPageInItFirst() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "navigationStack", "canGoBack": true } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Second page" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun back() {
            composeRule.runOnUiThread { (org.robolectric.shadows.ShadowDialog.getLatestDialog() as androidx.activity.ComponentDialog).onBackPressedDispatcher.onBackPressed() }
            composeRule.waitForIdle()
        }
        back()
        assertEquals(listOf(3L), bridge.clicks)
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 3, "widget": { "kind": "navigationStack" } } ] }""")
        composeRule.waitForIdle()
        back()
        assertEquals(listOf(3L, 1L), bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSheetWithAPageFillsAPhoneAndItsBarClosesIt() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "toolbar" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Page", "navigationTitle": "Title" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Cancel", "toolbarPlacement": "cancellationAction" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertEquals(800f, composeRule.onNodeWithTag("tepui.sheet").getUnclippedBoundsInRoot().bottom.value, 1f)
        composeRule.onNodeWithContentDescription("Close").performClick()
        assertEquals(listOf(1L), bridge.clicks)
        // The app's own way out takes its place.
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "setChildren", "handle": 4, "children": [5, 6] } ] }""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Cancel").assertIsDisplayed()
        composeRule.onNodeWithContentDescription("Close").assertDoesNotExist()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aShortPageThatScrollsStartsUnderItsBarWithTheToolbarFromInsideIt() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationSplitView", "compactColumn": 1 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Sidebar" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "scrollView", "scrollAxes": "vertical" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "toolbar" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Content", "navigationTitle": "Page" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Add", "toolbarPlacement": "primaryAction" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5, 6] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertTrue("the title and the button are in the bar", composeRule.onNodeWithText("Page").getUnclippedBoundsInRoot().bottom.value <= 64f &&
            composeRule.onNodeWithText("Add").getUnclippedBoundsInRoot().bottom.value <= 64f)
        assertEquals(64f, composeRule.onNodeWithText("Content").getUnclippedBoundsInRoot().top.value, 1f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aPhoneShowsOneColumnOfASplitViewAtATime() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationSplitView" } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Sidebar", "navigationTitle": "Folders" } },
                { "op": "create", "handle": 3, "widget": { "kind": "navigationStack", "canGoBack": true } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Content" } },
                { "op": "setChildren", "handle": 3, "children": [4] },
                { "op": "setChildren", "handle": 1, "children": [2, 3] },
                { "op": "setRoot", "handle": 1 } ] }""",
        )
        var dispatcher: androidx.activity.OnBackPressedDispatcher? = null
        composeRule.setContent {
            dispatcher = androidx.activity.compose.LocalOnBackPressedDispatcherOwner.current?.onBackPressedDispatcher
            MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) }
        }
        fun back() {
            composeRule.runOnUiThread { dispatcher!!.onBackPressed() }
            composeRule.waitForIdle()
        }
        fun update(vararg mutations: String) {
            composeRule.runOnUiThread {
                store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${mutations.joinToString()} ] }""")
            }
            composeRule.waitForIdle()
        }
        composeRule.onNodeWithText("Folders").assertIsDisplayed()
        composeRule.onNodeWithText("Sidebar").assertIsDisplayed()
        composeRule.onNodeWithText("Content").assertDoesNotExist()
        composeRule.onNodeWithContentDescription("Back").assertDoesNotExist()

        update("""{ "op": "update", "handle": 1, "widget": { "kind": "navigationSplitView", "compactColumn": 1 } }""")
        composeRule.onNodeWithText("Content").assertIsDisplayed()
        composeRule.onNodeWithText("Sidebar").assertDoesNotExist()
        back()
        assertEquals("a page goes back first", listOf(3L), bridge.clicks)
        update("""{ "op": "update", "handle": 3, "widget": { "kind": "navigationStack" } }""")
        composeRule.onNodeWithContentDescription("Back").performClick()
        assertEquals("then the column, from the bar of its stack", listOf(3L, 1L), bridge.clicks)
        back()
        assertEquals(listOf(3L, 1L, 1L), bridge.clicks)
    }

    @Test
    fun aTapSelectsARowOfAList() {
        val store = TepStore()
        val bridge = RecordingBridge()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "list" } },
                { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Rose", "listRowIndex": 0 } },
                { "op": "create", "handle": 3, "widget": { "kind": "hStack", "listRowIndex": 1, "listRowIsSelected": true } },
                { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Fern" } },
                { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Fixed" } },
                { "op": "setChildren", "handle": 3, "children": [4] },
                { "op": "setChildren", "handle": 1, "children": [2, 3, 5] },
                { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) }
        }
        composeRule.onNodeWithText("Rose").performClick()
        composeRule.onNodeWithText("Fern").performClick()
        composeRule.onNodeWithText("Fixed").performClick()
        assertEquals(listOf(1L to 0, 1L to 1), bridge.selectionChanges)
        composeRule.onNodeWithText("Fern").assertIsSelected()
        composeRule.onNodeWithText("Rose").assertIsNotSelected()
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun theTitleOfAControlHasItsFont() {
        val large = "\"fontTextStyle\": \"title\", \"fontWeight\": \"regular\""
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Large", $large } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Largf", $large } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "toggle", "title": "Largg", $large } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Usual" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Sized", "fontSize": 40 } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun height(text: String) = composeRule.onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode().size.height
        assertEquals(height("Large"), height("Largf"))
        assertEquals(height("Large"), height("Largg"))
        assertTrue(height("Usual") < height("Large"))
        assertTrue(height("Sized") > height("Large"))
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun whatIsInAFieldIsInItsFont() {
        val font = "\"fontSize\": 40, \"fontWeight\": \"bold\", \"isMonospaced\": true"
        fun field(handle: Int, kind: String, text: String, more: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "$kind", "text": "$text", $more } }"""
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            field(2, "textField", "usual", "\"placeholder\": \"\""),
            field(3, "textField", "bordered", font),
            field(4, "textField", "plain", "\"textFieldStyle\": \"plain\", $font"),
            field(5, "textField", "", "\"placeholder\": \"prompt\", $font"),
            field(6, "textField", "", "\"placeholder\": \"plain prompt\", \"textFieldStyle\": \"plain\", $font"),
            field(7, "secureField", "", "\"placeholder\": \"secret prompt\", $font"),
            field(8, "textEditor", "editor", font),
            field(9, "textEditor", "plain editor", "\"textFieldStyle\": \"plain\", $font"),
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7, 8, 9] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun style(text: String): androidx.compose.ui.text.TextStyle {
            val found = mutableListOf<androidx.compose.ui.text.TextLayoutResult>()
            val node = composeRule.onNodeWithText(text, useUnmergedTree = true).fetchSemanticsNode()
            node.config[androidx.compose.ui.semantics.SemanticsActions.GetTextLayoutResult].action!!(found)
            return found[0].layoutInput.style
        }
        assertEquals(16f, style("usual").fontSize.value)
        for (text in listOf("bordered", "plain", "prompt", "plain prompt", "secret prompt", "editor", "plain editor")) {
            val its = style(text)
            assertEquals(text, 40f, its.fontSize.value)
            assertEquals(text, androidx.compose.ui.text.font.FontWeight.Bold, its.fontWeight)
            assertEquals(text, androidx.compose.ui.text.font.FontFamily.Monospace, its.fontFamily)
        }
    }

    @Test
    fun aMouseSelectsOnlyItsRowAndWithShiftARange() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Rose", "listRowIndex": 0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Fern", "listRowIndex": 1 } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun click(text: String, key: androidx.compose.ui.input.key.Key? = null) = composeRule.onNodeWithText(text).performMultiModalInput {
            key { if (key != null) keyDown(key) }
            mouse { click() }
            key { if (key != null) keyUp(key) }
        }
        click("Rose")
        click("Fern", androidx.compose.ui.input.key.Key.CtrlLeft)
        click("Fern", androidx.compose.ui.input.key.Key.ShiftLeft)
        composeRule.onNodeWithText("Rose").performClick()
        assertEquals(listOf(-1, 0, 1, -4, 0), bridge.selectionChanges.map { it.second })
    }

    @Test
    fun picturesWantedTooEarlyAreDrawnOnceThereIsAWindow() {
        var asked = 0
        val bridge = object : TepEventBridge by RecordingBridge() {
            override fun onPicturesPossible() { asked += 1 }
        }
        val before = TepPictures.activity
        TepPictures.activity = null
        assertNull(TepJniBridge.drawPicture(1, -1.0, -1.0, 1.0))
        composeRule.setContent { TepComposeHost(store = TepStore(), bridge = bridge) }
        composeRule.waitForIdle()
        assertEquals(1, asked)
        assertFalse(TepPictures.isMissed)
        if (TepPictures.activity == null) TepPictures.activity = before
    }

    @Test
    fun theScenePhaseFollowsTheActivity() {
        val phases = mutableListOf<TepScenePhase>()
        val bridge = object : TepEventBridge by RecordingBridge() {
            override fun setScenePhase(phase: TepScenePhase) { phases += phase }
        }
        val owner = object : androidx.lifecycle.LifecycleOwner {
            override val lifecycle = androidx.lifecycle.LifecycleRegistry(this)
        }
        fun move(state: androidx.lifecycle.Lifecycle.State) = composeRule.runOnUiThread { owner.lifecycle.currentState = state }
        move(androidx.lifecycle.Lifecycle.State.RESUMED)
        composeRule.setContent {
            androidx.compose.runtime.CompositionLocalProvider(
                androidx.lifecycle.compose.LocalLifecycleOwner provides owner,
            ) { TepComposeHost(store = TepStore(), bridge = bridge) }
        }
        composeRule.waitForIdle()
        assertEquals(TepScenePhase.ACTIVE, phases.last())
        phases.clear()
        move(androidx.lifecycle.Lifecycle.State.CREATED)
        move(androidx.lifecycle.Lifecycle.State.RESUMED)
        assertEquals(
            listOf(TepScenePhase.INACTIVE, TepScenePhase.BACKGROUND, TepScenePhase.INACTIVE, TepScenePhase.ACTIVE), phases,
        )
    }

    @Test
    fun sceneStateIsKeptForTheActivity() {
        val store = TepStore()
        fun apply(text: String) = store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "sceneState", "text": "$text" } ] }""",
        )
        apply("kept")
        assertEquals("kept", store.sceneState)
        apply("")
        assertEquals(null, store.sceneState)
    }

    /** Lays out `widgets` in 300 x 200 dp and gives the size of a tagged one. */
    private fun sizeIn(widgets: String): (String) -> Pair<Float, Float> {
        val store = TepStore()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ $widgets, { "op": "setRoot", "handle": 1 } ] }""")
        composeRule.setContent {
            MaterialTheme(colorScheme = lightColorScheme()) {
                Box(Modifier.size(300.dp, 200.dp)) { TepComposeHost(store = store, bridge = RecordingBridge()) }
            }
        }
        composeRule.waitForIdle()
        return { tag ->
            val bounds = composeRule.onNodeWithTag(tag).getUnclippedBoundsInRoot()
            (bounds.right - bounds.left).value to (bounds.bottom - bounds.top).value
        }
    }

    private fun widget(handle: Int, kind: String, children: List<Int> = emptyList(), more: String = ""): String =
        """{ "op": "create", "handle": $handle, "widget": { "kind": "$kind", "spacing": 0.0, "accessibilityIdentifier": "w$handle"$more } }""" +
            if (children.isEmpty()) "" else """, { "op": "setChildren", "handle": $handle, "children": $children }"""

    @Test
    fun colorsShareTheRoomOfTheirRowOrColumn() {
        val size = sizeIn(
            listOf(
                widget(3, "color"), widget(4, "color"), widget(2, "hStack", listOf(3, 4)),
                widget(5, "color", more = """, "height": 40.0"""), widget(1, "vStack", listOf(2, 5)),
            ).joinToString(),
        )
        for ((tag, width, height) in listOf(Triple("w3", 150f, 160f), Triple("w4", 150f, 160f), Triple("w5", 300f, 40f))) {
            val (w, h) = size(tag)
            assertTrue("$tag is $w x $h", abs(w - width) <= 1f && abs(h - height) <= 1f)
        }
    }

    @Test
    fun aRowOfColorsBehindAViewDoesNotSizeIt() {
        val size = sizeIn(
            listOf(
                widget(5, "color"), widget(6, "color"), widget(4, "hStack", listOf(5, 6)),
                widget(7, "text", more = """, "text": "front", "width": 100.0, "height": 50.0"""),
                widget(3, "zStack", listOf(4, 7), """, "stackSizedBy": "last""""), widget(1, "vStack", listOf(3)),
            ).joinToString(),
        )
        for ((tag, width) in listOf("w3" to 100f, "w5" to 50f, "w6" to 50f)) {
            val (w, h) = size(tag)
            assertTrue("$tag is $w x $h", abs(w - width) <= 1f && abs(h - 50f) <= 1f)
        }
    }

    @Test
    fun colorsInAScrollViewKeepASize() {
        val size = sizeIn(
            listOf(
                widget(4, "color"), widget(3, "color"), widget(2, "hStack", listOf(3, 4)),
                widget(1, "scrollView", listOf(2), """, "scrollAxes": "both""""),
            ).joinToString(),
        )
        val (w, h) = size("w3")
        assertTrue("$w x $h", w >= 10f && h >= 10f && w < 100f)
    }

    @Test
    fun theAppIsAroundTheControlsItAskedFor() {
        TepNativeControls.register("green") { control -> androidx.compose.runtime.CompositionLocalProvider(androidx.compose.material3.LocalContentColor provides androidx.compose.ui.graphics.Color.Green) { control() } }
        val seen = mutableMapOf<String, androidx.compose.ui.graphics.Color>()
        TepNativeViewRegistry.register("Probe") { node, _, _ -> seen[node.nativeViewData["name"]!!] = androidx.compose.material3.LocalContentColor.current }
        val store = TepStore()
        fun probe(handle: Int, name: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "nativeHost", "nativeViewType": "Probe", "nativeViewData": { "name": "$name" } } }"""
        fun row(op: String, more: String) = """{ "op": "$op", "handle": 1, "widget": { "kind": "hStack" $more } }"""
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ ${row("create", """, "nativeControl": "green" """)}, ${probe(2, "inside")}, ${probe(3, "outside")},
                { "op": "create", "handle": 4, "widget": { "kind": "vStack", "nativeControl": "unknown" } },
                { "op": "setChildren", "handle": 1, "children": [2] }, { "op": "setChildren", "handle": 4, "children": [1, 3] },
                { "op": "setRoot", "handle": 4 } ] }""",
        )
        composeRule.setContent { MaterialTheme { TepComposeHost(store = store, bridge = RecordingBridge()) } }
        composeRule.runOnIdle {
            assertEquals(androidx.compose.ui.graphics.Color.Green, seen["inside"])
            assertTrue(seen["outside"] != null && seen["outside"] != androidx.compose.ui.graphics.Color.Green)
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ ${row("update", "")} ] }""")
        }
        composeRule.runOnIdle { assertTrue(seen["inside"] != androidx.compose.ui.graphics.Color.Green) }
    }

    @Test
    fun aNativeViewGetsItsDataAndAnswers() {
        TepNativeViewRegistry.register("Place") { node, _, bridge ->
            Text("at ${node.nativeViewData["name"]}", Modifier.clickable { bridge.sendToSwift(node.handle, "tapped") })
        }
        val store = TepStore()
        val bridge = RecordingBridge()
        fun send(op: String, name: String, more: String = "") = store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "$op", "handle": 1, "widget":
                { "kind": "nativeHost", "nativeViewType": "Place", "nativeViewData": { "name": "$name" } } } $more ] }""",
        )
        send("create", "Oslo", """, { "op": "setRoot", "handle": 1 }""")
        composeRule.setContent { MaterialTheme { TepComposeHost(store = store, bridge = bridge) } }
        composeRule.onNodeWithText("at Oslo").performClick()
        assertEquals(listOf(1L to "tapped"), bridge.textChanges.toList())
        composeRule.runOnIdle { send("update", "Lima") }
        composeRule.onNodeWithText("at Lima").assertIsDisplayed()
    }

    @Test
    fun cachedNamedBitmapUsesPluggableDecoderForFilePaths() {
        val context = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.content.Context>()
        val tempFile = java.io.File.createTempFile("tepui-custom-vector", ".svg", context.cacheDir)
        tempFile.writeText("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 8 8\"/>")
        TepImageDecoderRegistry.clear()
        try {
            var decodedBytesCount = 0
            TepImageDecoderRegistry.registerByteDecoder { bytes ->
                decodedBytesCount = bytes.size
                android.graphics.Bitmap.createBitmap(12, 12, android.graphics.Bitmap.Config.ARGB_8888)
            }
            val bitmap = cachedNamedBitmap(context, tempFile.absolutePath)
            assertNotNull("Expected cachedNamedBitmap to invoke pluggable decoder for non-raster file path", bitmap)
            assertEquals(12, bitmap!!.width)
            assertTrue("Expected byte decoder to receive file bytes", decodedBytesCount > 0)
        } finally {
            TepImageDecoderRegistry.clear()
            tempFile.delete()
        }
    }

    @Test
    fun hStackInsideHorizontalScrollKeepsLineLimitTextVisibleBesideTrailingButton() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 8.0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Reference Tab Label", "lineLimit": 1 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "scrollView", "scrollAxes": "horizontal" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "hStack", "spacing": 6.0 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "hStack", "spacing": 6.0 } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Reference Tab Label", "lineLimit": 1 } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "button", "text": "x" } }""",
            """{ "op": "setChildren", "handle": 5, "children": [6, 7] }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val nodes = composeRule.onAllNodesWithText("Reference Tab Label").fetchSemanticsNodes()
        assertEquals(2, nodes.size)
        val referenceWidth = nodes[0].boundsInRoot.width
        val tabLabelWidth = nodes[1].boundsInRoot.width
        assertTrue(
            "Expected single-line tab label inside horizontal ScrollView to retain full natural width (ref=$referenceWidth, tab=$tabLabelWidth)",
            referenceWidth > 0f && tabLabelWidth >= referenceWidth - 1f,
        )
    }

    @Test
    @Config(qualifiers = "w840dp-h600dp-keysexposed-qwerty")
    fun commandMenuFlattensSectionChildrenIntoMenuItems() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "commandMenuRole": "bar" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "menu", "title": "File", "commandMenuRole": "menu" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "section" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "New Item" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Close Item" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "section" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "button", "title": "Save" } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Workspace" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 5] }""",
            """{ "op": "setChildren", "handle": 6, "children": [7] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 6] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 8] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("File").performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithText("New Item").assertIsDisplayed()
        composeRule.onNodeWithText("Close Item").assertIsDisplayed()
        composeRule.onNodeWithText("Save").assertIsDisplayed()
        composeRule.onNodeWithText("Save").performClick()
        composeRule.waitForIdle()
        assertTrue("Expected menu item click inside Section to forward handle 7", bridge.clicks.contains(7L))
    }

    @Test
    @Config(qualifiers = "w393dp-h852dp-keysexposed-qwerty")
    fun commandMenuBarHidesOnCompactPhoneViewport() { hasNoMenuBar() }

    @Test
    @Config(qualifiers = "w840dp-h600dp-nokeys")
    fun commandMenuBarHidesWithoutAKeyboard() { hasNoMenuBar() }

    @Test
    @Config(qualifiers = "w840dp-h600dp-keysexposed-qwerty")
    fun commandMenuBarHidesWhileAViewHidesTheWindowToolbar() {
        val store = hasNoMenuBar(""", "hidesWindowToolbar": true""")
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 4, "widget": { "kind": "text", "text": "Phone Workspace" } } ] }""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("File").assertIsDisplayed()
    }

    private fun hasNoMenuBar(properties: String = ""): TepStore {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "commandMenuRole": "bar" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "menu", "title": "File", "commandMenuRole": "menu" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "New Item" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Phone Workspace"$properties } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Phone Workspace").assertIsDisplayed()
        composeRule.onNodeWithText("File").assertDoesNotExist()
        return store
    }

    @Test
    fun aToggleInAMenuShowsItsLabel() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "menu", "title": "More" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "toggle", "title": "" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "label", "title": "Pencil", "materialIcon": "edit" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("More").performClick()
        composeRule.onNodeWithText("Pencil").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w400dp-h800dp-mdpi")
    fun rowsOfAFormStartAtOneEdgeAndAPickerIsARowWithAMenu() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "form" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "section", "title": "General" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "toggle", "title": "Sounds", "isOn": true } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "toggle", "title": "" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Sync" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Over Wi-Fi only" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "picker", "title": "Theme", "options": ["System", "Dark"], "selectedIndex": 0 } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "navigationLink", "title": "Language" } }""",
            """{ "op": "create", "handle": 9, "widget": { "kind": "button", "title": "Sign Out", "buttonRole": "destructive" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5, 6] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4, 7, 8, 9] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun bounds(text: String) = composeRule.onNodeWithText(text, useUnmergedTree = true).getUnclippedBoundsInRoot()
        val lefts = listOf("General", "Sounds", "Sync", "Over Wi-Fi only", "Theme", "System", "Language", "Sign Out").associateWith { bounds(it).left.value }
        assertEquals("$lefts", 1, lefts.values.toSet().size)
        assertTrue(bounds("Over Wi-Fi only").top >= bounds("Sync").bottom)
        composeRule.onNodeWithText("Theme").performClick()
        composeRule.onNodeWithText("Dark").performClick()
        assertEquals(listOf(7L to 1), bridge.selectionChanges)
        // The whole row can be tapped.
        composeRule.onNodeWithText("Sign Out").assertWidthIsAtLeast(300.dp).performClick()
        assertEquals(listOf(9L), bridge.clicks)
    }

    /** A letter is one pixel wide here. */
    private val longTitle = "long title ".repeat(20).trim()

    private fun showBar(vararg items: Pair<String, String>, title: String = longTitle): RecordingBridge {
        val handles = items.indices.map { 10L + it }
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "toolbar" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Page", "navigationTitle": "$title" } }""",
            *items.flatMapIndexed { index, (placement, widget) ->
                listOf(
                    """{ "op": "create", "handle": ${10 + index}, "widget": { "kind": "hStack", "toolbarPlacement": "$placement" } }""",
                    """{ "op": "create", "handle": ${30 + index}, "widget": { $widget } }""",
                    """{ "op": "setChildren", "handle": ${10 + index}, "children": [${30 + index}] }""",
                )
            }.toTypedArray(),
            """{ "op": "create", "handle": 50, "widget": { "kind": "button", "title": "Settings" } }""",
            """{ "op": "create", "handle": 51, "widget": { "kind": "image", "materialIcon": "more_horiz" } }""",
            *items.indices.filter { items[it].second == DOTS }.map { """{ "op": "setChildren", "handle": ${30 + it}, "children": [50, 51] }""" }.toTypedArray(),
            """{ "op": "setChildren", "handle": 2, "children": [3, ${handles.joinToString()}] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        return bridge
    }

    private fun icon(name: String) = """"kind": "button", "materialIcon": "add", "accessibilityLabel": "$name""""

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun actionsWithoutRoomInTheBarGoIntoItsMenu() {
        val bridge = showBar(
            "automatic" to icon("One"), "automatic" to icon("Two"), "automatic" to icon("Three"), "automatic" to icon("Four"),
            "primaryAction" to icon("Add"), "automatic" to DOTS,
        )
        for (name in listOf("One", "Two", "Add")) composeRule.onNodeWithContentDescription(name).assertIsDisplayed()
        for (name in listOf("Three", "Four")) composeRule.onNodeWithContentDescription(name).assertIsNotDisplayed()
        composeRule.onNodeWithText(longTitle).assertIsDisplayed()
        // One menu, with the app's own items after those that had no room.
        composeRule.onNodeWithContentDescription("More").performClick()
        val tops = listOf("Three", "Four", "Settings").map { composeRule.onNodeWithText(it).assertIsDisplayed().getUnclippedBoundsInRoot().top.value }
        assertEquals(tops.sorted(), tops)
        composeRule.onNodeWithText("Four").performClick()
        assertEquals(listOf(33L), bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aShortTitleLeavesItsRoomToTheActions() {
        showBar(*(1..5).map { "automatic" to icon("Action $it") }.toTypedArray(), title = "A")
        for (index in 1..5) composeRule.onNodeWithContentDescription("Action $index").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aPhonesBarHasOnlyItsSecondaryActionsInTheMenuWhenAllFit() {
        showBar("secondaryAction" to icon("Archive"), "automatic" to icon("Share"), "automatic" to """"kind": "button", "title": "Edit"""")
        composeRule.onNodeWithContentDescription("Archive").assertIsNotDisplayed()
        composeRule.onNodeWithContentDescription("Share").assertIsDisplayed()
        composeRule.onNodeWithText("Edit").assertIsDisplayed()
        composeRule.onNodeWithContentDescription("More").performClick()
        composeRule.onNodeWithText("Archive").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1280dp-h800dp-mdpi")
    fun aWideBarShowsAllActionsWithoutAMenu() {
        showBar(*(1..8).map { "automatic" to icon("Action $it") }.toTypedArray())
        for (index in 1..8) composeRule.onNodeWithContentDescription("Action $index").assertIsDisplayed()
        composeRule.onNodeWithContentDescription("More").assertIsNotDisplayed()
    }

    @Test
    fun theDotsOfAnOverflowMenuStandUprightInAToolbar() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "toolbar" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "menu", "toolbarPlacement": "primaryAction" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "New Item" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "image", "materialIcon": "more_horiz" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Page" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 5] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 6] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithContentDescription("More", useUnmergedTree = true).performClick()
        composeRule.onNodeWithText("New Item").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w860dp-h800dp-mdpi")
    fun aHiddenSidebarHasAButton() {
        val split = """"kind": "navigationSplitView", "columnVisibility": """
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { $split "detailOnly" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Detail" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithContentDescription("Show Sidebar").performClick()
        assertEquals(listOf(1L to true), bridge.boolChanges)
        fun update(properties: String, vararg more: String) {
            val changes = listOf("""{ "op": "update", "handle": 1, "widget": { $split $properties } }""", *more).joinToString()
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ $changes ] }""")
            composeRule.waitForIdle()
        }
        update(
            """"all"""", """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Plants" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [3, 2] }""",
        )
        composeRule.onNodeWithContentDescription("Hide Sidebar").performClick()
        assertEquals(1L to false, bridge.boolChanges.last())
        update(""""all", "removesSidebarToggle": true""")
        composeRule.onNodeWithContentDescription("Hide Sidebar").assertDoesNotExist()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w860dp-h800dp-mdpi")
    fun theSidebarButtonIsInTheRowOfTheWindowsTabs() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "windowTabs", "windowTabs": { "tabs": [ { "key": "k1", "title": "Alpha", "isClosable": false } ], "selected": "k1", "canAdd": false, "canMove": false } } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "navigationSplitView", "columnVisibility": "detailOnly" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Detail" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val button = composeRule.onNodeWithContentDescription("Show Sidebar").getUnclippedBoundsInRoot()
        val tab = composeRule.onNodeWithText("Alpha").getUnclippedBoundsInRoot()
        assertTrue("$button, $tab", button.right <= tab.left && button.top < tab.bottom && tab.top < button.bottom)
    }

    @Test
    fun windowTabsRendersMaterialTabsAndForwardsSelectCloseAdd() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "windowTabs", "windowTabs": { "tabs": [ { "key": "k1", "title": "Alpha", "isClosable": false }, { "key": "k2", "title": "Beta", "isClosable": true } ], "selected": "k1", "canAdd": true, "canMove": true } } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Document body" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Alpha").assertIsDisplayed()
        composeRule.onNodeWithText("Beta").assertIsDisplayed()
        composeRule.onNodeWithText("Document body").assertIsDisplayed()

        composeRule.onNodeWithText("Beta").performClick()
        composeRule.waitForIdle()
        assertTrue(
            "Expected selecting Beta tab to emit 'select k2', got ${bridge.textChanges}",
            bridge.textChanges.contains(1L to "select k2"),
        )

        composeRule.onNodeWithContentDescription("Close Beta").performClick()
        composeRule.waitForIdle()
        assertTrue(
            "Expected closing Beta tab to emit 'close k2', got ${bridge.textChanges}",
            bridge.textChanges.contains(1L to "close k2"),
        )

        composeRule.onNodeWithContentDescription("New Tab").performClick()
        composeRule.waitForIdle()
        assertTrue(
            "Expected add tab button to forward handle 1 click, got ${bridge.clicks}",
            bridge.clicks.contains(1L),
        )
    }

    @Test
    fun aWindowTabIsMovedByHoldingItOrWithTheMouse() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "windowTabs", "windowTabs": { "tabs": [ { "key": "k1", "title": "Alpha", "isClosable": false }, { "key": "k2", "title": "Beta", "isClosable": false }, { "key": "k3", "title": "Gamma", "isClosable": false } ], "selected": "k1", "canAdd": false, "canMove": true } } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val alpha = composeRule.onNodeWithText("Alpha")
        val far = with(composeRule.density) { 110.dp.toPx() }
        alpha.performTouchInput { down(center); advanceEventTime(1000); moveBy(Offset(far / 2, 0f)); moveBy(Offset(far / 2, 0f)); up() }
        composeRule.waitForIdle()
        assertEquals(listOf(1L to "move k1 1"), bridge.textChanges)

        // Too short a way changes nothing.
        alpha.performTouchInput { down(center); advanceEventTime(1000); moveBy(Offset(far / 5, 0f)); up() }
        composeRule.waitForIdle()
        assertEquals(1, bridge.textChanges.size)

        composeRule.onNodeWithText("Gamma").performMouseInput { moveTo(center); press(); moveBy(Offset(-far, 0f)); moveBy(Offset(-far * 1.5f, 0f)); release() }
        composeRule.waitForIdle()
        assertEquals(1L to "move k3 0", bridge.textChanges.last())
        assertEquals(2, bridge.textChanges.size)
    }

    @Test
    fun aWindowTabLetGoBelowTheStripIsTornOff() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "group", "gestureKind": "windowTabs", "windowTabs": { "tabs": [ { "key": "k1", "title": "Alpha", "isClosable": false }, { "key": "k2", "title": "Beta", "isClosable": false } ], "selected": "k1", "canAdd": false, "canMove": true, "canTearOff": true } } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val down = with(composeRule.density) { 150.dp.toPx() }
        composeRule.onNodeWithText("Beta").performMouseInput { moveTo(center); press(); moveBy(Offset(0f, down / 2)); moveBy(Offset(0f, down / 2)); release() }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Alpha").performTouchInput { down(center); advanceEventTime(1000); moveBy(Offset(3f, down)); up() }
        composeRule.waitForIdle()
        // Back over the strip it only stays or moves.
        composeRule.onNodeWithText("Alpha").performMouseInput { moveTo(center); press(); moveBy(Offset(0f, down)); moveBy(Offset(0f, -down)); release() }
        composeRule.waitForIdle()
        assertEquals(listOf(1L to "tearOff k2", 1L to "tearOff k1"), bridge.textChanges)
    }

    @Test
    fun aWindowTabHasAMenuByHoldingItOrARightClick() {
        fun tabs(menu: String) = """"kind": "group", "gestureKind": "windowTabs", "windowTabs": { "tabs": [ { "key": "k1", "title": "Alpha", "isClosable": true }, { "key": "k2", "title": "Beta", "isClosable": false } ], "selected": "k1", "canAdd": true, "canMove": true, "hasMenus": true $menu }"""
        val store = TepStore()
        // Answers as Swift does.
        val bridge = object : RecordingBridge() {
            override fun onTextChanged(handle: Long, value: String) {
                super.onTextChanged(handle, value)
                if (!value.startsWith("menu ")) return
                val key = value.removePrefix("menu ")
                store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 3, "widget": { "kind": "contextMenu" } },
                    { "op": "create", "handle": 4, "widget": { "kind": "color" } },
                    { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Copy $key" } },
                    { "op": "setChildren", "handle": 3, "children": [4, 5] },
                    { "op": "setChildren", "handle": 1, "children": [2, 3] },
                    { "op": "update", "handle": 1, "widget": { ${tabs(", \"menuOf\": \"$key\"")} } } ] }""")
            }
        }
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
            { "op": "create", "handle": 1, "widget": { ${tabs("")} } },
            { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Document body" } },
            { "op": "setChildren", "handle": 1, "children": [2] }, { "op": "setRoot", "handle": 1 } ] }""")
        composeRule.setContent { TepComposeHost(store, bridge) }
        val beta = composeRule.onNodeWithText("Beta")
        val far = with(composeRule.density) { 110.dp.toPx() }

        for (jitter in listOf(2f, 0f)) {
            bridge.textChanges.clear()
            beta.performTouchInput { down(center); advanceEventTime(1000); if (jitter > 0) moveBy(Offset(jitter, 0f)); up() }
            composeRule.waitForIdle()
            assertEquals("holding neither chooses nor moves", listOf(1L to "menu k2"), bridge.textChanges)
        }
        composeRule.onNodeWithText("Copy k2").performClick()
        composeRule.waitForIdle()
        assertEquals(listOf(5L), bridge.clicks)
        composeRule.onNodeWithText("Copy k2").assertDoesNotExist()

        composeRule.onNodeWithText("Alpha").performMouseInput { rightClick(center) }
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Copy k1").performClick()
        composeRule.waitForIdle()
        assertEquals(listOf(1L to "menu k2", 1L to "menu k1"), bridge.textChanges)
        composeRule.onNodeWithText("Document body").assertIsDisplayed()

        composeRule.onNodeWithText("Alpha").performTouchInput { down(center); advanceEventTime(1000); moveBy(Offset(far / 2, 0f)); moveBy(Offset(far, 0f)); up() }
        composeRule.waitForIdle()
        assertEquals("a tab can still be moved", 1L to "move k1 1", bridge.textChanges.last())
        composeRule.onNodeWithText("Copy k1").assertDoesNotExist()
        val touch = composeRule.onNodeWithContentDescription("Close Alpha").fetchSemanticsNode().size
        assertTrue("48 dp for a finger, not $touch", minOf(touch.width, touch.height) >= with(composeRule.density) { 48.dp.roundToPx() })
    }

    @Test
    fun arrowKeysMarkSuggestionsWhileTheFieldKeepsTheFocus() {
        val store = TepStore()
        val bridge = RecordingBridge()
        val page = """{ "abiVersion": 1, "mutations": [
            { "op": "create", "handle": 1, "widget": { "kind": "popover", "isPresented": true, "textFieldStyle": "suggestions" } },
            { "op": "create", "handle": 2, "widget": { "kind": "textField", "placeholder": "Fruit", "accessibilityIdentifier": "field" } },
            { "op": "create", "handle": 3, "widget": { "kind": "vStack" } },
            { "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Apple", "buttonStyle": "plain", "accessibilityIdentifier": "apple" } },
            { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Pear", "buttonStyle": "plain", "accessibilityIdentifier": "pear" } },
            { "op": "setChildren", "handle": 3, "children": [4, 5] },
            { "op": "setChildren", "handle": 1, "children": [2, 3] },
            { "op": "setRoot", "handle": 1 } ] }"""
        store.applyMutationBatchJson(page)
        composeRule.setContent { TepComposeHost(store, bridge) }
        val field = composeRule.onNodeWithTag("field")
        fun press(key: Key) {
            field.performKeyInput { pressKey(key) }
            composeRule.waitForIdle()
        }
        fun marked() = listOf("apple", "pear").filter { name ->
            composeRule.onNodeWithTag(name).fetchSemanticsNode().config.getOrNull(SemanticsProperties.Selected) == true
        }
        field.performClick()
        assertEquals(emptyList<String>(), marked())
        press(Key.DirectionDown)
        assertEquals(listOf("apple"), marked())
        press(Key.DirectionDown)
        press(Key.DirectionDown)
        assertEquals(listOf("pear"), marked())
        press(Key.DirectionUp)
        assertEquals(listOf("apple"), marked())
        press(Key.DirectionUp)
        assertEquals(emptyList<String>(), marked())
        press(Key.Enter)
        assertEquals("Return without a mark is the field's own", emptyList<Long>(), bridge.clicks.filter { it != 2L })
        press(Key.DirectionDown)
        press(Key.DirectionDown)
        press(Key.Enter)
        assertEquals(listOf(5L), bridge.clicks.filter { it != 2L })
        press(Key.Escape)
        assertEquals(listOf(5L, 1L), bridge.clicks.filter { it != 2L })
        assertEquals("The field has the focus all the time", listOf(2L to true), bridge.focusChanges)
        // What the app fills in goes on where the person types.
        for ((text, typed) in listOf("app" to "apps", "apple" to "apples")) {
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
                { "op": "update", "handle": 2, "widget": { "kind": "textField", "placeholder": "Fruit", "text": "$text", "accessibilityIdentifier": "field" } } ] }""")
            composeRule.waitForIdle()
            field.performTextInput("s")
            composeRule.waitForIdle()
            assertEquals(2L to typed, bridge.textChanges.last())
        }
        // In a field of several lines Down moves the cursor.
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
            { "op": "update", "handle": 2, "widget": { "kind": "textField", "placeholder": "Fruit", "isMultiline": true, "accessibilityIdentifier": "field" } } ] }""")
        composeRule.waitForIdle()
        press(Key.DirectionDown)
        assertEquals(emptyList<String>(), marked())
    }

    @Test
    fun aViewThatIsDraggedStaysWhenTheTextSizeOfTheSystemChanges() {
        val store = TepStore()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
            { "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Drag me", "dragPayload": "me" } },
            { "op": "setRoot", "handle": 1 } ] }""")
        var fontScale by mutableStateOf(1f)
        composeRule.setContent {
            CompositionLocalProvider(LocalDensity provides Density(LocalDensity.current.density, fontScale)) {
                TepComposeHost(store = store, bridge = RecordingBridge())
            }
        }
        fontScale = 1.6f
        composeRule.onNodeWithText("Drag me").assertIsDisplayed()
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aFixedFontStaysWhenTheTextSizeOfTheSystemChanges() {
        val store = TepStore()
        fun text(handle: Int, text: String, more: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "text", "text": "$text", "fontSize": 20, "accessibilityIdentifier": "$text" $more } },"""
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
            { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
            ${text(2, "fixed", """, "fontSizeIsFixed": true""")}
            ${text(3, "grows", "")}
            ${text(4, "runs", """, "fontSizeIsFixed": true, "textRuns": [{ "text": "runs", "fontSize": 20, "fontSizeIsFixed": true }]""")}
            ${text(5, "mixed", """, "textRuns": [{ "text": "mixed", "fontSize": 20, "fontSizeIsFixed": true }]""")}
            { "op": "create", "handle": 6, "widget": { "kind": "image", "materialIcon": "star", "fontSize": 20, "fontSizeIsFixed": true, "accessibilityIdentifier": "icon" } },
            { "op": "create", "handle": 7, "widget": { "kind": "image", "materialIcon": "star", "fontSize": 20, "accessibilityIdentifier": "growing icon" } },
            { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6, 7] },
            { "op": "setRoot", "handle": 1 } ] }""")
        var fontScale by mutableStateOf(1f)
        composeRule.setContent {
            CompositionLocalProvider(LocalDensity provides Density(1f, fontScale)) { TepComposeHost(store = store, bridge = RecordingBridge()) }
        }
        fun widths() = listOf("fixed", "grows", "runs", "mixed", "icon", "growing icon").map {
            composeRule.onNodeWithTag(it, useUnmergedTree = true).fetchSemanticsNode().size.width.toFloat()
        }
        val before = widths()
        fontScale = 2f
        composeRule.waitForIdle()
        val ratios = widths().zip(before) { now, then -> now / then }
        // Android makes large text grow less than small text.
        listOf(false, true, false, false, false, true).zip(ratios) { grows, ratio -> assertTrue("$ratios", if (grows) ratio > 1.5f else ratio in 0.95f..1.05f) }

        fun canvas(run: String, scale: Float) = Density(1f, scale).let { density ->
            TepCanvasText.layout(
                androidx.compose.ui.text.TextMeasurer(androidx.compose.ui.text.font.createFontFamilyResolver(androidx.test.core.app.ApplicationProvider.getApplicationContext<android.content.Context>()), density, androidx.compose.ui.unit.LayoutDirection.Ltr),
                org.json.JSONObject("""{ "runs": [{ "text": "label", "size": 20 $run }] }"""), density,
            ).size.width.toFloat()
        }
        assertEquals(1f, canvas(""", "fixed": true""", 2f) / canvas("", 1f), 0.05f)
        assertTrue(canvas("", 2f) / canvas("", 1f) > 1.5f)
    }

    /** What "Display size" in the settings does: the window has the pixels that it had. */
    @Test
    fun theAppIsToldOfTheWindowsSizeWhenOnlyTheDensityChanges() {
        val store = TepStore()
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
            { "op": "create", "handle": 1, "widget": { "kind": "text", "text": "Here" } },
            { "op": "setRoot", "handle": 1 } ] }""")
        val widths = mutableListOf<Double>()
        val bridge = object : TepEventBridge by RecordingBridge() {
            override fun setViewportSize(widthDp: Double, heightDp: Double) { widths += widthDp }
        }
        var density by mutableStateOf(1f)
        composeRule.setContent {
            CompositionLocalProvider(LocalDensity provides Density(density)) { TepComposeHost(store = store, bridge = bridge) }
        }
        composeRule.waitForIdle()
        density = 2f
        composeRule.waitForIdle()
        assertEquals(listOf(widths[0], widths[0] / 2), widths)
    }

    /** TalkBack reads a field's text and state, and its description only while it is empty. */
    @Test
    fun aFieldWithTextSaysWhichOneItIs() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "textField", "text": "Ada", "accessibilityLabel": "First", "accessibilityIdentifier": "full" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "textField", "text": "", "placeholder": "last", "accessibilityLabel": "Last", "accessibilityIdentifier": "empty" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "textField", "text": "Oslo", "placeholder": "City" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "searchBar", "text": "bread", "placeholder": "Search errands" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun field(id: String) = composeRule.onNodeWithTag(id).fetchSemanticsNode().config
        val state = androidx.compose.ui.semantics.SemanticsProperties.StateDescription
        val name = androidx.compose.ui.semantics.SemanticsProperties.ContentDescription
        val typed = androidx.compose.ui.semantics.SemanticsProperties.EditableText
        assertEquals("Ada" to "First", field("full")[typed].text to field("full").getOrElse(state) { "" })
        assertEquals("" to "", field("empty")[typed].text to field("empty").getOrElse(state) { "" })
        assertEquals(listOf("Last"), field("empty")[name])
        // One without a prompt has its title as the placeholder, which is gone by now.
        assertEquals("City", composeRule.onNodeWithText("Oslo").fetchSemanticsNode().config.getOrElse(state) { "" })
        assertEquals("Search errands", composeRule.onNodeWithText("bread").fetchSemanticsNode().config.getOrElse(state) { "" })
    }

    @Test
    fun aSpacerGetsAllTheWidthThatItsRowHasLeft() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300, "accessibilityIdentifier": "room" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 8 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "hStack", "spacing": 4 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Train", "lineLimit": 1 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "spacer", "minLength": 8 } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "End" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "hStack", "spacing": 8 } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "text", "text": "${"A name ".repeat(400)}", "lineLimit": 1 } }""",
            """{ "op": "create", "handle": 9, "widget": { "kind": "spacer", "minLength": 20 } }""",
            """{ "op": "create", "handle": 10, "widget": { "kind": "text", "text": "Short" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 5, 6] }""",
            """{ "op": "setChildren", "handle": 7, "children": [8, 9, 10] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 7] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun place(text: String) = composeRule.onNodeWithText(text, substring = true).getUnclippedBoundsInRoot()
        val room = composeRule.onNodeWithTag("room").getUnclippedBoundsInRoot()
        assertEquals("the first view is at the start", room.left.value, place("Train").left.value, 1f)
        assertEquals("the last one at the end", room.right.value, place("End").right.value, 1f)
        assertEquals("also after a text that is cut off", room.right.value, place("Short").right.value, 1f)
        assertEquals("which leaves the spacer its least length", 36f, (place("Short").left - place("A name").right).value, 1f)
    }

    @Test
    fun aRowOfFixedSizeShowsAllItsTexts() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack", "fixedSizeHorizontal": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "hStack", "spacing": 6 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "White", "lineLimit": 1 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "0 moves", "lineLimit": 1 } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 5] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val white = composeRule.onNodeWithText("White").getUnclippedBoundsInRoot()
        assertTrue("the first text has a width: $white", (white.right - white.left).value >= 4f)
    }

    @Test
    fun cardsInARowOfFixedHeightAreAsTallAsTheTallest() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300, "height": 500 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 6, "fixedSizeVertical": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "vStack", "fillMaxWidth": true, "fillMaxHeight": true, "accessibilityIdentifier": "low" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "vStack", "fillMaxWidth": true, "fillMaxHeight": true, "accessibilityIdentifier": "tall" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "color", "height": 40 } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "color", "height": 90 } }""",
            """{ "op": "setChildren", "handle": 3, "children": [5] }""",
            """{ "op": "setChildren", "handle": 4, "children": [6] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun height(tag: String) = composeRule.onNodeWithTag(tag).getUnclippedBoundsInRoot().run { (bottom - top).value }
        assertEquals("the tall one has its own height", 90f, height("tall"), 1f)
        assertEquals("the low one has the same", 90f, height("low"), 1f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun longButtonsOfAnAlertAreUnderEachOther() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "alert", "isPresented": true, "alertTitle": "New", "alertMessage": "${"A sentence or two. ".repeat(150)}" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Pick a much longer starting point…" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Create" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Cancel", "buttonRole": "cancel" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val bounds = listOf("Pick a much longer starting point…", "Create", "Cancel").map { composeRule.onNodeWithText(it).assertIsDisplayed().getUnclippedBoundsInRoot() }
        assertTrue("each title is on one line: $bounds", bounds.all { it.right - it.left > it.bottom - it.top })
        assertTrue("the long one is alone on its line: $bounds", bounds[0].bottom <= bounds[1].top || bounds[1].bottom <= bounds[0].top)
    }

    @Test
    fun aButtonBesideAStackWithASpacerHasItsRoom() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300, "height": 500 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 12 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "buttonStyle": "plain" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "hStack", "spacing": 12 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "text", "text": "Title" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "spacer", "minLength": 0 } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "button", "title": "Rename", "buttonStyle": "bordered", "accessibilityIdentifier": "second" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5, 6] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 7] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val second = composeRule.onNodeWithTag("second").getUnclippedBoundsInRoot()
        assertTrue("it is wide enough: $second", (second.right - second.left).value >= 40f)
        assertTrue("and in the row: $second", second.right.value <= 1280f)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi-keysexposed-qwerty")
    fun theSelectionOfAListFollowsTheArrowKeys() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list", "accessibilityIdentifier": "list" } }""",
            *(0..2).map { """{ "op": "create", "handle": ${10 + it}, "widget": { "kind": "text", "text": "Row $it", "listRowIndex": $it, "listRowIsSelected": false } }""" }.toTypedArray(),
            """{ "op": "create", "handle": 20, "widget": { "kind": "text", "text": "No row of the selection" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [10, 20, 11, 12] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun keys(act: androidx.compose.ui.test.KeyInjectionScope.() -> Unit) = composeRule.onNodeWithTag("list").performKeyInput(act)
        composeRule.onNodeWithText("Row 0").performClick()
        keys { pressKey(Key.DirectionDown) }
        assertEquals(listOf(0, -1, 1), bridge.selectionChanges.map { it.second })
        keys { keyDown(Key.ShiftLeft); pressKey(Key.DirectionDown); keyUp(Key.ShiftLeft) }
        assertEquals(listOf(0, -1, 1, 2), bridge.selectionChanges.map { it.second })
        keys { keyDown(Key.CtrlLeft); pressKey(Key.DirectionUp); keyUp(Key.CtrlLeft); pressKey(Key.Spacebar) }
        assertEquals(listOf(0, -1, 1, 2, 1), bridge.selectionChanges.map { it.second })
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi-keysexposed-qwerty")
    fun aRowHasTheFocusAfterATapOnSomethingInIt() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list", "accessibilityIdentifier": "list" } }""",
            """{ "op": "create", "handle": 10, "widget": { "kind": "text", "text": "Row 0", "listRowIndex": 0, "listRowIsSelected": false } }""",
            """{ "op": "create", "handle": 11, "widget": { "kind": "group", "gestureKind": "tap", "listRowIndex": 1, "listRowIsSelected": false } }""",
            """{ "op": "create", "handle": 12, "widget": { "kind": "text", "text": "Row 1" } }""",
            """{ "op": "create", "handle": 13, "widget": { "kind": "hStack", "listRowIndex": 2, "listRowIsSelected": false } }""",
            """{ "op": "create", "handle": 14, "widget": { "kind": "textField", "text": "", "accessibilityIdentifier": "field" } }""",
            """{ "op": "setChildren", "handle": 11, "children": [12] }""",
            """{ "op": "setChildren", "handle": 13, "children": [14] }""",
            """{ "op": "setChildren", "handle": 1, "children": [10, 11, 13] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Row 1").performClick()
        assertEquals("the row's own tap", listOf(11L), bridge.clicks)
        assertEquals(11L, store.focusedRow)
        composeRule.onNodeWithTag("list").performKeyInput { pressKey(Key.DirectionUp) }
        assertEquals(listOf(-1, 0), bridge.selectionChanges.map { it.second })
        bridge.selectionChanges.clear()
        val selectAll = { composeRule.onNodeWithTag("list").performKeyInput { withKeyDown(Key.CtrlLeft) { pressKey(Key.A) } } }
        selectAll()
        assertEquals("Ctrl+A", listOf(1L to -2), bridge.selectionChanges)
        composeRule.onNodeWithTag("field").performClick()
        composeRule.waitForIdle()
        assertEquals("a field in a row keeps the focus", null, store.focusedRow)
        selectAll()
        assertEquals("and selects its own text", 1, bridge.selectionChanges.size)
    }

    @Test
    fun aKeySaysWhetherATextFieldGetsItNext() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "keyPress", "isOn": true } }""",
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "textField", "text": "", "accessibilityIdentifier": "field" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "title": "Beside" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        composeRule.onNodeWithTag("field").performClick()
        composeRule.onNodeWithTag("field").performKeyInput { pressKey(Key.A) }
        assertEquals(listOf(9, 12), bridge.keyPhases)
        bridge.keyPhases.clear()
        composeRule.onNodeWithText("Beside").requestFocus()
        composeRule.onNodeWithText("Beside").performKeyInput { pressKey(Key.A) }
        assertEquals(listOf(1, 4), bridge.keyPhases)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aPageHasTheRoomOfItsTab() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "color", "accessibilityIdentifier": "page" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "vStack", "accessibilityIdentifier": "page" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "width": 40, "height": 40, "accessibilityIdentifier": "inside" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "color", "width": 40, "height": 40, "accessibilityIdentifier": "page" } }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun page(child: Int): androidx.compose.ui.geometry.Rect {
            store.applyMutationBatchJson("""{ "mutations": [ { "op": "setChildren", "handle": 1, "children": [$child] } ] }""")
            composeRule.waitForIdle()
            return composeRule.onNodeWithTag(if (child == 3) "inside" else "page").fetchSemanticsNode().boundsInRoot
        }
        val color = page(2)
        assertTrue("a color fills it: $color", color.left == 0f && color.top == 0f && color.right == 360f && color.bottom > 600f)
        for (child in listOf(3, 5)) assertEquals("one with a size is in the middle", color.center, page(child).center)
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aBarsTextIsForTheBarsColor() {
        show()
        val activity = TepPictures.activity!!.get()!!
        /** The red, green and blue of the pixels of a bar with a wide title. */
        fun bar(looks: String): List<Triple<Int, Int, Int>> {
            val store = TepStore()
            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "navigationStack" } },
                { "op": "create", "handle": 2, "widget": { "kind": "color", "navigationTitle": "MMMMMMMM"$looks } },
                { "op": "setChildren", "handle": 1, "children": [2] }, { "op": "setRoot", "handle": 1 } ] }""")
            val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), 360.0, 400.0, 1.0) }!!
            return (16 until 200).flatMap { x -> (0 until 64).map { picture.getPixel(x, it) } }
                .map { Triple(android.graphics.Color.red(it), android.graphics.Color.green(it), android.graphics.Color.blue(it)) }
        }
        val blue = """, "barBackground": { "r": 0.0, "g": 0.0, "b": 0.4, "a": 1.0 }"""
        val scheme = """, "barColorScheme": "dark""""
        fun hasLight(pixels: List<Triple<Int, Int, Int>>) = pixels.any { it.first > 200 && it.second > 200 }
        assertFalse("dark text without a scheme", hasLight(bar(blue)))
        assertTrue("light text for a dark bar", hasLight(bar(blue + scheme)))
        val own = bar(blue + """, "barForeground": { "r": 0.0, "g": 1.0, "b": 0.0, "a": 1.0 }""")
        assertTrue("the app's color", own.any { it.first < 30 && it.second > 230 })
        assertEquals("a bar without a color stays as it is", bar(""), bar(scheme))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aCalendarCanBeInPlace() {
        val noon = java.util.Calendar.getInstance().apply { clear(); set(2025, 0, 10, 12, 30) }.timeInMillis / 1000.0
        val february = java.util.Calendar.getInstance().apply { clear(); set(2025, 1, 3, 12, 30) }.timeInMillis / 1000.0
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "scrollView" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "datePicker", "title": "Day", "doubleValue": $noon, "options": ["date", "hourAndMinute"], "showsCalendar": true } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "divider" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Day").assertIsDisplayed()
        assertTrue("nothing is sent before a choice: ${bridge.doubleChanges}", bridge.doubleChanges.isEmpty())
        composeRule.onNodeWithText("January 15, 2025", substring = true).performClick()
        composeRule.waitForIdle()
        assertEquals("the day changes and the time stays", listOf(3L to noon + 5 * 86400), bridge.doubleChanges.toList())
        composeRule.mainClock.advanceTimeBy(600)
        composeRule.onNode(androidx.compose.ui.test.hasText("January 10, 2025", substring = true) and androidx.compose.ui.test.isSelected()).assertExists("the app kept its date")
        store.applyMutationBatchJson("""{ "mutations": [ { "op": "update", "handle": 3, "widget": { "kind": "datePicker", "title": "Day", "doubleValue": $february, "options": ["date", "hourAndMinute"], "showsCalendar": true } } ] }""")
        composeRule.waitForIdle()
        composeRule.onNodeWithText("February 3, 2025", substring = true).assertExists()
        assertEquals("the app's own change isn't sent back", 1, bridge.doubleChanges.size)
    }

    @Test
    fun aMenuCanStayOpenAfterAChoice() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "menu", "title": "Sort" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "button", "title": "More", "keepsMenuOpen": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Done" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Sort").performClick()
        composeRule.onNodeWithText("More").performClick()
        composeRule.onNodeWithText("Done").assertIsDisplayed()
        composeRule.onNodeWithText("Done").performClick()
        composeRule.onNodeWithText("More").assertDoesNotExist()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aPageCanHideTheTabBar() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "navigationStack" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "navigationTitle": "First" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "navigationTitle": "Detail", "hidesTabBar": true, "accessibilityIdentifier": "detail" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun open(page: Int) {
            store.applyMutationBatchJson("""{ "mutations": [ { "op": "setChildren", "handle": 2, "children": [$page] } ] }""")
            composeRule.waitForIdle()
        }
        composeRule.onNodeWithText("Two").assertIsDisplayed()
        open(4)
        composeRule.onNodeWithText("Two").assertDoesNotExist()
        assertEquals("the page has the bar's room", 800f, composeRule.onNodeWithTag("detail").fetchSemanticsNode().boundsInRoot.bottom)
        open(3)
        composeRule.onNodeWithText("Two").assertIsDisplayed()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun radioButtonsCanBeSideBySide() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "picker", "pickerStyle": "inline", "options": ["One", "Two"], "selectedIndex": 0, "hasRadiosInRow": true } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val (one, two) = listOf("One", "Two").map { composeRule.onNodeWithText(it).fetchSemanticsNode().boundsInRoot }
        assertTrue("$one $two", one.top == two.top && two.left > one.right)
    }

    @Test
    fun aKeyGoesToTheInnermostViewFirst() {
        fun keys(handle: Int) = """{ "op": "create", "handle": $handle, "widget": { "kind": "group", "gestureKind": "keyPress", "isOn": true } }"""
        val (store, bridge) = show(
            keys(2), keys(3), keys(4),
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Inside" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Beside" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "textField", "text": "", "accessibilityIdentifier": "field" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [3, 6, 7] }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        fun heard(press: () -> Unit): List<Long> {
            bridge.keyPresses.clear()
            press()
            return bridge.keyPresses.map { it.first }.also { assertEquals("down and up", 0, it.size % 2) }.let { it.take(it.size / 2) }
        }
        fun pressIn(title: String, key: Key) = composeRule.onNodeWithText(title).run { requestFocus(); performKeyInput { pressKey(key) } }
        assertEquals(listOf(4L, 3L, 2L), heard { pressIn("Inside", Key.A) })
        assertEquals(listOf(2L), heard { pressIn("Beside", Key.A) })
        assertEquals("a button hears Enter last", listOf(4L, 3L, 2L), heard { pressIn("Inside", Key.Enter) })
        assertEquals(listOf(5L), bridge.clicks)
        composeRule.onNodeWithTag("field").performClick()
        assertEquals(listOf(2L), heard { composeRule.onNodeWithTag("field").performKeyInput { pressKey(Key.A) } })
        // The one in the middle goes away.
        store.applyMutationBatchJson("""{ "mutations": [ { "op": "setChildren", "handle": 1, "children": [4, 6, 7] } ] }""")
        composeRule.waitForIdle()
        assertEquals(listOf(4L, 2L), heard { pressIn("Inside", Key.A) })
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi-keysexposed-qwerty")
    fun aListHearsItsKeysBeforeTheViewsAroundIt() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 2, "widget": { "kind": "group", "gestureKind": "keyPress", "isOn": true } }""",
            """{ "op": "create", "handle": 1, "widget": { "kind": "list", "accessibilityIdentifier": "list" } }""",
            *(0..1).map { """{ "op": "create", "handle": ${10 + it}, "widget": { "kind": "text", "text": "Row $it", "listRowIndex": $it, "listRowIsSelected": false } }""" }.toTypedArray(),
            """{ "op": "setChildren", "handle": 1, "children": [10, 11] }""",
            """{ "op": "setChildren", "handle": 2, "children": [1] }""",
            """{ "op": "setRoot", "handle": 2 }""",
        )
        composeRule.onNodeWithText("Row 0").performClick()
        composeRule.onNodeWithTag("list").performKeyInput { pressKey(Key.DirectionDown) }
        assertEquals(listOf(0, -1, 1), bridge.selectionChanges.map { it.second })
        assertTrue("${bridge.keyPresses}", bridge.keyPresses.none { it.second == "downArrow" })
        composeRule.onNodeWithTag("list").performKeyInput { pressKey(Key.A) }
        assertTrue("others go on: ${bridge.keyPresses}", bridge.keyPresses.isNotEmpty())
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun viewsOfARowStandOnTheFirstOrLastLine() {
        fun row(handle: Int, alignment: String, spacer: Boolean) = arrayOf(
            """{ "op": "create", "handle": $handle, "widget": { "kind": "hStack", "spacing": 8, "verticalAlignment": "$alignment" } }""",
            """{ "op": "create", "handle": ${handle + 1}, "widget": { "kind": "text", "text": "Big $handle", "fontSize": 40 } }""",
            """{ "op": "create", "handle": ${handle + 2}, "widget": { "kind": "text", "text": "one $handle\ntwo\nthree", "fontSize": 12 } }""",
            """{ "op": "create", "handle": ${handle + 3}, "widget": { "kind": "color", "width": 20, "height": 20, "accessibilityIdentifier": "box $handle", "accessibilityLabel": "box" } }""",
            """{ "op": "create", "handle": ${handle + 4}, "widget": { "kind": "spacer" } }""",
            """{ "op": "setChildren", "handle": $handle, "children": [${handle + 1}, ${handle + 2}, ${handle + 3}${if (spacer) ", ${handle + 4}" else ""}] }""",
        )
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            *row(10, "firstTextBaseline", false), *row(20, "firstTextBaseline", true), *row(30, "lastTextBaseline", false), *row(40, "lastTextBaseline", true),
            """{ "op": "setChildren", "handle": 1, "children": [10, 20, 30, 40] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        for (row in listOf(10, 20, 30, 40)) {
            fun line(text: String, line: androidx.compose.ui.layout.HorizontalAlignmentLine) = composeRule.onNodeWithText(text, substring = true).run {
                getUnclippedBoundsInRoot().top.value + getAlignmentLinePosition(line).value
            }
            val line = if (row < 30) androidx.compose.ui.layout.FirstBaseline else androidx.compose.ui.layout.LastBaseline
            val big = line("Big $row", line)
            assertEquals("row $row", big, line("one $row", line), 1.1f)
            assertEquals("the box of row $row", big, composeRule.onNodeWithTag("box $row").getUnclippedBoundsInRoot().bottom.value, 1.1f)
        }
        assertEquals("sun", tepSpokenName("/data/app/pictures/sun@2x.png"))
        assertEquals("sun.big", tepSpokenName("sun.big"))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aViewOfHigherPriorityGetsItsWidthFirst() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 8, "width": 120 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "the first", "lineLimit": 1, "layoutPriority": 1 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "the second", "lineLimit": 1 } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun isCut(text: String): Boolean {
            val results = mutableListOf<androidx.compose.ui.text.TextLayoutResult>()
            composeRule.onNodeWithText(text).fetchSemanticsNode().config[androidx.compose.ui.semantics.SemanticsActions.GetTextLayoutResult].action?.invoke(results)
            return results.single().isLineEllipsized(0)
        }
        assertEquals(listOf(false, true), listOf(isCut("the first"), isCut("the second")))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi")
    fun theBadgeOfALinkIsAtTheEndOfItsRow() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "navigationLink", "badgeText": "Home", "width": 300 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Wi-Fi" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val title = composeRule.onNodeWithText("Wi-Fi", useUnmergedTree = true).getUnclippedBoundsInRoot()
        val badge = composeRule.onNodeWithText("Home", useUnmergedTree = true).getUnclippedBoundsInRoot()
        assertTrue("$title $badge", badge.right.value > title.left.value + 270)
    }

    /** What is in an open group of a list is in rows below it, and a line is where a section without a header begins. */
    @Test
    fun groupsAndSectionsOfAListAreRows() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "section" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "section" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Above" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "disclosureGroup", "title": "Group", "isExpanded": true } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "One" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "text", "text": "Two" } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Below" } }""",
            """{ "op": "setChildren", "handle": 5, "children": [6, 7] }""",
            """{ "op": "setChildren", "handle": 2, "children": [4, 8] }""",
            """{ "op": "setChildren", "handle": 3, "children": [5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun top(text: String) = composeRule.onNodeWithText(text).getUnclippedBoundsInRoot().top.value
        fun left(text: String) = composeRule.onNodeWithText(text).getUnclippedBoundsInRoot().left.value
        assertEquals(48f, top("Two") - top("One"), 1f)
        assertEquals(left("Group") + 16, left("One"), 1f)
        assertTrue("${top("Group") - top("Below")}", top("Group") - top("Below") > top("Below") - top("Above") + 10)
        composeRule.onNodeWithText("Group").performClick()
        composeRule.runOnIdle { assertEquals("[(5, false)]", bridge.boolChanges.toString()) }
    }

    /** A box's label of views is its last child, and a group's the first; without one, all are what is inside. */
    @Test
    fun labelsOfViewsStandFirst() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "groupBox", "sectionHasHeaderView": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "In the box" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Box" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "disclosureGroup", "sectionHasHeaderView": true, "isExpanded": true } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "Group" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "text", "text": "In the group" } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 5, "children": [6, 7] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val tops = listOf("Box", "In the box", "Group", "In the group").map { composeRule.onNodeWithText(it).getUnclippedBoundsInRoot().top.value }
        assertEquals(tops.sorted(), tops)
    }

    /** A menu in a row is as wide as what it shows, and a symbol in a button of its tint can be seen. */
    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun controlsInARowLeaveRoomForEachOther() {
        val tint = """{ "r": 0, "g": 0, "b": 1, "a": 1 }"""
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 8, "width": 400 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "picker", "title": "Size", "options": ["Small", "Large"], "selectedIndex": 0 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Next" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "buttonStyle": "borderedProminent", "tint": $tint } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "image", "materialIcon": "star", "tint": $tint } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val next = composeRule.onNodeWithText("Next").getUnclippedBoundsInRoot()
        assertTrue("$next", next.left.value < 200 && next.right.value - next.left.value > 30)
        composeRule.onNodeWithText("Small").performClick()
        composeRule.onNodeWithText("Large").performClick()
        composeRule.runOnIdle { assertEquals("[(2, 1)]", bridge.selectionChanges.toString()) }
        val picture = composeRule.runOnIdle { TepPictures.draw(TepPictures.activity!!.get()!!, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
        val y = picture.height / 2
        val blue = (0 until picture.width).filter { picture.getPixel(it, y) == 0xFF0000FF.toInt() }
        val inside = (blue.first()..blue.last()).count { picture.getPixel(it, y) == 0xFFFFFFFF.toInt() }
        assertTrue("$inside", inside > 5)
    }

    /** As iOS: the symbol is as large as its frame, and a text is shortened where it says. */
    @Test
    @Config(sdk = [34], qualifiers = "w411dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aResizableSymbolFillsItsFrame() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 200, "height": 200, "background": { "r": 1, "g": 1, "b": 1, "a": 1 } } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "image", "systemImage": "star.fill", "materialIcon": "star", "imageResizable": true, "width": 200, "height": 100, "foreground": { "r": 1, "g": 0, "b": 0, "a": 1 } } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "a text that is much longer than its frame", "width": 100, "lineLimit": 1, "truncationMode": "middle" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val results = mutableListOf<androidx.compose.ui.text.TextLayoutResult>()
        composeRule.onNodeWithText("a text", substring = true).fetchSemanticsNode().config[androidx.compose.ui.semantics.SemanticsActions.GetTextLayoutResult].action?.invoke(results)
        assertEquals(androidx.compose.ui.text.style.TextOverflow.MiddleEllipsis, results.single().layoutInput.overflow)
        val picture = composeRule.runOnIdle { TepPictures.draw(TepPictures.activity!!.get()!!, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
        val red = (0 until picture.width).filter { x -> (0 until picture.height).any { y -> picture.getPixel(x, y) == 0xFFFF0000.toInt() } }
        assertTrue("${red.minOrNull()} to ${red.maxOrNull()}", red.isNotEmpty() && red.last() - red.first() > 140)
    }

    /** Two rows, whose swipe actions are Pin, and Delete and Flag. */
    private fun showSwipedRows(allowsFullSwipe: Boolean): RecordingBridge {
        fun row(at: Int, name: String) = arrayOf(
            """{ "op": "create", "handle": ${at + 2}, "widget": { "kind": "swipeActions", "subtitle": "trailing", "isOn": $allowsFullSwipe } }""",
            """{ "op": "create", "handle": ${at + 3}, "widget": { "kind": "swipeActions", "subtitle": "leading", "isOn": $allowsFullSwipe } }""",
            """{ "op": "create", "handle": ${at + 4}, "widget": { "kind": "text", "text": "$name" } }""",
            """{ "op": "create", "handle": ${at + 5}, "widget": { "kind": "button", "title": "Pin" } }""",
            """{ "op": "create", "handle": ${at + 7}, "widget": { "kind": "button", "title": "Delete", "buttonRole": "destructive" } }""",
            """{ "op": "create", "handle": ${at + 8}, "widget": { "kind": "button", "title": "Flag" } }""",
            """{ "op": "setChildren", "handle": ${at + 3}, "children": [${at + 4}, ${at + 5}] }""",
            """{ "op": "setChildren", "handle": ${at + 2}, "children": [${at + 3}, ${at + 7}, ${at + 8}] }""",
        )
        return show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300, "height": 500 } }""",
            *row(0, "Row"), *row(10, "Other"),
            """{ "op": "setChildren", "handle": 1, "children": [2, 12] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        ).second
    }

    private fun swipeRow(from: Float, to: Float, row: String = "Row") {
        // The rows are 300 wide in the middle of the window. A row's text may have left it.
        val text = composeRule.onNodeWithText(row).fetchSemanticsNode()
        val y = text.positionInRoot.y + text.size.height / 2
        composeRule.onRoot().performTouchInput {
            val left = (width - 300) / 2
            swipe(Offset(left + from, y), Offset(left + to, y), 600)
        }
        composeRule.waitForIdle()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aRowCanBeSwipedToBothSides() {
        val bridge = showSwipedRows(allowsFullSwipe = true)
        composeRule.onNodeWithText("Delete").assertDoesNotExist()
        swipeRow(5f, 290f)
        swipeRow(290f, 5f)
        assertEquals(listOf(5L, 7L), bridge.clicks)
        composeRule.onNodeWithText("Delete").assertDoesNotExist()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aSwipeOnlyShowsTheActionsOfARowThatAllowsNoFullSwipe() {
        val bridge = showSwipedRows(allowsFullSwipe = false)
        swipeRow(290f, 5f)
        assertEquals(emptyList<Long>(), bridge.clicks)
        val left = composeRule.onNodeWithText("Delete").assertIsDisplayed().getUnclippedBoundsInRoot().left
        assertTrue("the row makes room for them", composeRule.onNodeWithText("Row").getUnclippedBoundsInRoot().left < 0.dp && left > 0.dp)
        composeRule.onNodeWithText("Flag").performClick()
        composeRule.waitForIdle()
        assertEquals("the second can be reached", listOf(8L), bridge.clicks)
        composeRule.onNodeWithText("Flag").assertDoesNotExist()
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun aShortSwipeShowsTheActions() {
        val bridge = showSwipedRows(allowsFullSwipe = true)
        swipeRow(200f, 90f)
        composeRule.onNodeWithText("Delete").assertIsDisplayed()
        swipeRow(200f, 90f, row = "Other")
        composeRule.onNodeWithText("Delete").assertIsDisplayed() // Only one: the first has shut.
        swipeRow(90f, 200f, row = "Other")
        composeRule.onNodeWithText("Delete").assertDoesNotExist()
        assertEquals(emptyList<Long>(), bridge.clicks)
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun aWideBlurOfASmallerPictureLooksTheSame() {
        fun picture(draw: (android.graphics.Canvas) -> Unit) =
            android.graphics.Bitmap.createBitmap(601, 401, android.graphics.Bitmap.Config.ARGB_8888).also { draw(android.graphics.Canvas(it)) }
        val paint = android.graphics.Paint().apply { color = android.graphics.Color.RED }
        val drawn = picture {
            for (x in 150 until 300 step 9) it.drawRect(x.toFloat(), 150f, x + 2f, 250f, paint) // like letters
            it.drawRect(350f, 150f, 450f, 250f, paint)
        }
        for (radius in listOf(12f, 25f, 45f, 90f)) {
            val whole = picture {
                val at = IntArray(2)
                val blur = android.graphics.Paint().apply { maskFilter = android.graphics.BlurMaskFilter(radius, android.graphics.BlurMaskFilter.Blur.NORMAL) }
                it.drawBitmap(drawn.extractAlpha(blur, at), at[0].toFloat(), at[1].toFloat(), android.graphics.Paint())
            }
            val small = picture { it.drawBlurred(drawn, radius * 0.57735 + 0.5, android.graphics.Color.BLACK) }
            var most = 0
            for (y in 0 until 401) for (x in 0 until 601) most = maxOf(most, kotlin.math.abs((whole.getPixel(x, y) ushr 24) - (small.getPixel(x, y) ushr 24)))
            assertTrue("radius $radius: $most of 255 apart", most <= 8)
        }
        val colored = picture {
            it.drawBitmap(drawn, 0f, 0f, null)
            it.drawRect(250f, 200f, 400f, 300f, android.graphics.Paint().apply { color = 0x800000FF.toInt() })
        }
        for (deviation in listOf(14.0, 26.0, 52.0)) {
            val whole = blurred(colored, deviation, widest = 1000.0)
            val small = blurred(colored, deviation)
            var most = 0
            for (y in 0 until 401) for (x in 0 until 601) for (shift in listOf(0, 8, 16, 24)) {
                val one = whole.getPixel(x, y)
                val other = small.getPixel(x, y)
                // As much as it shows: a color that is nearly clear isn't exact.
                fun shown(color: Int) = ((color ushr shift) and 255) * (if (shift == 24) 255 else color ushr 24) / 255
                most = maxOf(most, kotlin.math.abs(shown(one) - shown(other)))
            }
            assertTrue("deviation $deviation: $most of 255 apart", most <= 10)
        }
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun anInverseShadowIsOfWhatIsAround() {
        show()
        val activity = TepPictures.activity!!.get()!!
        /** The colors in the box, where its shadow isn't; in both; in the shadow alone; and far from them. */
        fun colors(isAbove: Boolean, isAlone: Boolean): List<Int> {
            val store = TepStore()
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                    { "op": "create", "handle": 1, "widget": { "kind": "canvas", "width": 100, "height": 100, "canvasCommands": [
                        { "layer": { "_0": { "effects": [ { "shadow": { "_0": {
                            "color": { "red": 1, "green": 0, "blue": 0, "opacity": 1 }, "radius": 0, "x": 10, "y": 0,
                            "isAbove": $isAbove, "isAlone": $isAlone, "isInverse": true } } } ] } } },
                        { "fill": { "path": [ { "roundedRect": { "_0": { "origin": { "x": 30, "y": 30 }, "size": { "width": 40, "height": 40 } }, "cornerRadius": 0 } } ],
                            "color": { "red": 0, "green": 0, "blue": 1, "opacity": 1 } } },
                        { "endLayer": {} } ] } },
                    { "op": "setRoot", "handle": 1 } ] }""",
            )
            val picture = composeRule.runOnIdle { TepPictures.draw(activity, store, RecordingBridge(), -1.0, -1.0, 1.0) }!!
            return listOf(35, 55, 75, 95).map { picture.getPixel(it, 50) }
        }
        val red = android.graphics.Color.RED
        val blue = android.graphics.Color.BLUE
        assertEquals(listOf(red, blue, 0, red), colors(isAbove = true, isAlone = false))
        assertEquals(listOf(blue, blue, 0, red), colors(isAbove = false, isAlone = false))
        assertEquals(listOf(red, 0, 0, red), colors(isAbove = true, isAlone = true))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w800dp-h1280dp-mdpi")
    fun anOverlayThatFillsLeavesARowItsFixedHeight() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 0 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "vStack", "spacing": 2, "width": 559 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "height": 20 } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "zStack", "stackSizedBy": "first" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "color", "width": 559, "height": 559, "accessibilityIdentifier": "square" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "group", "fillMaxWidth": true, "fillMaxHeight": true } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "color", "height": 20 } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "text", "text": "Bar" } }""",
            """{ "op": "create", "handle": 9, "widget": { "kind": "scrollView", "scrollAxes": "vertical" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5, 6] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4, 7] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 8, 9] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val square = composeRule.onNodeWithTag("square").getUnclippedBoundsInRoot()
        assertEquals("$square", 22f, square.top.value, 1f)
        assertEquals(603f, composeRule.onNodeWithText("Bar").getUnclippedBoundsInRoot().top.value, 1f)
    }

    @Test
    fun aRowOfFixedHeightCountsTheFramesInItsCards() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300, "height": 500 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "fixedSizeVertical": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "vStack", "fillMaxWidth": true, "fillMaxHeight": true } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "zStack", "alignment": "center_center" } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "shape", "shapeKind": "circle", "width": 40, "height": 40 } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "text", "text": "i" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "color", "height": 30, "accessibilityIdentifier": "last" } }""",
            """{ "op": "setChildren", "handle": 4, "children": [5, 6] }""",
            """{ "op": "setChildren", "handle": 3, "children": [4, 7] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val last = composeRule.onNodeWithTag("last").getUnclippedBoundsInRoot()
        assertEquals("what is below the circle has its height", 30f, (last.bottom - last.top).value, 1f)
    }

    @Test
    fun buttonsInARowOfFixedHeightAreAsTallAsTheTallest() {
        fun label(handle: Int, tag: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "vStack", "fillMaxWidth": true, "fillMaxHeight": true, "accessibilityIdentifier": "$tag" } }"""
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "width": 300, "height": 500 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "hStack", "spacing": 6, "fixedSizeVertical": true } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "buttonStyle": "plain" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "button", "buttonStyle": "plain" } }""",
            label(5, "low"), label(6, "tall"),
            """{ "op": "create", "handle": 7, "widget": { "kind": "color", "height": 40 } }""",
            """{ "op": "create", "handle": 8, "widget": { "kind": "color", "height": 90 } }""",
            """{ "op": "setChildren", "handle": 5, "children": [7] }""",
            """{ "op": "setChildren", "handle": 6, "children": [8] }""",
            """{ "op": "setChildren", "handle": 3, "children": [5] }""",
            """{ "op": "setChildren", "handle": 4, "children": [6] }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun height(tag: String) = composeRule.onNodeWithTag(tag, useUnmergedTree = true).getUnclippedBoundsInRoot().run { (bottom - top).value }
        assertEquals("the tall one has its own height", 90f, height("tall"), 1f)
        assertEquals("the low one has the same", 90f, height("low"), 1f)
    }

    @OptIn(androidx.compose.ui.test.ExperimentalTestApi::class)
    @Test
    fun aRightClickOpensTheMenuAndPressesNothing() {
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
              { "op": "create", "handle": 2, "widget": { "kind": "contextMenu" } },
              { "op": "create", "handle": 3, "widget": { "kind": "group", "gestureKind": "tap", "doubleValue": 1 } },
              { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Row" } },
              { "op": "create", "handle": 5, "widget": { "kind": "button", "title": "Delete" } },
              { "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Alone" } },
              { "op": "setChildren", "handle": 3, "children": [4] },
              { "op": "setChildren", "handle": 2, "children": [3, 5] },
              { "op": "setChildren", "handle": 1, "children": [2, 6] },
              { "op": "setRoot", "handle": 1 }
            ] }""",
        )
        val bridge = RecordingBridge()
        composeRule.setContent { TepComposeHost(store, bridge) }
        composeRule.onNodeWithText("Alone").performMouseInput { rightClick() }
        composeRule.onNodeWithText("Row").performMouseInput { click() }
        composeRule.waitForIdle()
        assertEquals(listOf(3L), bridge.clicks)
        composeRule.onNodeWithText("Delete").assertDoesNotExist()
        composeRule.onNodeWithText("Row").performMouseInput { rightClick() }
        composeRule.onNodeWithText("Delete").assertExists()
        assertEquals(listOf(3L), bridge.clicks)
    }


    @Test
    fun aFieldKeepsItsFocusWhenAListComesBesideIt() {
        val shown = mutableStateOf(TepStore())
        composeRule.setContent { key(shown.value) { TepComposeHost(shown.value, RecordingBridge()) } }
        for (outer in listOf("vStack", "hStack")) {
            val store = TepStore()
            store.applyMutationBatchJson(
                """{ "mutations": [
                  { "op": "create", "handle": 1, "widget": { "kind": "$outer" } },
                  { "op": "create", "handle": 2, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 3, "widget": { "kind": "textField", "text": "abc" } },
                  { "op": "create", "handle": 4, "widget": { "kind": "list" } },
                  { "op": "create", "handle": 6, "widget": { "kind": "textField", "text": "first" } },
                  { "op": "create", "handle": 5, "widget": { "kind": "text", "text": "hit" } },
                  { "op": "setChildren", "handle": 4, "children": [5] },
                  { "op": "setChildren", "handle": 2, "children": [3] },
                  { "op": "setChildren", "handle": 1, "children": [6, 2] },
                  { "op": "setRoot", "handle": 1 }
                ] }""",
            )
            shown.value = store
            composeRule.onNodeWithText("abc").performClick()
            composeRule.onNodeWithText("abc").assertIsFocused()
            composeRule.runOnUiThread {
                store.applyMutationBatchJson("""{ "mutations": [{ "op": "setChildren", "handle": 2, "children": [3, 4] }] }""")
            }
            composeRule.onNodeWithText("hit").assertExists()
            composeRule.onNodeWithText("abc").assertIsFocused()
        }
    }


    @Test
    fun aFieldWithoutFocusStateKeepsItsFocusAndSubmits() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "textField", "text": "abc" } }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("abc").performClick()
        composeRule.waitForIdle()
        composeRule.onNodeWithText("abc").assertIsFocused()
        composeRule.onNodeWithText("abc").performImeAction()
        assertEquals(1, bridge.clicks.size)
    }


    class NamedFiles : android.content.ContentProvider() {
        override fun onCreate() = true
        override fun getType(uri: android.net.Uri) = "text/plain"
        override fun insert(uri: android.net.Uri, values: android.content.ContentValues?) = null
        override fun delete(uri: android.net.Uri, selection: String?, args: Array<String>?) = 0
        override fun update(uri: android.net.Uri, values: android.content.ContentValues?, selection: String?, args: Array<String>?) = 0
        override fun query(uri: android.net.Uri, columns: Array<String>?, selection: String?, args: Array<String>?, order: String?) =
            android.database.MatrixCursor(arrayOf("_display_name")).apply { addRow(arrayOf(uri.getQueryParameter("name"))) }
    }

    /** Android can leave out the move to the place where the finger is lifted. */
    @Test
    fun aDropGoesToTheViewUnderItAndNotToTheOneOfTheLastMove() {
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack", "spacing": 100 } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "color", "width": 100, "height": 100, "acceptsDrop": true, "accessibilityIdentifier": "upper" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "color", "width": 100, "height": 100, "acceptsDrop": true, "accessibilityIdentifier": "lower" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        val upper = composeRule.onNodeWithTag("upper").fetchSemanticsNode().boundsInRoot.center
        val lower = composeRule.onNodeWithTag("lower").fetchSemanticsNode().boundsInRoot.center
        val between = (upper + lower) / 2f
        val view = (composeRule.onRoot().fetchSemanticsNode().root as androidx.compose.ui.platform.ViewRootForTest).view
        val clip = android.content.ClipData.newPlainText("", "new")
        fun send(action: Int, at: androidx.compose.ui.geometry.Offset) {
            val obtain = android.view.DragEvent::class.java.declaredMethods.filter { it.name == "obtain" }.maxBy { it.parameterCount }
            obtain.isAccessible = true
            val floats = ArrayDeque(listOf(at.x, at.y))
            val ints = ArrayDeque(listOf(action))
            val values = obtain.parameterTypes.map { type ->
                when (type) {
                    Int::class.java -> ints.removeFirstOrNull() ?: 0
                    Float::class.java -> floats.removeFirstOrNull() ?: 0f
                    Boolean::class.java -> false
                    android.content.ClipDescription::class.java -> clip.description
                    android.content.ClipData::class.java -> clip
                    else -> null
                }
            }
            view.dispatchDragEvent(obtain.invoke(null, *values.toTypedArray()) as android.view.DragEvent)
        }
        fun drop(lastMove: androidx.compose.ui.geometry.Offset, end: androidx.compose.ui.geometry.Offset): List<Long> {
            bridge.drops.clear()
            composeRule.runOnIdle {
                send(android.view.DragEvent.ACTION_DRAG_STARTED, upper)
                send(android.view.DragEvent.ACTION_DRAG_ENTERED, upper)
                send(android.view.DragEvent.ACTION_DRAG_LOCATION, lastMove)
                send(android.view.DragEvent.ACTION_DROP, end)
                send(android.view.DragEvent.ACTION_DRAG_ENDED, end)
            }
            return bridge.drops.map { it.first }
        }
        assertEquals(listOf(3L), drop(lastMove = lower, end = lower))
        assertEquals("from between them", listOf(3L), drop(lastMove = between, end = lower))
        assertEquals("from the other one", listOf(3L), drop(lastMove = upper, end = lower))
        assertEquals("on none", emptyList<Long>(), drop(lastMove = upper, end = between))
        assertEquals(listOf(2L), drop(lastMove = upper, end = upper))
    }

    @Test
    fun aDroppedFileKeepsItsNameAndStaysInItsFolder() {
        val context = androidx.test.core.app.ApplicationProvider.getApplicationContext<android.content.Context>()
        org.robolectric.Robolectric.setupContentProvider(NamedFiles::class.java, "names")
        fun copy(name: String): java.io.File {
            val uri = android.net.Uri.parse("content://names/1").buildUpon().appendQueryParameter("name", name).build()
            org.robolectric.Shadows.shadowOf(context.contentResolver).registerInputStream(uri, "in it".byteInputStream())
            return java.io.File(android.net.Uri.parse(copyContentUriToCache(context, uri)!!).path!!)
        }
        val drops = java.io.File(context.cacheDir, "tepui-drops")
        val files = listOf("two words #1 é.txt", "two words #1 é.txt", "../../out.txt", "..").map(::copy)
        assertEquals(listOf("two words #1 é.txt", "two words #1 é.txt", ".._.._out.txt", "drop"), files.map { it.name })
        assertEquals("each has a folder of its own", 4, files.map { it.parentFile }.toSet().size)
        assertTrue(files.all { it.parentFile!!.parentFile == drops && it.readText() == "in it" })
    }

    @Test
    @Config(sdk = [34], qualifiers = "w400dp-h800dp-mdpi")
    fun shortContentIsInTheMiddleOfASheet() {
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } },
              { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "page" } },
              { "op": "create", "handle": 3, "widget": { "kind": "text", "text": "in the sheet" } },
              { "op": "setChildren", "handle": 1, "children": [2, 3] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = RecordingBridge()) } }
        composeRule.waitForIdle()
        val text = composeRule.onNodeWithText("in the sheet").getUnclippedBoundsInRoot()
        assertEquals(200f, (text.left.value + text.right.value) / 2, 1f)
    }

    @Test
    fun predictiveBackCancelsWithoutPoppingAndCommitsWhenCompleted() {
        val bridge = RecordingBridge()
        val store = TepStore()
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "navigationStack", "canGoBack": true } },
              { "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Detail" } },
              { "op": "setChildren", "handle": 1, "children": [2] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        var dispatcher: androidx.activity.OnBackPressedDispatcher? = null
        composeRule.setContent {
            dispatcher = androidx.activity.compose.LocalOnBackPressedDispatcherOwner.current?.onBackPressedDispatcher
            MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) }
        }
        composeRule.waitForIdle()
        val start = androidx.activity.BackEventCompat(0f, 100f, 0f, androidx.activity.BackEventCompat.EDGE_LEFT)
        val mid = androidx.activity.BackEventCompat(60f, 100f, 0.5f, androidx.activity.BackEventCompat.EDGE_LEFT)
        composeRule.runOnUiThread {
            dispatcher!!.dispatchOnBackStarted(start)
            dispatcher!!.dispatchOnBackProgressed(mid)
            dispatcher!!.dispatchOnBackCancelled()
        }
        composeRule.waitForIdle()
        assertEquals(emptyList<Long>(), bridge.clicks)
        composeRule.runOnUiThread {
            dispatcher!!.dispatchOnBackStarted(start)
            dispatcher!!.dispatchOnBackProgressed(mid)
            dispatcher!!.onBackPressed()
        }
        composeRule.waitForIdle()
        assertEquals(listOf(1L), bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun visitedTabPagesStayComposedAndInactiveTabsAreIsolated() {
        val composed = mutableMapOf<String, Int>()
        val disposed = mutableMapOf<String, Int>()
        val typeName = "TestTabCacheProbe"
        TepNativeViewRegistry.register(typeName) { node, _, _ ->
            val id = node.nativeViewData["id"] ?: ""
            androidx.compose.runtime.DisposableEffect(id) {
                composed[id] = (composed[id] ?: 0) + 1
                onDispose { disposed[id] = (disposed[id] ?: 0) + 1 }
            }
            androidx.compose.material3.Text("Probe $id")
        }
        try {
            val bridge = RecordingBridge()
            val store = TepStore()
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["First", "Second"], "selectedIndex": 0 } },
                  { "op": "create", "handle": 10, "widget": { "kind": "navigationStack", "canGoBack": true } },
                  { "op": "create", "handle": 11, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 12, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "tab0" } } },
                  { "op": "create", "handle": 13, "widget": { "kind": "button", "title": "Action Zero", "accessibilityIdentifier": "tabAction" } },
                  { "op": "setChildren", "handle": 11, "children": [12, 13] },
                  { "op": "setChildren", "handle": 10, "children": [11] },
                  { "op": "create", "handle": 20, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 21, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "tab1" } } },
                  { "op": "create", "handle": 22, "widget": { "kind": "button", "title": "Action One", "accessibilityIdentifier": "tabAction" } },
                  { "op": "setChildren", "handle": 20, "children": [21, 22] },
                  { "op": "setChildren", "handle": 1, "children": [10] },
                  { "op": "setRoot", "handle": 1 } ] }""",
            )
            var dispatcher: androidx.activity.OnBackPressedDispatcher? = null
            composeRule.setContent {
                dispatcher = androidx.activity.compose.LocalOnBackPressedDispatcherOwner.current?.onBackPressedDispatcher
                MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) }
            }
            composeRule.waitForIdle()

            assertEquals(1, composed["tab0"])
            assertEquals(null, disposed["tab0"])
            composeRule.onNodeWithText("Probe tab0").assertIsDisplayed()
            composeRule.onNodeWithTag("tabAction").performClick()
            assertEquals(listOf(13L), bridge.clicks)

            // Switch to tab 1: tab 0 stays composed (NOT disposed), invisible to semantics/clicks/back
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["First", "Second"], "selectedIndex": 1 } },
                  { "op": "setChildren", "handle": 1, "children": [20] } ] }""",
            )
            composeRule.waitForIdle()

            assertEquals(1, composed["tab0"])
            assertEquals(null, disposed["tab0"])
            assertEquals(1, composed["tab1"])
            composeRule.onNodeWithText("Probe tab1").assertIsDisplayed()
            composeRule.onNodeWithText("Probe tab0").assertDoesNotExist()
            composeRule.onNodeWithText("Action Zero").assertDoesNotExist()

            // Clicking the shared tag hits ONLY active tab 1's button
            bridge.clicks.clear()
            composeRule.onNodeWithTag("tabAction").performClick()
            assertEquals(listOf(22L), bridge.clicks)

            // Pressing Back while on tab 1 must NOT invoke inactive tab 0's NavigationStack back handler
            bridge.clicks.clear()
            composeRule.runOnUiThread { dispatcher!!.onBackPressed() }
            composeRule.waitForIdle()
            assertEquals(emptyList<Long>(), bridge.clicks)

            // Warm return to tab 0: zero recomposition/recreation of tab 0, tab 1 stays composed
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["First", "Second"], "selectedIndex": 0 } },
                  { "op": "setChildren", "handle": 1, "children": [10] } ] }""",
            )
            composeRule.waitForIdle()

            assertEquals(1, composed["tab0"])
            assertEquals(null, disposed["tab0"])
            assertEquals(1, composed["tab1"])
            assertEquals(null, disposed["tab1"])
            composeRule.onNodeWithText("Probe tab0").assertIsDisplayed()
            composeRule.onNodeWithText("Probe tab1").assertDoesNotExist()

            // Back handler works again now that tab 0 is active
            composeRule.runOnUiThread { dispatcher!!.onBackPressed() }
            composeRule.waitForIdle()
            assertEquals(listOf(10L), bridge.clicks)

            // Destroying tab 1 (dynamic tab removal) disposes tab 1's composition immediately
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "destroy", "handle": 22 },
                  { "op": "destroy", "handle": 21 },
                  { "op": "destroy", "handle": 20 } ] }""",
            )
            composeRule.waitForIdle()
            assertEquals(1, disposed["tab1"])
            assertFalse(store.nodes.contains(20L))
        } finally {
            TepNativeViewRegistry.unregister(typeName)
        }
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun tabSwitchesDoNotRecomposeTabBodyContentOrSiblingNavigationPages() {
        val recompositions = mutableMapOf<String, Int>()
        val typeName = "TestTabRecomposeCounter"
        TepNativeViewRegistry.register(typeName) { node, _, _ ->
            val id = node.nativeViewData["id"] ?: ""
            recompositions[id] = (recompositions[id] ?: 0) + 1
            androidx.compose.material3.Text("Body $id")
        }
        try {
            val bridge = RecordingBridge()
            val store = TepStore()
            // Each tab has a NavigationStack (which hosts a PredictiveBackHandler) AND a non-presented
            // alert AND a sibling nativeHost probe inside the tab body.
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0 } },
                  { "op": "create", "handle": 10, "widget": { "kind": "navigationStack", "canGoBack": true } },
                  { "op": "create", "handle": 11, "widget": { "kind": "alert", "isPresented": false, "alertTitle": "Hidden Alert" } },
                  { "op": "create", "handle": 12, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 13, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "tab0" } } },
                  { "op": "setChildren", "handle": 12, "children": [13] },
                  { "op": "setChildren", "handle": 11, "children": [12] },
                  { "op": "setChildren", "handle": 10, "children": [11] },
                  { "op": "create", "handle": 20, "widget": { "kind": "navigationStack", "canGoBack": false } },
                  { "op": "create", "handle": 21, "widget": { "kind": "sheet", "isPresented": false } },
                  { "op": "create", "handle": 22, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 23, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "tab1" } } },
                  { "op": "setChildren", "handle": 22, "children": [23] },
                  { "op": "setChildren", "handle": 21, "children": [22] },
                  { "op": "setChildren", "handle": 20, "children": [21] },
                  { "op": "setChildren", "handle": 1, "children": [10] },
                  { "op": "setRoot", "handle": 1 } ] }""",
            )
            composeRule.setContent {
                MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) }
            }
            composeRule.waitForIdle()

            val initialTab0 = recompositions["tab0"] ?: 0
            assertTrue("Expected tab0 composed once initially, got $initialTab0", initialTab0 == 1)

            // Cold visit to tab 1: tab 0 goes inactive and MUST NOT recompose its body
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 1 } },
                  { "op": "setChildren", "handle": 1, "children": [20] } ] }""",
            )
            composeRule.waitForIdle()

            assertEquals("Outgoing tab 0 body must not recompose when deactivated", initialTab0, recompositions["tab0"])
            val initialTab1 = recompositions["tab1"] ?: 0
            assertTrue("Expected tab1 composed once on first visit, got $initialTab1", initialTab1 == 1)

            // Warm return to tab 0: NEITHER outgoing tab 1 NOR incoming tab 0 body may recompose
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0 } },
                  { "op": "setChildren", "handle": 1, "children": [10] } ] }""",
            )
            composeRule.waitForIdle()

            assertEquals("Incoming warm tab 0 body must not recompose on return", initialTab0, recompositions["tab0"])
            assertEquals("Outgoing tab 1 body must not recompose when deactivated", initialTab1, recompositions["tab1"])

            // Warm return back to tab 1: still ZERO recompositions in both tab bodies
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 1 } },
                  { "op": "setChildren", "handle": 1, "children": [20] } ] }""",
            )
            composeRule.waitForIdle()

            assertEquals("Tab 0 body must remain at 1 composition across repeated warm switches", initialTab0, recompositions["tab0"])
            assertEquals("Tab 1 body must remain at 1 composition across repeated warm switches", initialTab1, recompositions["tab1"])
            composeRule.onNodeWithText("Body tab1").assertIsDisplayed()
            composeRule.onNodeWithText("Body tab0").assertDoesNotExist()
        } finally {
            TepNativeViewRegistry.unregister(typeName)
        }
    }


    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE) // with real fonts
    fun linesAreFurtherApartThanUsualWithLineSpacing() {
        fun text(handle: Int, more: String) =
            """{ "op": "create", "handle": $handle, "widget": { "kind": "text", "text": "A\\nB\\nC", "accessibilityIdentifier": "t$handle"$more } }"""
        val body = """, "fontTextStyle": "body", "fontSize": 14"""
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            text(2, body), text(3, """$body, "lineSpacing": 2"""), text(4, """$body, "lineSpacing": -2"""),
            text(5, """, "fontSize": 30"""), text(6, """, "fontSize": 30, "lineSpacing": 2"""),
            """{ "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5, 6] }""", """{ "op": "setRoot", "handle": 1 }""",
        )
        val heights = (2..6).associateWith { composeRule.onNodeWithTag("t$it").fetchSemanticsNode().size.height }
        assertTrue("$heights", heights[3]!! > heights[2]!! && heights[4]!! < heights[2]!! && heights[6]!! > heights[5]!!)
    }

    @Test
    fun aPopoverStaysOneInANarrowWindowIfItsContentSaysSo() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "popover", "isPresented": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Page" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Inside", "keepsPopover": true } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""", """{ "op": "setRoot", "handle": 1 }""",
        )
        val inPopup = androidx.compose.ui.test.hasAnyAncestor(androidx.compose.ui.test.isPopup())
        composeRule.onNode(androidx.compose.ui.test.hasText("Inside").and(inPopup)).assertExists()
    }

    @Test
    fun smallCapitalsAreFeaturesOfTheFont() {
        assertEquals(null, tepFontFeatures(false, null))
        assertEquals("tnum, smcp, c2sc", tepFontFeatures(true, "all-small-caps"))
        assertEquals("c2sc", tepFontFeatures(false, "unicase"))
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun layoutAnimationToggleAndInactiveTabBarHiderDoNotRecomposeVStacksOrTabBodies() {
        val recompositions = mutableMapOf<String, Int>()
        val typeName = "TestAnimAndHiderProbe"
        TepNativeViewRegistry.register(typeName) { node, _, _ ->
            val id = node.nativeViewData["id"] ?: ""
            recompositions[id] = (recompositions[id] ?: 0) + 1
            androidx.compose.material3.Text("Probe $id")
        }
        try {
            val bridge = RecordingBridge()
            val store = TepStore()
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0 } },
                  { "op": "create", "handle": 10, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 11, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "tab0" } } },
                  { "op": "setChildren", "handle": 10, "children": [11] },
                  { "op": "create", "handle": 20, "widget": { "kind": "vStack" } },
                  { "op": "create", "handle": 21, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "tab1" }, "hidesTabBar": true } },
                  { "op": "setChildren", "handle": 20, "children": [21] },
                  { "op": "setChildren", "handle": 1, "children": [10] },
                  { "op": "setRoot", "handle": 1 } ] }""",
            )
            composeRule.setContent {
                MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = bridge) }
            }
            composeRule.waitForIdle()
            assertEquals(1, recompositions["tab0"])

            // Trigger an animated batch on an unrelated node, then clear layoutAnimationName
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "animationName": "easeInOut(0.25)", "mutations": [
                  { "op": "create", "handle": 99, "widget": { "kind": "text", "text": "Unrelated" } } ] }""",
            )
            composeRule.waitForIdle()
            assertEquals("Starting layout animation must not recompose cached VStack tab bodies", 1, recompositions["tab0"])

            // Switch to tab 1 (which has hidesTabBar) and back to tab 0
            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 1 } },
                  { "op": "setChildren", "handle": 1, "children": [20] } ] }""",
            )
            composeRule.waitForIdle()
            assertEquals(1, recompositions["tab0"])
            assertEquals(1, recompositions["tab1"])

            store.applyMutationBatchJson(
                """{ "abiVersion": 1, "mutations": [
                  { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["One", "Two"], "selectedIndex": 0 } },
                  { "op": "setChildren", "handle": 1, "children": [10] } ] }""",
            )
            composeRule.waitForIdle()
            assertEquals(1, recompositions["tab0"])
            assertEquals(1, recompositions["tab1"])
        } finally {
            TepNativeViewRegistry.unregister(typeName)
        }
    }

    @Test
    fun aStackGrowsStepByStepInAnAnimatedUpdateAndAtOnceInOthers() {
        val store = TepStore()
        fun child(op: String, height: Int) =
            """{ "op": "$op", "handle": 3, "widget": { "kind": "color", "fillColor": { "r": 1, "g": 0, "b": 0, "a": 1 }, "width": 100, "height": $height } }"""
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 1, "widget": { "kind": "vStack" } },
              { "op": "create", "handle": 2, "widget": { "kind": "vStack" } }, ${child("create", 50)},
              { "op": "create", "handle": 4, "widget": { "kind": "text", "text": "Below" } },
              { "op": "setChildren", "handle": 2, "children": [3] }, { "op": "setChildren", "handle": 1, "children": [2, 4] },
              { "op": "setRoot", "handle": 1 } ] }""",
        )
        composeRule.setContent { MaterialTheme(colorScheme = lightColorScheme()) { TepComposeHost(store = store, bridge = RecordingBridge()) } }
        composeRule.waitForIdle()
        fun below() = composeRule.onNodeWithText("Below").fetchSemanticsNode().boundsInRoot.top
        val start = below()
        composeRule.mainClock.autoAdvance = false
        fun change(height: Int, animation: String): List<Float> {
            val before = below()
            composeRule.runOnUiThread {
                store.applyMutationBatchJson("""{ "abiVersion": 1$animation, "mutations": [ ${child("update", height)} ] }""")
            }
            androidx.compose.runtime.snapshots.Snapshot.sendApplyNotifications()
            return List(40) { composeRule.mainClock.advanceTimeByFrame(); below() - before }
        }
        val steps = change(250, """, "animationName": "easeInOut(0.4)" """)
        val whole = steps.last()
        assertTrue("$steps", whole > 150 && steps.zipWithNext().all { (a, b) -> b >= a } && steps.count { it > 0 && it < whole } > 8)
        composeRule.mainClock.advanceTimeBy(1000)
        Thread.sleep(450) // the animation's end is told by the clock of the system
        val jump = change(50, "")
        assertTrue("$jump", jump.drop(2).all { it == jump.last() } && below() == start)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w800dp-h800dp-mdpi")
    fun alertDialogRendersSymbolAndCustomBitmapDialogIcons() {
        // 1x1 red PNG
        val redPngBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "alert", "isPresented": true, "alertTitle": "Warn", "alertMessage": "Check icon", "materialIcon": "warning" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "OK" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Warn").assertIsDisplayed()
        composeRule.onNodeWithText("Check icon").assertIsDisplayed()
        assertEquals("warning", store.nodes[1L]?.materialIcon)

        // Replace symbol icon with a non-symbol custom bitmap Image child + suppression toggle.
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "update", "handle": 1, "widget": { "kind": "alert", "isPresented": true, "alertTitle": "Custom Icon", "alertMessage": "Bitmap icon" } },
              { "op": "create", "handle": 4, "widget": { "kind": "image", "imageDataBase64": "$redPngBase64", "accessibilityIdentifier": "customDialogIcon", "width": 48, "height": 48 } },
              { "op": "create", "handle": 5, "widget": { "kind": "toggle", "title": "Don't ask again", "isOn": false } },
              { "op": "setChildren", "handle": 1, "children": [2, 3, 4, 5] }
            ] }""",
        )
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Custom Icon").assertIsDisplayed()
        composeRule.onNodeWithText("Don't ask again").assertIsDisplayed()
        // The custom image appears once in the AlertDialog icon slot (not duplicated in controls).
        assertEquals(1, composeRule.onAllNodes(hasTestTag("customDialogIcon"), useUnmergedTree = true).fetchSemanticsNodes().size)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w1000dp-h800dp-mdpi")
    fun sheetWithConfirmsDismissalFlagDispatchesDismissAndStaysOpenUntilConfirmed() {
        val (store, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "sheet", "isPresented": true, "confirmsDismissal": true } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "Base" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "Unsaved Draft" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        assertTrue(store.nodes[1L]!!.bars.own.confirmsDismissal)
        composeRule.onNodeWithText("Unsaved Draft").assertIsDisplayed()

        // Escape sends a dismiss click on handle 1; while Swift keeps isPresented=true, the sheet stays open.
        composeRule.onNodeWithTag("tepui.sheet").performKeyInput { pressKey(Key.Escape) }
        composeRule.waitForIdle()
        assertTrue("Expected sheet dismiss click on Escape, got: ${bridge.clicks}", bridge.clicks.contains(1L))
        composeRule.onNodeWithText("Unsaved Draft").assertIsDisplayed()

        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [ { "op": "update", "handle": 1, "widget": { "kind": "sheet", "isPresented": true } } ] }""",
        )
        composeRule.waitForIdle()
        assertFalse(store.nodes[1L]!!.bars.own.confirmsDismissal)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w800dp-h800dp-mdpi")
    fun listRowWidgetReparentsBetweenListAndEditHStackAcrossEditModeToggle() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "list" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "button", "title": "Row A: 2" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Row A: 2").assertIsDisplayed()

        // Enter edit mode: reparent live row widget 2 into edit HStack 10 alongside Delete button 12.
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "create", "handle": 10, "widget": { "kind": "hStack", "spacing": 8 } },
              { "op": "create", "handle": 11, "widget": { "kind": "spacer" } },
              { "op": "create", "handle": 12, "widget": { "kind": "button", "title": "Delete", "buttonRole": "destructive" } },
              { "op": "setChildren", "handle": 10, "children": [2, 11, 12] },
              { "op": "setChildren", "handle": 1, "children": [10] }
            ] }""",
        )
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Row A: 2").assertIsDisplayed()
        composeRule.onNodeWithText("Delete").assertIsDisplayed()

        // Exit edit mode: detach row 2 from HStack 10, destroy edit chrome, and reattach row 2 directly to List 1.
        store.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
              { "op": "setChildren", "handle": 10, "children": [] },
              { "op": "destroy", "handle": 10 },
              { "op": "destroy", "handle": 11 },
              { "op": "destroy", "handle": 12 },
              { "op": "setChildren", "handle": 1, "children": [2] }
            ] }""",
        )
        composeRule.waitForIdle()
        composeRule.onNodeWithText("Row A: 2").assertIsDisplayed()
        composeRule.onNodeWithText("Delete").assertDoesNotExist()
    }

    @Test
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun theLinesOfATextAreAsHighAsItsOwnFontMakesThem() {
        show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "small", "fontSize": 9 } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "large\nsecond", "fontSize": 40 } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun height(text: String) = composeRule.onNodeWithText(text, substring = true).getUnclippedBoundsInRoot().let { (it.bottom - it.top).value }
        assertEquals(10.5f, height("small"), 1.5f)
        assertEquals(94f, height("large"), 3f)
    }

    @Test
    fun aViewKeepsTouchesFromWhatIsBehindItAndAnEmptyStackDoesNot() {
        val red = """{ "r": 1, "g": 0, "b": 0, "a": 1 }"""
        val (_, bridge) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "vStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "zStack" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "button", "title": "Covered" } }""",
            """{ "op": "create", "handle": 4, "widget": { "kind": "color", "fillColor": $red, "width": 200, "height": 100 } }""",
            """{ "op": "create", "handle": 5, "widget": { "kind": "zStack" } }""",
            """{ "op": "create", "handle": 6, "widget": { "kind": "button", "title": "Free" } }""",
            """{ "op": "create", "handle": 7, "widget": { "kind": "vStack", "width": 200, "height": 100 } }""",
            """{ "op": "setChildren", "handle": 2, "children": [3, 4] }""",
            """{ "op": "setChildren", "handle": 5, "children": [6, 7] }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 5] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        composeRule.onNodeWithText("Covered").performTouchInput { click() }
        composeRule.onNodeWithText("Free").performTouchInput { click() }
        composeRule.waitForIdle()
        assertEquals(listOf(6L), bridge.clicks)
    }

    @Test
    @Config(sdk = [34], qualifiers = "w360dp-h800dp-mdpi")
    fun switchingBetweenTabsWithPageTitleAndSideFlagsCausesZeroRecompositionsInLargeInactiveTabs() {
        val recompositions = mutableMapOf<String, Int>()
        val typeName = "TestFiveTabIsolationProbe"
        TepNativeViewRegistry.register(typeName) { node, _, _ ->
            val id = node.nativeViewData["id"] ?: ""
            recompositions[id] = (recompositions[id] ?: 0) + 1
            androidx.compose.material3.Text("Node $id")
        }
        try {
            val bridge = RecordingBridge()
            val store = TepStore()
            val mutations = mutableListOf<String>()
            mutations += """{ "op": "create", "handle": 1, "widget": { "kind": "tabView", "options": ["TabA", "TabB", "TabC", "TabD", "TabE"], "selectedIndex": 0 } }"""

            // Build 5 tabs: TabC (index 2) and TabD (index 3) have large 40-row VStack + NavigationStack subtrees
            // with probe nodes, minLines texts, and fixedFonts; TabA/TabB/TabE are lightweight.
            val tabRoots = listOf(100L, 200L, 300L, 400L, 500L)
            var nextHandle = 1000L
            for ((tabIdx, root) in tabRoots.withIndex()) {
                val stackHandle = root + 1
                mutations += """{ "op": "create", "handle": $root, "widget": { "kind": "navigationStack", "navigationTitle": "Title $tabIdx" } }"""
                mutations += """{ "op": "create", "handle": $stackHandle, "widget": { "kind": "vStack" } }"""
                val rowCount = if (tabIdx == 2 || tabIdx == 3) 40 else 2
                val children = mutableListOf<Long>()
                for (r in 0 until rowCount) {
                    val rowH = nextHandle++
                    val probeH = nextHandle++
                    val textH = nextHandle++
                    mutations += """{ "op": "create", "handle": $rowH, "widget": { "kind": "hStack" } }"""
                    mutations += """{ "op": "create", "handle": $probeH, "widget": { "kind": "nativeHost", "nativeViewType": "$typeName", "nativeViewData": { "id": "t${tabIdx}_r$r" } } }"""
                    mutations += """{ "op": "create", "handle": $textH, "widget": { "kind": "text", "text": "Row $tabIdx-$r", "minLines": 2, "fontSizeIsFixed": true } }"""
                    mutations += """{ "op": "setChildren", "handle": $rowH, "children": [$probeH, $textH] }"""
                    children += rowH
                }
                mutations += """{ "op": "setChildren", "handle": $stackHandle, "children": [${children.joinToString(",")}] }"""
                mutations += """{ "op": "setChildren", "handle": $root, "children": [$stackHandle] }"""
            }
            // Extra unrelated text node whose per-node side-table flags (minLines, fontSizeIsFixed) will be mutated
            mutations += """{ "op": "create", "handle": 9000, "widget": { "kind": "text", "text": "SideFlag" } }"""
            mutations += """{ "op": "setChildren", "handle": 1, "children": [${tabRoots[0]}] }"""
            mutations += """{ "op": "setRoot", "handle": 1 }"""
            mutations += """{ "op": "pageTitle", "text": "Title 0" }"""

            store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [${mutations.joinToString(",")}] }""")

            composeRule.setContent {
                val systemColors = androidx.compose.runtime.remember { lightColorScheme() }
                MaterialTheme(colorScheme = systemColors) {
                    TepComposeHost(store = store, bridge = bridge)
                }
            }
            composeRule.waitForIdle()

            // Visit all 5 tabs so all 5 are mounted in TepTabPages
            for (idx in 1..4) {
                store.applyMutationBatchJson(
                    """{ "abiVersion": 1, "mutations": [
                      { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["TabA", "TabB", "TabC", "TabD", "TabE"], "selectedIndex": $idx } },
                      { "op": "setChildren", "handle": 1, "children": [${tabRoots[idx]}] },
                      { "op": "pageTitle", "text": "Title $idx" } ] }""",
                )
                composeRule.waitForIdle()
            }
            // Snapshot recomposition counts after cold mount of all 5 tabs
            val baseline = recompositions.toMap()
            for (r in 0 until 40) {
                assertEquals(1, baseline["t2_r$r"])
                assertEquals(1, baseline["t3_r$r"])
            }

            // Switch repeatedly between TabA (0) and TabB (1) while also updating pageTitle, keepsScreenOn,
            // and per-node side-table flags (minLines, fontSizeIsFixed, preferredColorScheme) on an unrelated handle.
            for (step in 0 until 6) {
                val target = step % 2
                val minLines = if (step % 2 == 0) 3 else 1
                store.applyMutationBatchJson(
                    """{ "abiVersion": 1, "mutations": [
                      { "op": "update", "handle": 1, "widget": { "kind": "tabView", "options": ["TabA", "TabB", "TabC", "TabD", "TabE"], "selectedIndex": $target } },
                      { "op": "setChildren", "handle": 1, "children": [${tabRoots[target]}] },
                      { "op": "pageTitle", "text": "Title $target step $step" },
                      { "op": "keepScreenOn", "boolValue": ${step % 2 == 0} },
                      { "op": "update", "handle": 9000, "widget": { "kind": "text", "text": "SideFlag $step", "minLines": $minLines, "fontSizeIsFixed": ${step % 2 == 0} } } ] }""",
                )
                composeRule.waitForIdle()
            }

            // None of the rows is composed again, neither in the tabs that are switched between nor in the others.
            for (r in 0 until 40) {
                assertEquals("Inactive TabC row $r must not recompose", 1, recompositions["t2_r$r"])
                assertEquals("Inactive TabD row $r must not recompose", 1, recompositions["t3_r$r"])
            }
            for (r in 0 until 2) {
                assertEquals("TabA row $r must not recompose", 1, recompositions["t0_r$r"])
                assertEquals("TabB row $r must not recompose", 1, recompositions["t1_r$r"])
                assertEquals("Inactive TabE row $r must not recompose", 1, recompositions["t4_r$r"])
            }
        } finally {
            TepNativeViewRegistry.unregister(typeName)
        }
    }

    @Test
    @Config(sdk = [34], qualifiers = "ar-ldrtl-w360dp-h800dp-mdpi")
    @GraphicsMode(GraphicsMode.Mode.NATIVE)
    fun theDirectionIsThatOfTheAppsLanguageAndNotOfTheSystems() {
        val (store, _) = show(
            """{ "op": "create", "handle": 1, "widget": { "kind": "hStack" } }""",
            """{ "op": "create", "handle": 2, "widget": { "kind": "text", "text": "one" } }""",
            """{ "op": "create", "handle": 3, "widget": { "kind": "text", "text": "two" } }""",
            """{ "op": "setChildren", "handle": 1, "children": [2, 3] }""",
            """{ "op": "setRoot", "handle": 1 }""",
        )
        fun left(text: String) = composeRule.onNodeWithText(text).fetchSemanticsNode().boundsInRoot.left
        assertTrue(left("one") < left("two"))
        // And so is a picture of a view.
        val color = """"kind": "color", "width": 20, "height": 20, "fillColor""""
        val apart = TepStore()
        apart.applyMutationBatchJson(
            """{ "abiVersion": 1, "mutations": [
                { "op": "create", "handle": 1, "widget": { "kind": "hStack", "spacing": 0 } },
                { "op": "create", "handle": 2, "widget": { $color: { "r": 1, "g": 0, "b": 0, "a": 1 } } },
                { "op": "create", "handle": 3, "widget": { $color: { "r": 0, "g": 0, "b": 1, "a": 1 } } },
                { "op": "setChildren", "handle": 1, "children": [2, 3] }, { "op": "setRoot", "handle": 1 } ] }""",
        )
        val picture = composeRule.runOnIdle { TepPictures.draw(TepPictures.activity!!.get()!!, apart, RecordingBridge(), -1.0, -1.0, 1.0) }!!
        assertEquals(android.graphics.Color.RED, picture.getPixel(10, 10))
        store.applyMutationBatchJson("""{ "abiVersion": 1, "mutations": [ { "op": "rightToLeft" } ] }""")
        composeRule.waitForIdle()
        assertTrue(left("one") > left("two"))
    }
}

/** The app's own overflow menu. */
private const val DOTS = """"kind": "menu""""
