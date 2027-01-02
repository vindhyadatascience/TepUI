package dev.tepui.android

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.material3.ColorScheme
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.Snapshot
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.LayoutDirection
import org.json.JSONArray
import org.json.JSONObject

/**
 * Theme-aware wire color carrying both the light-theme RGBA fallback and an optional
 * `ColorValue.Semantic` token so Jetpack Compose resolves theme-dependent styles
 * against the active [MaterialTheme.colorScheme] in Light and Dark Mode.
 */
/** A part of a text with a style of its own; what is null is as in the rest of the text. */
data class TepTextRun(
    val text: String,
    val fontTextStyle: String? = null,
    val fontSizeSp: Float? = null,
    /** Whether that stays when the person sets up larger text. */
    val isFixedSize: Boolean = false,
    val fontWeight: String? = null,
    val isItalic: Boolean? = null,
    val isMonospaced: Boolean = false,
    val isSerif: Boolean = false,
    val face: TepFontFace? = null,
    /** Below 0 for narrow letters: -0.5, -0.25, 0 and 0.25 have names in Swift. */
    val fontWidth: Float = 0f,
    /** By its name in CSS. */
    val smallCaps: String? = null,
    val foreground: TepColor? = null,
    val background: TepColor? = null,
    val isUnderlined: Boolean = false,
    val isStruckThrough: Boolean = false,
    val trackingSp: Float? = null,
    val baselineOffsetSp: Float? = null,
    val link: String? = null,
    val language: String? = null,
    /** What is shown in place of the text. */
    val materialIcon: String? = null,
    val imageName: String? = null,
    /** In points, if a pixel of the image isn't one. */
    val imageWidth: Float? = null,
    val imageHeight: Float? = null,
    /** A gradient over all parts that have the same, as JSON (`ForegroundPaint` of Swift). */
    val paint: String? = null,
)

data class TepWindowTab(
    val key: String,
    val title: String,
    val isClosable: Boolean = true,
)

data class TepWindowTabs(
    val tabs: List<TepWindowTab>,
    val selected: String? = null,
    val canAdd: Boolean = false,
    val canMove: Boolean = false,
    val canTearOff: Boolean = false,
    val hasMenus: Boolean = false,
    /** The tab whose menu is the last child. */
    val menuOf: String? = null,
)

data class TepColor(
    val fallback: Color,
    val semantic: String? = null,
) {
    fun resolve(colorScheme: ColorScheme): Color = when (semantic) {
        "primary" -> colorScheme.onSurface.copy(alpha = fallback.alpha)
        "secondary" -> {
            val alpha = if (fallback.alpha >= 0.695f) 1f else (fallback.alpha / 0.7f).coerceIn(0f, 1f)
            colorScheme.onSurfaceVariant.copy(alpha = alpha)
        }
        "tertiary" -> {
            val alpha = (0.65f * (fallback.alpha / 0.45f)).coerceIn(0f, 1f)
            colorScheme.onSurfaceVariant.copy(alpha = alpha)
        }
        "accent" -> colorScheme.primary.copy(alpha = fallback.alpha)
        "background" -> colorScheme.surface.copy(alpha = fallback.alpha)
        "secondaryBackground" -> colorScheme.surfaceContainerLow.copy(alpha = fallback.alpha)
        "tertiaryBackground" -> colorScheme.surfaceContainerHigh.copy(alpha = fallback.alpha)
        "material" -> colorScheme.surfaceContainer.copy(alpha = fallback.alpha.coerceIn(0f, 1f))
        "separator" -> {
            val alpha = if (fallback.alpha >= 0.345f) 1f else (fallback.alpha / 0.35f).coerceIn(0f, 1f)
            colorScheme.outlineVariant.copy(alpha = alpha)
        }
        else -> fallback
    }
}

data class TepInsets(
    val top: Float = 0f,
    val leading: Float = 0f,
    val bottom: Float = 0f,
    val trailing: Float = 0f,
)

data class TepGradientStop(
    val color: TepColor,
    val location: Float,
)

/** The lines above and below a row of a list. */
data class TepRowSeparators(
    val hidesAbove: Boolean = false,
    val hidesBelow: Boolean = false,
    val tintAbove: TepColor? = null,
    val tintBelow: TepColor? = null,
)

// A constructor has at most 255 slots on the JVM, with two for each Long and Double and one for each 32 defaults, and this
// one is close to that: what belongs together goes into a class of its own.
data class TepWidgetNode(
    val handle: Long,
    val kind: String,
    val text: String? = null,
    val title: String? = null,
    val placeholder: String? = null,
    val subtitle: String? = null,
    val materialIcon: String? = null,
    val isOn: Boolean = false,
    val hasDoubleValue: Boolean = false,
    val doubleValue: Double = 0.0,
    val rangeLower: Double = 0.0,
    val rangeUpper: Double = 1.0,
    val hasRangeUpper: Boolean = false,
    val stepValue: Double = 1.0,
    val hasStepValue: Boolean = false,
    val sliderDetails: TepSliderDetails? = null,
    val urlString: String? = null,
    val isExpanded: Boolean = true,
    val buttonRole: String? = null,
    val buttonStyle: String? = null,
    val controlSize: String? = null,
    val reportsPosition: Boolean = false,
    val sectionHasHeaderView: Boolean = false,
    val sectionHasFooterView: Boolean = false,
    /** "section", "header", "footer", "pinnedHeader" or "pinnedFooter", in a stack or grid. */
    val sectionPart: String? = null,
    val submitLabel: String? = null,
    val isTextSelectable: Boolean = false,
    val interactiveDismissDisabled: Boolean = false,
    val scrollDismissesKeyboard: String? = null,
    val scrollAnchors: TepScrollAnchors = TepScrollAnchors(),
    val scrollDisabled: Boolean = false,
    val textContentType: String? = null,
    val listRowBackground: TepColor? = null,
    val listRowInsets: TepInsets? = null,
    val listRowIndex: Int? = null,
    val listRowIsSelected: Boolean = false,
    val navigationBarHidden: Boolean? = null,
    val hidesBackButton: Boolean? = null,
    val hidesColumnHeaders: Boolean = false,
    val listSectionSpacing: Double? = null,
    val minListRowHeight: Double? = null,
    val alternatesRows: Boolean = false,
    val isBordered: Boolean = false,
    val hasLargeTitle: Boolean? = null,
    /** What to vibrate as, and a number that changes for each time: "success#3". */
    val sensoryFeedback: String? = null,
    val minimumScaleFactor: Float = 1f,
    val toggleStyle: String? = null,
    val pickerStyle: String? = null,
    val textFieldStyle: String? = null,
    val listStyle: String? = null,
    val tabViewStyle: String? = null,
    /// "never", "always" or "background", for pages.
    val bars: TepBars = TepBars(),
    val gestureKind: String? = null,
    /** A menu or swipe actions whose content comes once `onBoolChanged` has told that it opens. */
    val fillsWhenOpened: Boolean = false,
    /// Before the gestures of the views inside.
    val gestureGoesFirst: Boolean = false,
    /** A gradient for a text or a symbol, as JSON (`ForegroundPaint` of Swift). */
    val foregroundPaint: String? = null,
    val nativeViewType: String? = null,
    /** What a registered native view is to show: `nativeViewData` of the Swift view. */
    val nativeViewData: Map<String, String> = emptyMap(),
    val spacingDp: Float = 8f,
    val minLengthDp: Float? = null,
    val padding: TepInsets? = null,
    val paddingInsideBackground: Boolean = false,
    val paddingInsideFrame: Boolean = false,
    val frameHorizontalAlignment: String? = null,
    val frameVerticalAlignment: String? = null,
    val toolbarPlacement: String? = null,
    val widthDp: Float? = null,
    val heightDp: Float? = null,
    val minWidthDp: Float? = null,
    val maxWidthDp: Float? = null,
    val minHeightDp: Float? = null,
    val maxHeightDp: Float? = null,
    val fillMaxWidth: Boolean = false,
    val fillMaxHeight: Boolean = false,
    val horizontalAlignment: String? = null,
    val verticalAlignment: String? = null,
    val alignment: String? = null,
    val textAlignment: String? = null,
    val scrollAxes: String? = null,
    /** Where the scroll view starts and stays, 0 to 1, until someone scrolls away. */
    val fontSizeSp: Float? = null,
    val fontTextStyle: String? = null,
    val fontWeightName: String? = null,
    val isBold: Boolean = false,
    val isItalic: Boolean = false,
    val isMonospaced: Boolean = false,
    val fontFace: TepFontFace? = null,
    /** Below 0 for narrow letters: -0.5, -0.25, 0 and 0.25 have names in Swift. */
    val fontWidth: Float = 0f,
    val isMonospacedDigit: Boolean = false,
    val textRuns: List<TepTextRun> = emptyList(),
    val lineLimit: Int? = null,
    val lineSpacingSp: Float? = null,
    val trackingSp: Float? = null,
    val foregroundColor: TepColor? = null,
    val backgroundColor: TepColor? = null,
    val fillColor: TepColor? = null,
    val tintColor: TepColor? = null,
    val borderColor: TepColor? = null,
    val borderWidthDp: Float? = null,
    val shapeKind: String? = null,
    val strokeColor: TepColor? = null,
    val strokeWidthDp: Float? = null,
    val cornerRadiusDp: Float? = null,
    val shadowColor: TepColor? = null,
    val shadowRadiusDp: Float? = null,
    val shadowXDp: Float? = null,
    val shadowYDp: Float? = null,
    val opacity: Float = 1f,
    val isDisabled: Boolean = false,
    val isFocused: Boolean = false,
    val tracksFocus: Boolean = false,
    /** A button that tells when it is pressed and released. */
    val tracksPresses: Boolean = false,
    val isSelected: Boolean = false,
    val accessibilityLabel: String? = null,
    val accessibilityHint: String? = null,
    val accessibilityValue: String? = null,
    val accessibilityHidden: Boolean = false,
    val accessibilityIdentifier: String? = null,
    val helpText: String? = null,
    val pointerStyle: String? = null,
    val navigationTitle: String? = null,
    val canGoBack: Boolean = false,
    val compactColumn: Int = 0,
    val navigationDepth: Int = 0,
    val gridColumnCount: Int? = null,
    val gridColumnSpecs: List<String> = emptyList(),
    val gridHorizontalSpacingDp: Float? = null,
    val columnTitles: List<String> = emptyList(),
    val sortColumnIndex: Int? = null,
    val sortAscending: Boolean = true,
    val tableColumnWidths: List<Float?> = emptyList(),
    val tableColumnMinWidths: List<Float?> = emptyList(),
    val tableColumnIDs: List<String> = emptyList(),
    val tableColumnTitles: List<String> = emptyList(),
    val tableColumnShown: List<Boolean> = emptyList(),
    val tableSelectionMode: String? = null,
    val totalRowCount: Int? = null,
    val visibleRowStart: Int = 0,
    val visibleRowEnd: Int = 0,
    val options: List<String> = emptyList(),
    val tabIcons: List<String> = emptyList(),
    val tabBadges: List<String> = emptyList(),
    val selectedIndex: Int = 0,
    val isPresented: Boolean = false,
    val alertTitle: String? = null,
    val alertMessage: String? = null,
    val badgeText: String? = null,
    val badgeProminence: String? = null,
    val gradientStops: List<TepGradientStop> = emptyList(),
    val gradientStartX: Float? = null,
    val gradientStartY: Float? = null,
    val gradientEndX: Float? = null,
    val gradientEndY: Float? = null,
    val canvasCommands: JSONArray? = null,
    /** For a `group` that stands for rows that have no widgets yet. */
    val unbuiltRows: TepUnbuiltRows? = null,
    val imageDataBase64: String? = null,
    val imageName: String? = null,
    val imageResizable: Boolean = false,
    val imageContentMode: String? = null,
    val imagePointWidthDp: Float? = null,
    val imagePointHeightDp: Float? = null,
    val imageInterpolation: String? = null,
    val imageResizing: TepImageResizing? = null,
    val isTemplateImage: Boolean = false,
    val animationName: String? = null,
    val transitionName: String? = null,
    val dragPayload: String? = null,
    val acceptsDrop: Boolean = false,
    /** Others can be dropped on it to take its place. */
    val isMovable: Boolean = false,
    val commandMenuRole: String? = null,
    val windowTabs: TepWindowTabs? = null,
    val acceleratorKey: String? = null,
    val acceleratorModifiers: List<String> = emptyList(),
    val keyboardType: String? = null,
    val autocapitalization: String? = null,
    val autocorrectionDisabled: Boolean = false,
    val detentFractions: List<Double> = emptyList(),
    val detentHeights: List<Double> = emptyList(),
    val separators: TepRowSeparators = TepRowSeparators(),
    val listIndex: TepListIndex = TepListIndex(),
    val listRowSpacing: Double? = null,
    val accessibilityTraits: Set<String> = emptySet(),
    val accessibilitySortPriority: Float? = null,
    val layoutDirection: String? = null,
    val accessibilityChildren: String? = null,
    val accessibilityActions: List<String> = emptyList(),
    /** Start and end; empty if Swift only wants to know what is selected, null if it doesn't. */
    val textSelection: List<Int>? = null,
    val allowsHitTesting: Boolean = true,
    val isClipped: Boolean = false,
    val clipPathJson: String? = null,
    /** Four rows of five: what the colors of the view and all in it become. */
    val colorMatrix: List<Float>? = null,
    val imageScale: Float = 1f,
    val blendMode: String? = null,
    val scrollSnap: String? = null,
    val isScrollTargetLayout: Boolean = false,
    val navigationSubtitle: String? = null,
    val barBackground: TepColor? = null,
    val sheetBackground: TepColor? = null,
    val sheetCornerRadius: Float? = null,
    val sheetOpenThrough: Float? = null,
    val hidesScrollBackground: Boolean = false,
    val turn: TepTurn = TepTurn(),
    val buttonBorderShape: String? = null,
    val gridCellColumns: Int = 1,
    val gridColumnAlignment: String? = null,
    val gridCellAnchorX: Float? = null,
    val gridCellAnchorY: Float? = null,
    val gridCellUnsizedHorizontally: Boolean = false,
    val gridCellUnsizedVertically: Boolean = false,
    /** How far from its place it is drawn, in parts of its own size. */
    val shiftX: Float = 0f,
    val shiftY: Float = 0f,
    /** "vertical" or "horizontal" for a removed view that is leaving: it takes no room in that direction. */
    val collapses: String? = null,
    val isMultiline: Boolean = false,
    val rotationDegrees: Float? = null,
    val scaleX: Float? = null,
    val anchorX: Float? = null,
    val anchorY: Float? = null,
    val scaleY: Float? = null,
    val offsetXDp: Float? = null,
    val offsetYDp: Float? = null,
    val aspectRatio: Float? = null,
    val aspectRatioContentMode: String? = null,
    val measuresIdealHeight: Boolean = false,
    val fixedSizeHorizontal: Boolean = false,
    val fixedSizeVertical: Boolean = false,
    val webHTML: String? = null,
    val webBaseURL: String? = null,
    val webJavaScriptEnabled: Boolean = true,
    val layoutPriority: Float? = null,
    /** The numbers of `Edge.Set`: top 1, leading 2, bottom 4, trailing 8. */
    val ignoredSafeEdges: Int = 0,
    val progressViewStyle: String? = null,
    val blurRadiusDp: Float? = null,
    val glassEffect: Boolean = false,
    val columnVisibility: String? = null,
    val sidebarWidthDp: Float? = null,
    val stackSizedBy: String? = null,
    /** Whether the last child of a stack cuts the others and isn't shown itself. */
    val isMask: Boolean = false,
    val windowSceneID: String? = null,
    val matchedGeometryID: String? = null,
    val children: List<Long> = emptyList(),
    val scrollRequest: TepScrollRequest? = null,
) {
    val isSerif: Boolean get() = fontFace == TepFontFace.serif
}

/** Asks for a widget to be scrolled into view; without an anchor, as little as it takes. */
data class TepScrollRequest(
    val id: Long, val anchorX: Float?, val anchorY: Float?, val isAnimated: Boolean = false,
    /** Not the scroll views around the closest one. */
    val onlyClosest: Boolean = false,
)

/**
 * The widgets, each a state of its own: who reads one is composed again when that one changes. To Compose, a
 * `mutableStateMapOf` is a single state, so that each change would compose all of them.
 */
@Stable
class TepNodes {
    private val states = HashMap<Long, MutableState<TepWidgetNode?>>()
    private val liveHandles = HashSet<Long>()
    private var destroyVersion by mutableIntStateOf(0)

    /** How many there are. Read by who goes through them all, and by nobody else. */
    var size by mutableIntStateOf(0)
        private set

    val values: List<TepWidgetNode>
        get() = if (size == 0) emptyList() else states.values.mapNotNull { it.value }

    /** Also who finds nothing learns when there is something. */
    operator fun get(handle: Long?): TepWidgetNode? =
        handle?.let { states.getOrPut(it) { mutableStateOf(null) }.value }

    /**
     * Whether [handle] currently has a live node, without creating an empty state slot if absent
     * or subscribing callers to property updates on the node itself.
     */
    fun contains(handle: Long): Boolean {
        destroyVersion
        return handle in liveHandles
    }

    operator fun set(handle: Long, node: TepWidgetNode) {
        val state = states.getOrPut(handle) { mutableStateOf(null) }
        val previous = state.value
        if (previous == null) {
            liveHandles.add(handle)
            size += 1
            state.value = node
        } else {
            state.value = node // which tells nobody of an equal one
        }
    }

    fun remove(handle: Long) {
        val state = states.remove(handle) ?: return
        if (liveHandles.remove(handle)) {
            size -= 1
            destroyVersion += 1
        }
        state.value = null
    }
}

/**
 * Reactive Jetpack Compose widget store backed by [TepNodes].
 *
 * When [applyMutationBatchJson] processes a batched JSON diff from Swift `TepCore`,
 * only modified entries in [nodes] change—causing Compose to recompose solely those widgets.
 */
@Stable
class TepStore {
    val nodes = TepNodes()

    /** The views with `.toolbar(.hidden, for: .windowToolbar)`. */
    internal val menuBarHiders = mutableStateMapOf<Long, Unit>()

    /** The views with `.toolbar(.hidden, for: .tabBar)`. */
    internal val tabBarHiders = mutableStateMapOf<Long, Unit>()

    /** The sheets drawn in the window that cover what is behind them, which a screen reader then leaves out. */
    internal val coveringSheets = mutableStateMapOf<Long, Unit>()

    /** Non-snapshot child -> parent handle index for O(depth) ancestor queries without node subscriptions. */
    private val parentOf = HashMap<Long, Long>()

    /** Whether any mounted node under [pages] (without crossing a nested `tabView`) hides the tab bar. */
    internal fun hasTabBarHiderUnder(pages: List<Long>): Boolean {
        if (tabBarHiders.isEmpty() || pages.isEmpty()) return false
        val pageSet = if (pages.size == 1) null else pages.toSet()
        val singlePage = if (pages.size == 1) pages[0] else -1L
        for (hider in tabBarHiders.keys) {
            var cur: Long? = hider
            var depth = 0
            while (cur != null && depth < 256) {
                if (pageSet != null) {
                    if (cur in pageSet) return true
                } else if (cur == singlePage) {
                    return true
                }
                val next = parentOf[cur] ?: break
                if (Snapshot.withoutReadObservation { nodes[next]?.kind == "tabView" }) break
                cur = next
                depth += 1
            }
        }
        return false
    }

    private fun clearFlags(handle: Long) {
        menuBarHiders.remove(handle)
        tabBarHiders.remove(handle)
    }
    var rootHandle by mutableStateOf<Long?>(null)
    /** Whether Swift took the key press that was last sent. */
    internal var keyWasHandled = false
    /** What Swift said to the last drag that was about to begin; null before it answered. */
    internal var dragAnswer: TepDragAnswer? = null
    /** Whether something of this app is being dragged. */
    internal var isDragging = false

    internal var dropRoot: TepDropRoot? = null

    /** Where each `matchedGeometryEffect` was last shown, in the window, and by which widget. */
    internal val matchedPlaces = mutableMapOf<String, Pair<Long, Rect>>()

    var lastBatchAnimationName by mutableStateOf<String?>(null)

    /** The same, until it is over: read lazily in layout so starting/ending animations never recomposes stacks. */
    var layoutAnimationName: String? = null

    /** When that is; each animated update has its own. */
    var layoutAnimationEnd = 0L
        private set

    /** The widget last scrolled to, for lists, which may first have to compose its row. */
    var scrollTarget by mutableStateOf<Pair<Long, TepScrollRequest>?>(null)
    private var scrollCount = 0L
    private val openScrolls = mutableSetOf<Long>()
    /** The core's answer to the last `scrollEnding`. */
    internal var scrollStop: Offset? = null

    /** The view that a stack is scrolling to, or is about to. */
    var scrollsTo by mutableStateOf<Long?>(null)

    /** How often Ctrl+F was pressed: the search field that shows takes the focus then. */
    var searchRequests by mutableStateOf(0)

    /** The row of a list with a selection that has the focus. */
    var focusedRow: Long? = null

    /** Whether a finger is on the handle that moves a row. */
    var isRowHandleDown = false

    /** The row that shows its swipe actions, or did last. */
    var openSwipeRow by mutableStateOf<Long?>(null)

    var keepsScreenOn by mutableStateOf(false)
        private set

    /** `dark` or `light` if the window's views ask for it. */
    internal var preferredColorScheme by mutableStateOf<String?>(null)

    /** The title of the page that the window shows. */
    internal var pageTitle by mutableStateOf<String?>(null)
        private set

    /** The app's language, and not the system's, says so: an app that has no Arabic stays from left to right. */
    internal var direction by mutableStateOf(LayoutDirection.Ltr)
        private set

    /** Grows with each change to what is shown. */
    internal var changes = 0
        private set

    /** The window's `@SceneStorage` values as of when it last went to the background. */
    var sceneState: String? = null
        private set

    /** Whether the caller is the one to carry out this request: false once it has been. */
    fun takeScroll(request: TepScrollRequest): Boolean = openScrolls.remove(request.id)

    /** Whether `handle` is `ancestor` or somewhere below it. */
    fun contains(ancestor: Long, handle: Long): Boolean =
        ancestor == handle || nodes[ancestor]?.children?.any { contains(it, handle) } == true

    /** Carries out what the app asks of the system. Until there is someone to, it waits. */
    var onHostCommand: ((TepHostCommand) -> Unit)? = null
        set(value) {
            field = value
            if (value != null) {
                val waiting = waitingCommands.toList()
                waitingCommands.clear()
                waiting.forEach(value)
            }
        }

    /** The file dialog that is open. Here, as the activity may be made anew behind it. */
    internal var openFileDialog: TepFileRequest? = null

    private val keptStates = mutableMapOf<Long, MutableMap<String, Any>>()

    /**
     * Where a view is scrolled to, for as long as it exists. Compose forgets what isn't shown, such
     * as a page that another was pushed over.
     */
    @Suppress("UNCHECKED_CAST")
    internal fun <State : Any> kept(handle: Long, name: String, make: () -> State): State =
        keptStates.getOrPut(handle) { mutableMapOf() }.getOrPut(name, make) as State

    private val waitingCommands = mutableListOf<TepHostCommand>()

    private fun send(command: TepHostCommand) {
        onHostCommand?.invoke(command) ?: waitingCommands.add(command)
    }

    /** The animation each view came with. By the time it is first drawn, a frame can have brought another batch. */
    internal val createdWith = mutableMapOf<Long, String>()

    /** Told by each batch whether the app wants to hear of the display's frames, because something moves. */
    internal var onFramesWanted: ((Boolean) -> Unit)? = null

    fun applyMutationBatchJson(json: String) {
        if (json.isBlank()) return
        val batch = JSONObject(json)
        val wantsFrames = batch.optBoolean("wantsFrames")
        val nextAnimName = batch.optStringOrNull("animationName")
        val mutations = batch.optJSONArray("mutations")
        var pendingCommands: MutableList<TepHostCommand>? = null
        fun enqueueCommand(command: TepHostCommand) {
            val list = pendingCommands ?: mutableListOf<TepHostCommand>().also { pendingCommands = it }
            list.add(command)
        }

        Snapshot.withMutableSnapshot {
            if (lastBatchAnimationName != nextAnimName) {
                lastBatchAnimationName = nextAnimName
            }
            val now = System.nanoTime() / 1_000_000
            nextAnimName?.let {
                if (layoutAnimationName != it) layoutAnimationName = it
                layoutAnimationEnd = now + parseAnimationDurationMs(it).coerceAtLeast(250)
            } ?: run {
                if (now >= layoutAnimationEnd && layoutAnimationName != null) layoutAnimationName = null
            }
            if (mutations != null) {
                changes += mutations.length()
                for (i in 0 until mutations.length()) {
                    val item = mutations.getJSONObject(i)
                    when (item.optString("op")) {
                        "create" -> {
                            val handle = item.getLong("handle")
                            val payload = item.getJSONObject("widget")
                            nodes[handle] = parseWidget(handle, payload, existingChildren = emptyList())
                            nextAnimName?.let { createdWith[handle] = it }
                        }
                        "update" -> {
                            val handle = item.getLong("handle")
                            val payload = item.getJSONObject("widget")
                            val previous = nodes[handle]
                            val parsed = parseWidget(handle, payload, existingChildren = previous?.children ?: emptyList())
                            val keepImage = item.optBoolean("boolValue")
                            val prevScroll = previous?.scrollRequest
                            val next = if (prevScroll != null || (keepImage && previous?.imageDataBase64 != null)) {
                                parsed.copy(
                                    scrollRequest = prevScroll,
                                    // Not sent again.
                                    imageDataBase64 = if (keepImage) previous.imageDataBase64 else parsed.imageDataBase64,
                                )
                            } else {
                                parsed
                            }
                            nodes[handle] = next
                        }
                        "destroy" -> {
                            val handle = item.getLong("handle")
                            val oldChildren = Snapshot.withoutReadObservation { nodes[handle]?.children }
                            if (oldChildren != null) {
                                for (child in oldChildren) {
                                    if (parentOf[child] == handle) parentOf.remove(child)
                                }
                            }
                            parentOf.remove(handle)
                            nodes.remove(handle)
                            clearFlags(handle)
                            keptStates.remove(handle)
                            createdWith.remove(handle)
                        }
                        "setChildren" -> {
                            val parent = item.getLong("handle")
                            val arr = item.optJSONArray("children")
                            val len = arr?.length() ?: 0
                            val childList = if (len == 0) emptyList() else List(len) { j -> arr!!.getLong(j) }
                            nodes[parent]?.let { existing ->
                                if (existing.children != childList) {
                                    for (oldChild in existing.children) {
                                        if (parentOf[oldChild] == parent) parentOf.remove(oldChild)
                                    }
                                    for (newChild in childList) {
                                        parentOf[newChild] = parent
                                    }
                                    nodes[parent] = existing.copy(children = childList)
                                }
                            }
                        }
                        "stopScroll" -> scrollStop = Offset(item.getDouble("anchorX").toFloat(), item.getDouble("anchorY").toFloat())
                        "scrollIntoView" -> {
                            val handle = item.getLong("handle")
                            nodes[handle]?.let { existing ->
                                fun anchor(name: String) = if (item.has(name)) item.getDouble(name).toFloat() else null
                                val request = TepScrollRequest(
                                    ++scrollCount, anchor("anchorX"), anchor("anchorY"), nextAnimName != null, item.optBoolean("onlyClosest"),
                                )
                                // One that has not been carried out by now has no visible target.
                                openScrolls.removeAll { it < scrollCount - 8 }
                                openScrolls.add(request.id)
                                nodes[handle] = existing.copy(scrollRequest = request)
                                scrollTarget = handle to request
                                scrollsTo = handle
                            }
                        }
                        "openURL" -> enqueueCommand(TepHostCommand.OpenUrl(item.getString("text")))
                        "sceneState" -> sceneState = item.getString("text").ifEmpty { null }
                        "requestFiles" -> enqueueCommand(TepHostCommand.RequestFiles(TepFileRequest(item.getJSONObject("files"))))

                        "keyHandled" -> keyWasHandled = true
                        "dragBegins" -> dragAnswer = TepDragAnswer(
                            item.optStringOrNull("text"),
                            item.optJSONObject("dragPicture")?.let {
                                TepDragPicture(it.getString("image"), it.getDouble("width").toFloat(), it.getDouble("height").toFloat())
                            },
                        )
                        "copyText" -> enqueueCommand(TepHostCommand.CopyText(item.getString("text"), item.optStringOrNull("payload")))
                        "copyLocalText" -> enqueueCommand(TepHostCommand.CopyText(item.getString("text"), isLocal = true))
                        "expireClipboard" -> enqueueCommand(TepHostCommand.ExpireClipboard(item.getString("text").toLong()))
                        "share" -> enqueueCommand(TepHostCommand.Share(item.getString("text"), item.optJSONArray("shared")?.let { files -> List(files.length()) { files.getString(it) } }.orEmpty()))
                        "openWindow" -> enqueueCommand(
                            TepHostCommand.OpenWindow(
                                sceneId = item.optString("text", ""),
                                payload = item.optStringOrNull("payload"),
                                isNew = item.optBoolean("boolValue", false),
                            ),
                        )
                        "keepScreenOn" -> {
                            val nextKeep = item.optBoolean("boolValue", false)
                            if (keepsScreenOn != nextKeep) keepsScreenOn = nextKeep
                        }
                        "preferredColorScheme" -> {
                            val nextScheme = item.optStringOrNull("text")
                            if (preferredColorScheme != nextScheme) preferredColorScheme = nextScheme
                        }
                        "pageTitle" -> {
                            val nextTitle = item.optStringOrNull("text")
                            if (pageTitle != nextTitle) pageTitle = nextTitle
                        }
                        "rightToLeft" -> direction = LayoutDirection.Rtl
                        "announce" -> enqueueCommand(TepHostCommand.Announce(item.getString("text")))
                        "haptic" -> enqueueCommand(TepHostCommand.Vibrate(item.getString("text")))
                        "sound" -> enqueueCommand(TepHostCommand.Sound(TepSoundRequest(item.getJSONObject("sound"))))
                        "notification" -> enqueueCommand(TepHostCommand.Notify(item.getJSONObject("notification")))
                        "location" -> enqueueCommand(TepHostCommand.Locate(item.getJSONObject("location")))
                        "finish" -> enqueueCommand(TepHostCommand.Finish)
                        "present" -> enqueueCommand(TepHostCommand.Present)
                        "setFullscreen" -> enqueueCommand(TepHostCommand.SetFullscreen(item.optBoolean("boolValue", false)))
                        "setRoot" -> {
                            val nextRoot = if (item.isNull("handle")) null else item.getLong("handle")
                            if (rootHandle != nextRoot) rootHandle = nextRoot
                        }
                    }
                }
            }
        }

        onFramesWanted?.invoke(wantsFrames)
        pendingCommands?.forEach(::send)
    }

    private fun parseInsets(obj: JSONObject): TepInsets = TepInsets(
        top = obj.optDouble("top", 0.0).toFloat(),
        leading = obj.optDouble("leading", 0.0).toFloat(),
        bottom = obj.optDouble("bottom", 0.0).toFloat(),
        trailing = obj.optDouble("trailing", 0.0).toFloat(),
    )

    private fun parseStringList(arr: JSONArray?): List<String> =
        if (arr == null || arr.length() == 0) emptyList() else List(arr.length()) { arr.getString(it) }

    private fun parseNullableFloatList(arr: JSONArray?): List<Float?> =
        if (arr == null || arr.length() == 0) emptyList() else List(arr.length()) { i ->
            if (arr.isNull(i)) null else arr.optDouble(i).toFloat()
        }

    private fun parseBooleanList(arr: JSONArray?): List<Boolean> =
        if (arr == null || arr.length() == 0) emptyList() else List(arr.length()) { arr.optBoolean(it, true) }

    private fun parseDoubleList(arr: JSONArray?): List<Double> =
        if (arr == null || arr.length() == 0) emptyList() else List(arr.length()) { arr.getDouble(it) }

    private fun parseGradientStops(arr: JSONArray?): List<TepGradientStop> {
        if (arr == null || arr.length() == 0) return emptyList()
        return buildList(arr.length()) {
            for (i in 0 until arr.length()) {
                val item = arr.getJSONObject(i)
                val color = parseColor(item.optJSONObject("color"))
                if (color != null) {
                    add(TepGradientStop(color = color, location = item.optDouble("location", 0.0).toFloat()))
                }
            }
        }
    }

    private fun parseWidget(handle: Long, obj: JSONObject, existingChildren: List<Long>): TepWidgetNode {
        var kind = ""
        var text: String? = null
        var title: String? = null
        var placeholder: String? = null
        var subtitle: String? = null
        var materialIcon: String? = null
        var isOn = false
        var explicitHasDoubleValue: Boolean? = null
        var sawDoubleValue = false
        var doubleValue = 0.0
        var rangeLower = 0.0
        var rangeUpper = 1.0
        var hasRangeUpper = false
        var stepValue = 1.0
        var hasStepValue = false
        var sliderDetails: TepSliderDetails? = null
        var urlString: String? = null
        var isExpanded = true
        var buttonRole: String? = null
        var minimumScaleFactor = 1f
        var submitLabel: String? = null
        var isTextSelectable = false
        var interactiveDismissDisabled = false
        var scrollDismissesKeyboard: String? = null
        var scrollAnchors = DEFAULT_SCROLL_ANCHORS
        var scrollDisabled = false
        var textContentType: String? = null
        var listRowInsets: TepInsets? = null
        var listRowBackground: TepColor? = null
        var listRowIndex: Int? = null
        var listRowIsSelected = false
        var hasLargeTitle: Boolean? = null
        var hidesBackButton: Boolean? = null
        var alternatesRows = false
        var isBordered = false
        var listSectionSpacing: Double? = null
        var minListRowHeight: Double? = null
        var hidesColumnHeaders = false
        var navigationBarHidden: Boolean? = null
        var sensoryFeedback: String? = null
        var sectionHasHeaderView = false
        var sectionHasFooterView = false
        var sectionPart: String? = null
        var reportsPosition = false
        var controlSize: String? = null
        var buttonStyle: String? = null
        var toggleStyle: String? = null
        var pickerStyle: String? = null
        var textFieldStyle: String? = null
        var listStyle: String? = null
        var tabViewStyle: String? = null
        var bars = DEFAULT_BARS
        var gestureKind: String? = null
        var fillsWhenOpened = false
        var gestureGoesFirst = false
        var foregroundPaint: String? = null
        var nativeViewType: String? = null
        var nativeViewData: Map<String, String> = emptyMap()
        var spacingDp = 8f
        var minLengthDp: Float? = null
        var padding: TepInsets? = null
        var paddingInsideBackground = false
        var paddingInsideFrame = false
        var frameHorizontalAlignment: String? = null
        var frameVerticalAlignment: String? = null
        var toolbarPlacement: String? = null
        var widthDp: Float? = null
        var heightDp: Float? = null
        var minWidthDp: Float? = null
        var maxWidthDp: Float? = null
        var minHeightDp: Float? = null
        var maxHeightDp: Float? = null
        var fillMaxWidth = false
        var fillMaxHeight = false
        var horizontalAlignment: String? = null
        var verticalAlignment: String? = null
        var alignment: String? = null
        var textAlignment: String? = null
        var scrollAxes: String? = null
        var fontSizeSp: Float? = null
        var fontTextStyle: String? = null
        var fontWeightName: String? = null
        var isBoldFlag = false
        var isItalic = false
        var isMonospaced = false
        var parsedFontFace: TepFontFace? = null
        var isSerifFlag = false
        var fontWidth = 0f
        var isMonospacedDigit = false
        var textRuns: List<TepTextRun> = emptyList()
        var lineLimit: Int? = null
        var lineSpacingSp: Float? = null
        var trackingSp: Float? = null
        var foregroundColor: TepColor? = null
        var backgroundColor: TepColor? = null
        var fillColor: TepColor? = null
        var tintColor: TepColor? = null
        var borderColor: TepColor? = null
        var borderWidthDp: Float? = null
        var shapeKind: String? = null
        var strokeColor: TepColor? = null
        var strokeWidthDp: Float? = null
        var cornerRadiusDp: Float? = null
        var shadowColor: TepColor? = null
        var shadowRadiusDp: Float? = null
        var shadowXDp: Float? = null
        var shadowYDp: Float? = null
        var opacity = 1f
        var isDisabled = false
        var isFocused = false
        var tracksFocus = false
        var tracksPresses = false
        var isSelected = false
        var accessibilityLabel: String? = null
        var accessibilityHint: String? = null
        var accessibilityValue: String? = null
        var accessibilityHidden = false
        var accessibilityIdentifier: String? = null
        var helpText: String? = null
        var pointerStyle: String? = null
        var navigationTitle: String? = null
        var canGoBack = false
        var compactColumn = 0
        var navigationDepth = 0
        var gridColumnCount: Int? = null
        var gridColumnSpecs: List<String> = emptyList()
        var gridHorizontalSpacingDp: Float? = null
        var columnTitles: List<String> = emptyList()
        var sortColumnIndex: Int? = null
        var sortAscending = true
        var tableColumnWidths: List<Float?> = emptyList()
        var tableColumnMinWidths: List<Float?> = emptyList()
        var tableColumnIDs: List<String> = emptyList()
        var tableColumnTitles: List<String> = emptyList()
        var tableColumnShown: List<Boolean> = emptyList()
        var tableSelectionMode: String? = null
        var totalRowCount: Int? = null
        var visibleRowStart = 0
        var visibleRowEnd = 0
        var options: List<String> = emptyList()
        var tabIcons: List<String> = emptyList()
        var tabBadges: List<String> = emptyList()
        var selectedIndex = 0
        var isPresented = false
        var alertTitle: String? = null
        var alertMessage: String? = null
        var badgeText: String? = null
        var badgeProminence: String? = null
        var gradientStops: List<TepGradientStop> = emptyList()
        var gradientStartX: Float? = null
        var gradientStartY: Float? = null
        var gradientEndX: Float? = null
        var gradientEndY: Float? = null
        var canvasCommands: JSONArray? = null
        var unbuiltRows: TepUnbuiltRows? = null
        var imageDataBase64: String? = null
        var imageName: String? = null
        var imageResizable = false
        var imageContentMode: String? = null
        var imagePointWidthDp: Float? = null
        var imagePointHeightDp: Float? = null
        var imageInterpolation: String? = null
        var isTemplateImage = false
        var imageResizing: TepImageResizing? = null
        var animationName: String? = null
        var transitionName: String? = null
        var dragPayload: String? = null
        var acceptsDrop = false
        var isMovable = false
        var commandMenuRole: String? = null
        var windowTabs: TepWindowTabs? = null
        var acceleratorKey: String? = null
        var acceleratorModifiers: List<String> = emptyList()
        var keyboardType: String? = null
        var autocapitalization: String? = null
        var autocorrectionDisabled = false
        var detentFractions: List<Double> = emptyList()
        var detentHeights: List<Double> = emptyList()
        var separators = DEFAULT_SEPARATORS
        var listIndex = DEFAULT_LIST_INDEX
        var listRowSpacing: Double? = null
        var accessibilitySortPriority: Float? = null
        var layoutDirection: String? = null
        var accessibilityTraits: Set<String> = emptySet()
        var textSelection: List<Int>? = null
        var accessibilityActions: List<String> = emptyList()
        var accessibilityChildren: String? = null
        var allowsHitTesting = true
        var isClipped = false
        var clipPathJson: String? = null
        var colorMatrix: List<Float>? = null
        var imageScale = 1f
        var blendMode: String? = null
        var scrollSnap: String? = null
        var isScrollTargetLayout = false
        var navigationSubtitle: String? = null
        var barBackground: TepColor? = null
        var sheetBackground: TepColor? = null
        var sheetCornerRadius: Float? = null
        var sheetOpenThrough: Float? = null
        var hidesScrollBackground = false
        var turn = DEFAULT_TURN
        var buttonBorderShape: String? = null
        var gridCellColumns = 1
        var gridColumnAlignment: String? = null
        var gridCellAnchorX: Float? = null
        var gridCellAnchorY: Float? = null
        var gridCellUnsizedHorizontally = false
        var gridCellUnsizedVertically = false
        var shiftX = 0f
        var shiftY = 0f
        var collapses: String? = null
        var isMultiline = false
        var rotationDegrees: Float? = null
        var anchorX: Float? = null
        var anchorY: Float? = null
        var scaleX: Float? = null
        var scaleY: Float? = null
        var offsetXDp: Float? = null
        var offsetYDp: Float? = null
        var aspectRatio: Float? = null
        var aspectRatioContentMode: String? = null
        var measuresIdealHeight = false
        var fixedSizeHorizontal = false
        var fixedSizeVertical = false
        var webHTML: String? = null
        var webBaseURL: String? = null
        var webJavaScriptEnabled = true
        var layoutPriority: Float? = null
        var ignoresSafeArea = false
        var safeAreaEdges = ALL_EDGES
        var progressViewStyle: String? = null
        var blurRadiusDp: Float? = null
        var glassEffect = false
        var columnVisibility: String? = null
        var sidebarWidthDp: Float? = null
        var isMask = false
        var stackSizedBy: String? = null
        var windowSceneID: String? = null
        var matchedGeometryID: String? = null

        // Side-table flags captured in the same single pass over `obj.keys()`.
        var nativeControl: String? = null
        var preferredScheme: String? = null
        var layoutHeightsArr: JSONArray? = null
        var placedHeight = Double.NaN
        var askedSizesArr: JSONArray? = null
        var sheetDetent = Double.NaN
        var hiddenSystemBars = 0
        var minLinesVal = 0
        var hidesWindowToolbar = false
        var hidesTabBarFlag = false
        var removesSidebarToggle = false
        var coversWindow = false
        var confirmsDismissal = false
        var fontSizeIsFixed = false
        var takesFocusOnClick = false
        var isDrawnAsOne = false
        var truncationMode: String? = null
        var hidesSheetHandle = false

        val keys = obj.keys()
        while (keys.hasNext()) {
            when (val key = keys.next()) {
                "kind" -> kind = obj.optString(key)
                "text" -> text = obj.presentStringOrNull(key)
                "title" -> title = obj.presentStringOrNull(key)
                "placeholder" -> placeholder = obj.presentStringOrNull(key)
                "subtitle" -> subtitle = obj.presentStringOrNull(key)
                "materialIcon" -> materialIcon = obj.presentStringOrNull(key)
                "isOn" -> isOn = obj.optBoolean(key, false)
                "hasDoubleValue" -> explicitHasDoubleValue = obj.optBoolean(key)
                "doubleValue" -> {
                    sawDoubleValue = true
                    doubleValue = obj.optDouble(key, 0.0)
                }
                "rangeLower" -> rangeLower = obj.optDouble(key, 0.0)
                "rangeUpper" -> if (!obj.isNull(key)) {
                    hasRangeUpper = true
                    rangeUpper = obj.optDouble(key, 1.0)
                }
                "stepValue" -> if (!obj.isNull(key)) {
                    hasStepValue = true
                    stepValue = obj.optDouble(key, 1.0)
                }
                "sliderDetails" -> sliderDetails = obj.optJSONObject(key)?.let(::TepSliderDetails)
                "urlString" -> urlString = obj.presentStringOrNull(key)
                "isExpanded" -> isExpanded = obj.optBoolean(key, true)
                "buttonRole" -> buttonRole = obj.presentStringOrNull(key)
                "minimumScaleFactor" -> minimumScaleFactor = obj.optDouble(key, 1.0).toFloat()
                "submitLabel" -> submitLabel = obj.presentStringOrNull(key)
                "isTextSelectable" -> isTextSelectable = obj.optBoolean(key, false)
                "interactiveDismissDisabled" -> interactiveDismissDisabled = obj.optBoolean(key, false)
                "scrollDismissesKeyboard" -> scrollDismissesKeyboard = obj.presentStringOrNull(key)
                "scrollAnchorX" -> scrollAnchors = scrollAnchors.copy(startX = obj.getDouble(key))
                "scrollAnchorY" -> scrollAnchors = scrollAnchors.copy(startY = obj.getDouble(key))
                "scrollSizeAnchorX" -> scrollAnchors = scrollAnchors.copy(heldX = obj.getDouble(key))
                "scrollSizeAnchorY" -> scrollAnchors = scrollAnchors.copy(heldY = obj.getDouble(key))
                "scrollAlignmentX" -> scrollAnchors = scrollAnchors.copy(alignX = obj.getDouble(key))
                "scrollAlignmentY" -> scrollAnchors = scrollAnchors.copy(alignY = obj.getDouble(key))
                "scrollSnapX" -> scrollAnchors = scrollAnchors.copy(snapX = obj.getDouble(key))
                "scrollSnapY" -> scrollAnchors = scrollAnchors.copy(snapY = obj.getDouble(key))
                "scrollSnapsByOne" -> scrollAnchors = scrollAnchors.copy(snapsByOne = obj.optBoolean(key, false))
                "scrollBarFlashes" -> scrollAnchors = scrollAnchors.copy(barFlashes = obj.optInt(key, 0))
                "scrollLocksAxis" -> scrollAnchors = scrollAnchors.copy(locksAxis = obj.optBoolean(key, false))
                "scrollDisabled" -> scrollDisabled = obj.optBoolean(key, false)
                "textContentType" -> textContentType = obj.presentStringOrNull(key)
                "listRowInsets" -> listRowInsets = obj.optJSONObject(key)?.let(::parseInsets)
                "listRowBackground" -> listRowBackground = parseColor(obj.optJSONObject(key))
                "listRowIndex" -> listRowIndex = obj.optInt(key)
                "listRowIsSelected" -> listRowIsSelected = obj.optBoolean(key, false)
                "hasLargeTitle" -> hasLargeTitle = obj.optBoolean(key)
                "hidesBackButton" -> hidesBackButton = obj.optBoolean(key)
                "alternatesRows" -> alternatesRows = obj.optBoolean(key, false)
                "isBordered" -> isBordered = obj.optBoolean(key, false)
                "listSectionSpacing" -> listSectionSpacing = obj.optDouble(key)
                "minListRowHeight" -> minListRowHeight = obj.optDouble(key)
                "hidesColumnHeaders" -> hidesColumnHeaders = obj.optBoolean(key, false)
                "navigationBarHidden" -> navigationBarHidden = obj.optBoolean(key)
                "sensoryFeedback" -> sensoryFeedback = obj.presentStringOrNull(key)
                "sectionHasHeaderView" -> sectionHasHeaderView = obj.optBoolean(key, false)
                "sectionHasFooterView" -> sectionHasFooterView = obj.optBoolean(key, false)
                "sectionPart" -> sectionPart = obj.optString(key).takeIf { it.isNotEmpty() }
                "reportsPosition" -> reportsPosition = obj.optBoolean(key, false)
                "controlSize" -> controlSize = obj.presentStringOrNull(key)
                "buttonStyle" -> buttonStyle = obj.presentStringOrNull(key)
                "toggleStyle" -> toggleStyle = obj.presentStringOrNull(key)
                "pickerStyle" -> pickerStyle = obj.presentStringOrNull(key)
                "textFieldStyle" -> textFieldStyle = obj.presentStringOrNull(key)
                "listStyle" -> listStyle = obj.presentStringOrNull(key)
                "tabViewStyle" -> tabViewStyle = obj.presentStringOrNull(key)
                "pageDots" -> bars = bars.copy(pageDots = obj.presentStringOrNull(key))
                "tabSections" -> bars = bars.copy(tabSections = parseStringList(obj.optJSONArray(key)))
                "tabParts" -> bars = bars.copy(tabParts = parseStringList(obj.optJSONArray(key)))
                "prefersTabSidebar" -> bars = bars.copy(prefersTabSidebar = obj.optBoolean(key, false))
                "tabBarMinimizes" -> bars = bars.copy(tabBarMinimizes = obj.presentStringOrNull(key))
                "barMinimizes" -> bars = bars.copy(barMinimizes = obj.presentStringOrNull(key))
                "titleAlignment" -> bars = bars.copy(titleAlignment = obj.presentStringOrNull(key))
                "isSearchMinimized" -> bars = bars.copy(isSearchMinimized = obj.optBoolean(key, false))
                "barForeground" -> bars = bars.copy(foreground = parseColor(obj.optJSONObject(key)))
                "barColorScheme" -> bars = bars.copy(colorScheme = obj.presentStringOrNull(key))
                "hasRadiosInRow" -> bars = bars.copy(hasRadiosInRow = obj.optBoolean(key, false))
                "hidesTabBar" -> {
                    val hides = obj.optBoolean(key, false)
                    hidesTabBarFlag = hides
                    bars = bars.copy(hidesTabBar = hides)
                }
                "keepsMenuOpen" -> bars = bars.copy(keepsMenuOpen = obj.optBoolean(key, false))
                "showsCalendar" -> bars = bars.copy(showsCalendar = obj.optBoolean(key, false))
                "zoomID" -> bars = bars.copy(zoomID = obj.presentStringOrNull(key))
                "keepsSideGestures" -> bars = bars.copy(keepsSideGestures = obj.optBoolean(key, false))
                "isFocusSection" -> bars = bars.copy(isFocusSection = obj.optBoolean(key, false))
                "hidesFocusEffect" -> bars = bars.copy(hidesFocusEffect = obj.optBoolean(key, false))
                "hidesBottomBar" -> bars = bars.copy(hidesBottomBar = obj.optBoolean(key, false))
                "alignsByWriting" -> bars = bars.copy(alignsByWriting = obj.optBoolean(key, false))
                "sheetWidth" -> bars = bars.copy(sheetWidth = obj.optDouble(key).toFloat())
                "sheetHeight" -> bars = bars.copy(sheetHeight = obj.optDouble(key).toFloat())
                "bottomBarMinimizes" -> bars = bars.copy(bottomBarMinimizes = obj.presentStringOrNull(key))
                "keepsPopover" -> bars = bars.copy(keepsPopover = obj.optBoolean(key, false))
                "scrollShowsOverflow" -> bars = bars.copy(showsOverflow = obj.optBoolean(key, false))
                "gestureKind" -> gestureKind = obj.presentStringOrNull(key)
                "fillsWhenOpened" -> fillsWhenOpened = obj.optBoolean(key, false)
                "gestureGoesFirst" -> gestureGoesFirst = obj.optBoolean(key, false)
                "foregroundPaint" -> foregroundPaint = obj.optJSONObject(key)?.toString()
                "nativeViewType" -> nativeViewType = obj.presentStringOrNull(key)
                "nativeViewData" -> nativeViewData = obj.optJSONObject(key)?.let { data ->
                    data.keys().asSequence().associateWith { data.getString(it) }
                }.orEmpty()
                "spacing" -> spacingDp = obj.optDouble(key, 8.0).toFloat()
                "minLength" -> minLengthDp = obj.optDouble(key).toFloat()
                "padding" -> padding = obj.optJSONObject(key)?.let(::parseInsets)
                "paddingInsideBackground" -> paddingInsideBackground = obj.optBoolean(key, false)
                "paddingInsideFrame" -> paddingInsideFrame = obj.optBoolean(key, false)
                "frameHorizontalAlignment" -> frameHorizontalAlignment = obj.presentStringOrNull(key)
                "frameVerticalAlignment" -> frameVerticalAlignment = obj.presentStringOrNull(key)
                "toolbarPlacement" -> toolbarPlacement = obj.presentStringOrNull(key)
                "width" -> widthDp = obj.optDouble(key).toFloat()
                "height" -> heightDp = obj.optDouble(key).toFloat()
                "minWidth" -> minWidthDp = obj.optDouble(key).toFloat()
                "maxWidth" -> maxWidthDp = obj.optDouble(key).toFloat()
                "minHeight" -> minHeightDp = obj.optDouble(key).toFloat()
                "maxHeight" -> maxHeightDp = obj.optDouble(key).toFloat()
                "fillMaxWidth" -> fillMaxWidth = obj.optBoolean(key, false)
                "fillMaxHeight" -> fillMaxHeight = obj.optBoolean(key, false)
                "horizontalAlignment" -> horizontalAlignment = obj.presentStringOrNull(key)
                "verticalAlignment" -> verticalAlignment = obj.presentStringOrNull(key)
                "alignment" -> alignment = obj.presentStringOrNull(key)
                "textAlignment" -> textAlignment = obj.presentStringOrNull(key)
                "scrollAxes" -> scrollAxes = obj.presentStringOrNull(key)
                "fontSize" -> fontSizeSp = obj.optDouble(key).toFloat()
                "fontTextStyle" -> fontTextStyle = obj.presentStringOrNull(key)
                "fontWeight" -> fontWeightName = obj.presentStringOrNull(key)
                "isBold" -> isBoldFlag = obj.optBoolean(key, false)
                "isItalic" -> isItalic = obj.optBoolean(key, false)
                "isMonospaced" -> isMonospaced = obj.optBoolean(key, false)
                "fontFace" -> parsedFontFace = TepFontFace(obj.optJSONObject(key))
                "isSerif" -> isSerifFlag = obj.optBoolean(key, false)
                "fontWidth" -> fontWidth = obj.optDouble(key, 0.0).toFloat()
                "smallCaps" -> bars = bars.copy(smallCaps = obj.optStringOrNull(key))
                "isMonospacedDigit" -> isMonospacedDigit = obj.optBoolean(key, false)
                "textRuns" -> textRuns = parseTextRuns(obj.optJSONArray(key))
                "lineLimit" -> lineLimit = obj.optInt(key)
                "lineSpacing" -> lineSpacingSp = obj.optDouble(key).toFloat()
                "tracking" -> trackingSp = obj.optDouble(key).toFloat()
                "foreground" -> foregroundColor = parseColor(obj.optJSONObject(key))
                "background" -> backgroundColor = parseColor(obj.optJSONObject(key))
                "fillColor" -> fillColor = parseColor(obj.optJSONObject(key))
                "tint" -> tintColor = parseColor(obj.optJSONObject(key))
                "borderColor" -> borderColor = parseColor(obj.optJSONObject(key))
                "borderWidth" -> borderWidthDp = obj.optDouble(key).toFloat()
                "shapeKind" -> shapeKind = obj.presentStringOrNull(key)
                "strokeColor" -> strokeColor = parseColor(obj.optJSONObject(key))
                "strokeWidth" -> strokeWidthDp = obj.optDouble(key).toFloat()
                "cornerRadius" -> cornerRadiusDp = obj.optDouble(key).toFloat()
                "shadowColor" -> shadowColor = parseColor(obj.optJSONObject(key))
                "shadowRadius" -> shadowRadiusDp = obj.optDouble(key).toFloat()
                "shadowX" -> shadowXDp = obj.optDouble(key).toFloat()
                "shadowY" -> shadowYDp = obj.optDouble(key).toFloat()
                "opacity" -> opacity = obj.optDouble(key, 1.0).toFloat()
                "isDisabled" -> isDisabled = obj.optBoolean(key, false)
                "isFocused" -> {
                    tracksFocus = true
                    isFocused = obj.optBoolean(key, false)
                }
                "tracksPresses" -> tracksPresses = obj.optBoolean(key, false)
                "isSelected" -> isSelected = obj.optBoolean(key, false)
                "accessibilityLabel" -> accessibilityLabel = obj.presentStringOrNull(key)
                "accessibilityHint" -> accessibilityHint = obj.presentStringOrNull(key)
                "accessibilityValue" -> accessibilityValue = obj.presentStringOrNull(key)
                "accessibilityHidden" -> accessibilityHidden = obj.optBoolean(key, false)
                "accessibilityIdentifier" -> accessibilityIdentifier = obj.presentStringOrNull(key)
                "helpText" -> helpText = obj.presentStringOrNull(key)
                "pointerStyle" -> pointerStyle = obj.presentStringOrNull(key)
                "navigationTitle" -> navigationTitle = obj.presentStringOrNull(key)
                "canGoBack" -> canGoBack = obj.optBoolean(key, false)
                "compactColumn" -> compactColumn = obj.optInt(key, 0)
                "navigationDepth" -> navigationDepth = obj.optInt(key, 0)
                "gridColumnCount" -> gridColumnCount = obj.optInt(key)
                "gridColumnSpecs" -> gridColumnSpecs = parseStringList(obj.optJSONArray(key))
                "gridHorizontalSpacing" -> gridHorizontalSpacingDp = obj.optDouble(key).toFloat()
                "columnTitles" -> columnTitles = parseStringList(obj.optJSONArray(key))
                "sortColumnIndex" -> sortColumnIndex = obj.optInt(key)
                "sortAscending" -> sortAscending = obj.optBoolean(key, true)
                "tableColumnWidths" -> tableColumnWidths = parseNullableFloatList(obj.optJSONArray(key))
                "tableColumnMinWidths" -> tableColumnMinWidths = parseNullableFloatList(obj.optJSONArray(key))
                "tableColumnIDs" -> tableColumnIDs = parseStringList(obj.optJSONArray(key))
                "tableColumnTitles" -> tableColumnTitles = parseStringList(obj.optJSONArray(key))
                "tableColumnShown" -> tableColumnShown = parseBooleanList(obj.optJSONArray(key))
                "tableSelectionMode" -> tableSelectionMode = obj.presentStringOrNull(key)
                "totalRowCount" -> totalRowCount = obj.optInt(key)
                "visibleRowStart" -> visibleRowStart = obj.optInt(key, 0)
                "visibleRowEnd" -> visibleRowEnd = obj.optInt(key, 0)
                "options" -> options = parseStringList(obj.optJSONArray(key))
                "tabIcons" -> tabIcons = parseStringList(obj.optJSONArray(key))
                "tabBadges" -> tabBadges = parseStringList(obj.optJSONArray(key))
                "selectedIndex" -> selectedIndex = obj.optInt(key, 0)
                "isPresented" -> isPresented = obj.optBoolean(key, false)
                "alertTitle" -> alertTitle = obj.presentStringOrNull(key)
                "alertMessage" -> alertMessage = obj.presentStringOrNull(key)
                "badgeText" -> badgeText = obj.presentStringOrNull(key)
                "badgeProminence" -> badgeProminence = obj.presentStringOrNull(key)
                "gradientStops" -> gradientStops = parseGradientStops(obj.optJSONArray(key))
                "gradientStartX" -> gradientStartX = obj.optDouble(key).toFloat()
                "gradientStartY" -> gradientStartY = obj.optDouble(key).toFloat()
                "gradientEndX" -> gradientEndX = obj.optDouble(key).toFloat()
                "gradientEndY" -> gradientEndY = obj.optDouble(key).toFloat()
                "canvasCommands" -> canvasCommands = obj.optJSONArray(key)
                "lazyRows" -> unbuiltRows = TepUnbuiltRows.of(obj.optJSONArray(key))
                "imageDataBase64" -> imageDataBase64 = obj.presentStringOrNull(key)
                "imageName" -> imageName = obj.presentStringOrNull(key)
                "imageResizable" -> imageResizable = obj.optBoolean(key, false)
                "imageContentMode" -> imageContentMode = obj.presentStringOrNull(key)
                "imagePointWidth" -> imagePointWidthDp = obj.optDouble(key).toFloat()
                "imagePointHeight" -> imagePointHeightDp = obj.optDouble(key).toFloat()
                "imageInterpolation" -> imageInterpolation = obj.presentStringOrNull(key)
                "isTemplateImage" -> isTemplateImage = obj.optBoolean(key, false)
                "imageResizing" -> imageResizing = obj.optJSONObject(key)?.let(::TepImageResizing)
                "animationName" -> animationName = obj.presentStringOrNull(key)
                "transitionName" -> transitionName = obj.presentStringOrNull(key)
                "dragPayload" -> dragPayload = obj.presentStringOrNull(key)
                "acceptsDrop" -> acceptsDrop = obj.optBoolean(key, false)
                "isMovable" -> isMovable = obj.optBoolean(key, false)
                "commandMenuRole" -> commandMenuRole = obj.presentStringOrNull(key)
                "windowTabs" -> windowTabs = parseWindowTabs(obj.optJSONObject(key))
                "acceleratorKey" -> acceleratorKey = obj.presentStringOrNull(key)
                "acceleratorModifiers" -> acceleratorModifiers = parseStringList(obj.optJSONArray(key))
                "keyboardType" -> keyboardType = obj.presentStringOrNull(key)
                "autocapitalization" -> autocapitalization = obj.presentStringOrNull(key)
                "autocorrectionDisabled" -> autocorrectionDisabled = obj.optBoolean(key, false)
                "detentFractions" -> detentFractions = parseDoubleList(obj.optJSONArray(key))
                "detentHeights" -> detentHeights = parseDoubleList(obj.optJSONArray(key))
                "hidesSeparatorAbove" -> separators = separators.copy(hidesAbove = obj.optBoolean(key, false))
                "hidesSeparatorBelow" -> separators = separators.copy(hidesBelow = obj.optBoolean(key, false))
                "separatorTintAbove" -> separators = separators.copy(tintAbove = parseColor(obj.optJSONObject(key)))
                "separatorTintBelow" -> separators = separators.copy(tintBelow = parseColor(obj.optJSONObject(key)))
                "sectionIndexLabel" -> listIndex = listIndex.copy(label = obj.presentStringOrNull(key))
                "hidesSectionIndex" -> listIndex = listIndex.copy(isHidden = obj.optBoolean(key, false))
                "listRowSpacing" -> listRowSpacing = obj.getDouble(key)
                "accessibilitySortPriority" -> accessibilitySortPriority = obj.optDouble(key).toFloat()
                "layoutDirection" -> layoutDirection = obj.presentStringOrNull(key)
                "accessibilityTraits" -> accessibilityTraits = obj.optJSONArray(key)
                    ?.let { a -> (0 until a.length()).map(a::getString).toSet() } ?: emptySet()
                "textSelection" -> textSelection = obj.optJSONArray(key)
                    ?.let { range -> List(range.length()) { range.getInt(it) } }
                "accessibilityActions" -> accessibilityActions = parseStringList(obj.optJSONArray(key))
                "accessibilityChildren" -> accessibilityChildren = obj.presentStringOrNull(key)
                "allowsHitTesting" -> allowsHitTesting = obj.optBoolean(key, true)
                "isClipped" -> isClipped = obj.optBoolean(key, false)
                "clipPath" -> clipPathJson = obj.optJSONArray(key)?.toString()
                "colorMatrix" -> colorMatrix = obj.optJSONArray(key)
                    ?.let { list -> List(list.length()) { list.optDouble(it).toFloat() } }
                "imageScale" -> imageScale = obj.optDouble(key, 1.0).toFloat()
                "blendMode" -> blendMode = obj.presentStringOrNull(key)
                "scrollSnap" -> scrollSnap = obj.presentStringOrNull(key)
                "isScrollTargetLayout" -> isScrollTargetLayout = obj.optBoolean(key, false)
                "navigationSubtitle" -> navigationSubtitle = obj.presentStringOrNull(key)
                "barBackground" -> barBackground = parseColor(obj.optJSONObject(key))
                "sheetBackground" -> sheetBackground = parseColor(obj.optJSONObject(key))
                "sheetCornerRadius" -> sheetCornerRadius = obj.optDouble(key).toFloat()
                "sheetOpenThrough" -> sheetOpenThrough = obj.optDouble(key).toFloat()
                "hidesScrollBackground" -> hidesScrollBackground = obj.optBoolean(key, false)
                "rotationX" -> turn = turn.copy(rotationX = obj.optDouble(key, 0.0).toFloat())
                "rotationY" -> turn = turn.copy(rotationY = obj.optDouble(key, 0.0).toFloat())
                "projection" -> turn = turn.copy(
                    projection = obj.optJSONArray(key)?.let { parts -> List(parts.length()) { parts.getDouble(it).toFloat() } },
                )
                "buttonBorderShape" -> buttonBorderShape = obj.presentStringOrNull(key)
                "gridCellColumns" -> gridCellColumns = obj.optInt(key, 1).coerceAtLeast(1)
                "gridColumnAlignment" -> gridColumnAlignment = obj.presentStringOrNull(key)
                "gridCellAnchorX" -> gridCellAnchorX = obj.optDouble(key).toFloat()
                "gridCellAnchorY" -> gridCellAnchorY = obj.optDouble(key).toFloat()
                "gridCellUnsizedHorizontally" -> gridCellUnsizedHorizontally = obj.optBoolean(key, false)
                "gridCellUnsizedVertically" -> gridCellUnsizedVertically = obj.optBoolean(key, false)
                "shiftX" -> shiftX = obj.optDouble(key, 0.0).toFloat()
                "shiftY" -> shiftY = obj.optDouble(key, 0.0).toFloat()
                "collapses" -> collapses = obj.presentStringOrNull(key)
                "isMultiline" -> isMultiline = obj.optBoolean(key, false)
                "rotationDegrees" -> rotationDegrees = obj.optDouble(key).toFloat()
                "anchorX" -> anchorX = obj.optDouble(key).toFloat()
                "anchorY" -> anchorY = obj.optDouble(key).toFloat()
                "scaleX" -> scaleX = obj.optDouble(key).toFloat()
                "scaleY" -> scaleY = obj.optDouble(key).toFloat()
                "offsetX" -> offsetXDp = obj.optDouble(key).toFloat()
                "offsetY" -> offsetYDp = obj.optDouble(key).toFloat()
                "aspectRatio" -> aspectRatio = obj.optDouble(key).toFloat()
                "aspectRatioContentMode" -> aspectRatioContentMode = obj.presentStringOrNull(key)
                "measuresIdealHeight" -> measuresIdealHeight = obj.optBoolean(key, false)
                "fixedSizeHorizontal" -> fixedSizeHorizontal = obj.optBoolean(key, false)
                "fixedSizeVertical" -> fixedSizeVertical = obj.optBoolean(key, false)
                "webHTML" -> webHTML = obj.presentStringOrNull(key)
                "webBaseURL" -> webBaseURL = obj.presentStringOrNull(key)
                "webJavaScriptEnabled" -> webJavaScriptEnabled = obj.optBoolean(key, true)
                "layoutPriority" -> layoutPriority = obj.optDouble(key).toFloat()
                "ignoresSafeArea" -> ignoresSafeArea = obj.optBoolean(key, false)
                "safeAreaEdges" -> safeAreaEdges = obj.optInt(key, ALL_EDGES)
                "progressViewStyle" -> progressViewStyle = obj.presentStringOrNull(key)
                "blurRadius" -> blurRadiusDp = obj.optDouble(key).toFloat()
                "glassEffect" -> glassEffect = obj.optBoolean(key, false)
                "columnVisibility" -> columnVisibility = obj.presentStringOrNull(key)
                "sidebarWidth" -> sidebarWidthDp = obj.optDouble(key).toFloat()
                "isMask" -> isMask = obj.optBoolean(key, false)
                "stackSizedBy" -> stackSizedBy = obj.presentStringOrNull(key)
                "windowSceneID" -> windowSceneID = obj.presentStringOrNull(key)
                "matchedGeometryID" -> matchedGeometryID = obj.presentStringOrNull(key)
                // Side-table flags
                "nativeControl" -> nativeControl = obj.presentStringOrNull(key)
                "preferredColorScheme" -> preferredScheme = obj.presentStringOrNull(key)
                "layoutHeights" -> layoutHeightsArr = obj.optJSONArray(key)
                "placedHeight" -> placedHeight = obj.optDouble(key)
                "askedSizes" -> askedSizesArr = obj.optJSONArray(key)
                "sheetDetent" -> sheetDetent = obj.optDouble(key)
                "hiddenSystemBars" -> hiddenSystemBars = obj.optInt(key)
                "minLines" -> minLinesVal = obj.optInt(key)
                "hidesWindowToolbar" -> hidesWindowToolbar = obj.optBoolean(key, false)
                "removesSidebarToggle" -> removesSidebarToggle = obj.optBoolean(key, false)
                "coversWindow" -> coversWindow = obj.optBoolean(key, false)
                "confirmsDismissal" -> confirmsDismissal = obj.optBoolean(key, false)
                "fontSizeIsFixed" -> fontSizeIsFixed = obj.optBoolean(key, false)
                "takesFocusOnClick" -> takesFocusOnClick = obj.optBoolean(key, false)
                "isDrawnAsOne" -> isDrawnAsOne = obj.optBoolean(key, false)
                "truncationMode" -> truncationMode = obj.optString(key)
                "hidesSheetHandle" -> hidesSheetHandle = obj.optBoolean(key, false)
            }
        }

        val own = TepOwnTraits(
            nativeControl = nativeControl,
            colorScheme = preferredScheme,
            layoutHeights = layoutHeightsArr?.let(::tepLayoutHeights),
            slotHeights = if (!placedHeight.isNaN() || askedSizesArr != null) tepSlotHeights(placedHeight, askedSizesArr) else null,
            sheetDetent = if (!sheetDetent.isNaN()) sheetDetent.toFloat() else null,
            hiddenBars = hiddenSystemBars,
            minLines = maxOf(1, minLinesVal),
            removesSidebarToggle = removesSidebarToggle,
            coversWindow = coversWindow,
            confirmsDismissal = confirmsDismissal,
            hasFixedFont = fontSizeIsFixed,
            takesFocusOnClick = takesFocusOnClick,
            hidesSheetHandle = hidesSheetHandle,
            isDrawnAsOne = isDrawnAsOne,
            truncationMode = truncationMode,
        )
        if (own != DEFAULT_OWN_TRAITS) bars = bars.copy(own = own)
        if (!hidesWindowToolbar) menuBarHiders.remove(handle) else if (handle !in menuBarHiders) menuBarHiders[handle] = Unit
        if (!hidesTabBarFlag) tabBarHiders.remove(handle) else if (handle !in tabBarHiders) tabBarHiders[handle] = Unit

        return TepWidgetNode(
            handle = handle,
            kind = kind,
            text = text,
            title = title,
            placeholder = placeholder,
            subtitle = subtitle,
            materialIcon = materialIcon,
            isOn = isOn,
            hasDoubleValue = explicitHasDoubleValue ?: sawDoubleValue,
            doubleValue = doubleValue,
            rangeLower = rangeLower,
            rangeUpper = rangeUpper,
            hasRangeUpper = hasRangeUpper,
            stepValue = stepValue,
            hasStepValue = hasStepValue,
            sliderDetails = sliderDetails,
            urlString = urlString,
            isExpanded = isExpanded,
            buttonRole = buttonRole,
            minimumScaleFactor = minimumScaleFactor,
            submitLabel = submitLabel,
            isTextSelectable = isTextSelectable,
            interactiveDismissDisabled = interactiveDismissDisabled,
            scrollDismissesKeyboard = scrollDismissesKeyboard,
            scrollAnchors = scrollAnchors,
            scrollDisabled = scrollDisabled,
            textContentType = textContentType,
            listRowInsets = listRowInsets,
            listRowBackground = listRowBackground,
            listRowIndex = listRowIndex,
            listRowIsSelected = listRowIsSelected,
            hasLargeTitle = hasLargeTitle,
            hidesBackButton = hidesBackButton,
            alternatesRows = alternatesRows,
            isBordered = isBordered,
            listSectionSpacing = listSectionSpacing,
            minListRowHeight = minListRowHeight,
            hidesColumnHeaders = hidesColumnHeaders,
            navigationBarHidden = navigationBarHidden,
            sensoryFeedback = sensoryFeedback,
            sectionHasHeaderView = sectionHasHeaderView,
            sectionHasFooterView = sectionHasFooterView,
            sectionPart = sectionPart,
            reportsPosition = reportsPosition,
            controlSize = controlSize,
            buttonStyle = buttonStyle,
            toggleStyle = toggleStyle,
            pickerStyle = pickerStyle,
            textFieldStyle = textFieldStyle,
            listStyle = listStyle,
            tabViewStyle = tabViewStyle,
            bars = bars,
            gestureKind = gestureKind,
            fillsWhenOpened = fillsWhenOpened,
            gestureGoesFirst = gestureGoesFirst,
            foregroundPaint = foregroundPaint,
            nativeViewType = nativeViewType,
            nativeViewData = nativeViewData,
            spacingDp = spacingDp,
            minLengthDp = minLengthDp,
            padding = padding,
            paddingInsideBackground = paddingInsideBackground,
            paddingInsideFrame = paddingInsideFrame,
            frameHorizontalAlignment = frameHorizontalAlignment,
            frameVerticalAlignment = frameVerticalAlignment,
            toolbarPlacement = toolbarPlacement,
            widthDp = widthDp,
            heightDp = heightDp,
            minWidthDp = minWidthDp,
            maxWidthDp = maxWidthDp,
            minHeightDp = minHeightDp,
            maxHeightDp = maxHeightDp,
            fillMaxWidth = fillMaxWidth,
            fillMaxHeight = fillMaxHeight,
            horizontalAlignment = horizontalAlignment,
            verticalAlignment = verticalAlignment,
            alignment = alignment,
            textAlignment = textAlignment,
            scrollAxes = scrollAxes,
            fontSizeSp = fontSizeSp,
            fontTextStyle = fontTextStyle,
            fontWeightName = fontWeightName,
            isBold = isBoldFlag || fontWeightName in BOLD_FONT_WEIGHTS,
            isItalic = isItalic,
            isMonospaced = isMonospaced,
            fontFace = parsedFontFace ?: if (isSerifFlag) TepFontFace.serif else null,
            fontWidth = fontWidth,
            isMonospacedDigit = isMonospacedDigit,
            textRuns = textRuns,
            lineLimit = lineLimit,
            lineSpacingSp = lineSpacingSp,
            trackingSp = trackingSp,
            foregroundColor = foregroundColor,
            backgroundColor = backgroundColor,
            fillColor = fillColor,
            tintColor = tintColor,
            borderColor = borderColor,
            borderWidthDp = borderWidthDp,
            shapeKind = shapeKind,
            strokeColor = strokeColor,
            strokeWidthDp = strokeWidthDp,
            cornerRadiusDp = cornerRadiusDp,
            shadowColor = shadowColor,
            shadowRadiusDp = shadowRadiusDp,
            shadowXDp = shadowXDp,
            shadowYDp = shadowYDp,
            opacity = opacity,
            isDisabled = isDisabled,
            isFocused = isFocused,
            tracksFocus = tracksFocus,
            tracksPresses = tracksPresses,
            isSelected = isSelected,
            accessibilityLabel = accessibilityLabel,
            accessibilityHint = accessibilityHint,
            accessibilityValue = accessibilityValue,
            accessibilityHidden = accessibilityHidden,
            accessibilityIdentifier = accessibilityIdentifier,
            helpText = helpText,
            pointerStyle = pointerStyle,
            navigationTitle = navigationTitle,
            canGoBack = canGoBack,
            compactColumn = compactColumn,
            navigationDepth = navigationDepth,
            gridColumnCount = gridColumnCount,
            gridColumnSpecs = gridColumnSpecs,
            gridHorizontalSpacingDp = gridHorizontalSpacingDp,
            columnTitles = columnTitles,
            sortColumnIndex = sortColumnIndex,
            sortAscending = sortAscending,
            tableColumnWidths = tableColumnWidths,
            tableColumnMinWidths = tableColumnMinWidths,
            tableColumnIDs = tableColumnIDs,
            tableColumnTitles = tableColumnTitles,
            tableColumnShown = tableColumnShown,
            tableSelectionMode = tableSelectionMode,
            totalRowCount = totalRowCount,
            visibleRowStart = visibleRowStart,
            visibleRowEnd = visibleRowEnd,
            options = options,
            tabIcons = tabIcons,
            tabBadges = tabBadges,
            selectedIndex = selectedIndex,
            isPresented = isPresented,
            alertTitle = alertTitle,
            alertMessage = alertMessage,
            badgeText = badgeText,
            badgeProminence = badgeProminence,
            gradientStops = gradientStops,
            gradientStartX = gradientStartX,
            gradientStartY = gradientStartY,
            gradientEndX = gradientEndX,
            gradientEndY = gradientEndY,
            canvasCommands = canvasCommands,
            unbuiltRows = unbuiltRows,
            imageDataBase64 = imageDataBase64,
            imageName = imageName,
            imageResizable = imageResizable,
            imageContentMode = imageContentMode,
            imagePointWidthDp = imagePointWidthDp,
            imagePointHeightDp = imagePointHeightDp,
            imageInterpolation = imageInterpolation,
            isTemplateImage = isTemplateImage,
            imageResizing = imageResizing,
            animationName = animationName,
            transitionName = transitionName,
            dragPayload = dragPayload,
            acceptsDrop = acceptsDrop,
            isMovable = isMovable,
            commandMenuRole = commandMenuRole,
            windowTabs = windowTabs,
            acceleratorKey = acceleratorKey,
            acceleratorModifiers = acceleratorModifiers,
            keyboardType = keyboardType,
            autocapitalization = autocapitalization,
            autocorrectionDisabled = autocorrectionDisabled,
            detentFractions = detentFractions,
            detentHeights = detentHeights,
            separators = separators,
            listIndex = listIndex,
            listRowSpacing = listRowSpacing,
            accessibilitySortPriority = accessibilitySortPriority,
            layoutDirection = layoutDirection,
            accessibilityTraits = accessibilityTraits,
            textSelection = textSelection,
            accessibilityActions = accessibilityActions,
            accessibilityChildren = accessibilityChildren,
            allowsHitTesting = allowsHitTesting,
            isClipped = isClipped,
            clipPathJson = clipPathJson,
            colorMatrix = colorMatrix,
            imageScale = imageScale,
            blendMode = blendMode,
            scrollSnap = scrollSnap,
            isScrollTargetLayout = isScrollTargetLayout,
            navigationSubtitle = navigationSubtitle,
            barBackground = barBackground,
            sheetBackground = sheetBackground,
            sheetCornerRadius = sheetCornerRadius,
            sheetOpenThrough = sheetOpenThrough,
            hidesScrollBackground = hidesScrollBackground,
            turn = turn,
            buttonBorderShape = buttonBorderShape,
            gridCellColumns = gridCellColumns,
            gridColumnAlignment = gridColumnAlignment,
            gridCellAnchorX = gridCellAnchorX,
            gridCellAnchorY = gridCellAnchorY,
            gridCellUnsizedHorizontally = gridCellUnsizedHorizontally,
            gridCellUnsizedVertically = gridCellUnsizedVertically,
            shiftX = shiftX,
            shiftY = shiftY,
            collapses = collapses,
            isMultiline = isMultiline,
            rotationDegrees = rotationDegrees,
            anchorX = anchorX,
            anchorY = anchorY,
            scaleX = scaleX,
            scaleY = scaleY,
            offsetXDp = offsetXDp,
            offsetYDp = offsetYDp,
            aspectRatio = aspectRatio,
            aspectRatioContentMode = aspectRatioContentMode,
            measuresIdealHeight = measuresIdealHeight,
            fixedSizeHorizontal = fixedSizeHorizontal,
            fixedSizeVertical = fixedSizeVertical,
            webHTML = webHTML,
            webBaseURL = webBaseURL,
            webJavaScriptEnabled = webJavaScriptEnabled,
            layoutPriority = layoutPriority,
            ignoredSafeEdges = if (ignoresSafeArea) safeAreaEdges else 0,
            progressViewStyle = progressViewStyle,
            blurRadiusDp = blurRadiusDp,
            glassEffect = glassEffect,
            columnVisibility = columnVisibility,
            sidebarWidthDp = sidebarWidthDp,
            isMask = isMask,
            stackSizedBy = stackSizedBy,
            windowSceneID = windowSceneID,
            matchedGeometryID = matchedGeometryID,
            children = existingChildren,
        )
    }

    private fun parseTextRuns(runs: org.json.JSONArray?): List<TepTextRun> {
        if (runs == null) return emptyList()
        return List(runs.length()) { index ->
            val run = runs.getJSONObject(index)
            fun number(name: String) = if (run.has(name)) run.getDouble(name).toFloat() else null
            TepTextRun(
                text = run.getString("text"),
                fontTextStyle = run.optStringOrNull("fontTextStyle"),
                fontSizeSp = number("fontSize"),
                isFixedSize = run.optBoolean("fontSizeIsFixed"),
                fontWeight = run.optStringOrNull("fontWeight"),
                isItalic = if (run.has("isItalic")) run.getBoolean("isItalic") else null,
                isMonospaced = run.optBoolean("isMonospaced", false),
                isSerif = run.optBoolean("isSerif", false),
                face = TepFontFace(run.optJSONObject("fontFace")),
                fontWidth = run.optDouble("fontWidth", 0.0).toFloat(),
                smallCaps = run.optStringOrNull("smallCaps"),
                foreground = parseColor(run.optJSONObject("foreground")),
                background = parseColor(run.optJSONObject("background")),
                isUnderlined = run.optBoolean("isUnderlined", false),
                isStruckThrough = run.optBoolean("isStruckThrough", false),
                trackingSp = number("tracking"),
                baselineOffsetSp = number("baselineOffset"),
                link = run.optStringOrNull("link"),
                language = run.optStringOrNull("language"),
                materialIcon = run.optStringOrNull("materialIcon"),
                imageName = run.optStringOrNull("imageName"),
                imageWidth = number("imageWidth"),
                imageHeight = number("imageHeight"),
                paint = run.optJSONObject("paint")?.toString(),
            )
        }
    }

    private fun parseWindowTabs(obj: JSONObject?): TepWindowTabs? {
        if (obj == null) return null
        val tabsArray = obj.optJSONArray("tabs")
        val tabs = if (tabsArray != null) {
            List(tabsArray.length()) { index ->
                val item = tabsArray.getJSONObject(index)
                TepWindowTab(
                    key = item.getString("key"),
                    title = item.getString("title"),
                    isClosable = item.optBoolean("isClosable", true),
                )
            }
        } else {
            emptyList()
        }
        return TepWindowTabs(
            tabs = tabs,
            selected = obj.optStringOrNull("selected"),
            canAdd = obj.optBoolean("canAdd", false),
            canMove = obj.optBoolean("canMove", false),
            canTearOff = obj.optBoolean("canTearOff", false),
            hasMenus = obj.optBoolean("hasMenus", false),
            menuOf = obj.optStringOrNull("menuOf"),
        )
    }

    private fun parseColor(obj: JSONObject?): TepColor? {
        if (obj == null) return null
        val fallback = Color(
            red = obj.optDouble("r", 0.0).toFloat().coerceIn(0f, 1f),
            green = obj.optDouble("g", 0.0).toFloat().coerceIn(0f, 1f),
            blue = obj.optDouble("b", 0.0).toFloat().coerceIn(0f, 1f),
            alpha = obj.optDouble("a", 1.0).toFloat().coerceIn(0f, 1f),
        )
        return TepColor(
            fallback = fallback,
            semantic = obj.optStringOrNull("semantic"),
        )
    }

}

internal fun JSONObject.optStringOrNull(key: String): String? =
    if (has(key) && !isNull(key)) optString(key) else null

/** Single-lookup variant for a key already known to exist in this object. */
private fun JSONObject.presentStringOrNull(key: String): String? {
    val value = opt(key)
    return if (value == null || value === JSONObject.NULL) null else value.toString()
}

private val BOLD_FONT_WEIGHTS = setOf("bold", "semibold", "heavy", "black")
private val DEFAULT_OWN_TRAITS = TepOwnTraits()
private val DEFAULT_BARS = TepBars()
private val DEFAULT_SCROLL_ANCHORS = TepScrollAnchors()
private val DEFAULT_TURN = TepTurn()
private val DEFAULT_SEPARATORS = TepRowSeparators()
private val DEFAULT_LIST_INDEX = TepListIndex()

/** What only some widgets have. A part of the widget, so that a change of it composes that widget alone. */
data class TepOwnTraits(
    /** The name that the view has by `.nativeControl`. */
    val nativeControl: String? = null,
    /** `dark` or `light` for a sheet whose content asks for it, and for a part of the window with its own. */
    val colorScheme: String? = null,
    /** Of a layout that asked for the height it is offered, and of a slot whose view got or is asked one. */
    val layoutHeights: TepLayoutHeights? = null,
    val slotHeights: TepSlotHeights? = null,
    /** What `presentationDetents(_:selection:)` says a sheet's height is now: a part of the screen if at most 1, or dp. */
    val sheetDetent: Float? = null,
    /** The system's bars that the view hides: 1 the status bar, 2 the navigation bar. */
    val hiddenBars: Int = 0,
    /** How many lines of room a text has at least. */
    val minLines: Int = 1,
    /** Of a split view: `.toolbar(removing: .sidebarToggle)`. */
    val removesSidebarToggle: Boolean = false,
    /** Of a sheet that fills its window and that only the app closes (`.fullScreenCover`). */
    val coversWindow: Boolean = false,
    /** Of a sheet: `.dismissalConfirmationDialog` asks before the person closes it. */
    val confirmsDismissal: Boolean = false,
    /** Whether `fontSizeSp` stays when the person sets up larger text. */
    val hasFixedFont: Boolean = false,
    /** Of a `.focusable()` view. */
    val takesFocusOnClick: Boolean = false,
    val hidesSheetHandle: Boolean = false,
    /** It fades as one, and not each of its parts. */
    val isDrawnAsOne: Boolean = false,
    /** Of a text: "head" or "middle", where it isn't shortened at its end. */
    val truncationMode: String? = null,
)

/** What a tab view, the bar of a page and a search field are told about how they look. */
data class TepBars(
    val pageDots: String? = null,
    /** The titles above the tabs of a sidebar: empty where there is none, blank for a gap. */
    val tabSections: List<String> = emptyList(),
    /** What the children after the page are, such as "header" or "actions:2". */
    val tabParts: List<String> = emptyList(),
    val prefersTabSidebar: Boolean = false,
    val tabBarMinimizes: String? = null,
    val barMinimizes: String? = null,
    val titleAlignment: String? = null,
    val isSearchMinimized: Boolean = false,
    /** The color of a bar's title and buttons, and otherwise the scheme they are for. */
    val foreground: TepColor? = null,
    val colorScheme: String? = null,
    /** Of a picker: its radio buttons are side by side. */
    val hasRadiosInRow: Boolean = false,
    /** The tab bar goes away while this view shows. */
    val hidesTabBar: Boolean = false,
    /** Of a button or toggle in a menu: the menu stays open. */
    val keepsMenuOpen: Boolean = false,
    /** Of a date picker: its calendar is in place. */
    val showsCalendar: Boolean = false,
    /** Of a page that grows out of a view, and of that view, which it shrinks back to. */
    val zoomID: String? = null,
    /** A swipe from the side that starts in this view is not the system's Back. */
    val keepsSideGestures: Boolean = false,
    val isFocusSection: Boolean = false,
    /** Of the controls in a view, too. */
    val hidesFocusEffect: Boolean = false,
    /** The page of this view shows no items with the placement `bottomBar`. */
    val hidesBottomBar: Boolean = false,
    /** Of a text: each paragraph starts at the side where its own writing does. */
    val alignsByWriting: Boolean = false,
    /** Of a sheet in a wide window, in dp; 0 is the size of the content. */
    val sheetWidth: Float? = null,
    val sheetHeight: Float? = null,
    val bottomBarMinimizes: String? = null,
    /** Of a scroll view: what is beyond its edges shows too. */
    val showsOverflow: Boolean = false,
    /** Of what is in a popover: also a narrow window shows it as one, and not as a sheet. */
    val keepsPopover: Boolean = false,
    /** Of a text, by its name in CSS. */
    val smallCaps: String? = null,
    val own: TepOwnTraits = DEFAULT_OWN_TRAITS,
) {
    constructor(obj: JSONObject, foreground: TepColor?) : this(
        obj.optStringOrNull("pageDots"), obj.strings("tabSections"), obj.strings("tabParts"), obj.optBoolean("prefersTabSidebar"),
        obj.optStringOrNull("tabBarMinimizes"), obj.optStringOrNull("barMinimizes"), obj.optStringOrNull("titleAlignment"),
        obj.optBoolean("isSearchMinimized"), foreground, obj.optStringOrNull("barColorScheme"),
        obj.optBoolean("hasRadiosInRow"), obj.optBoolean("hidesTabBar"), obj.optBoolean("keepsMenuOpen"), obj.optBoolean("showsCalendar"),
        obj.optStringOrNull("zoomID"), obj.optBoolean("keepsSideGestures"), obj.optBoolean("isFocusSection"),
        obj.optBoolean("hidesFocusEffect"), obj.optBoolean("hidesBottomBar"),
        obj.optBoolean("alignsByWriting"),
        if (obj.has("sheetWidth")) obj.optDouble("sheetWidth").toFloat() else null,
        if (obj.has("sheetHeight")) obj.optDouble("sheetHeight").toFloat() else null,
        obj.optStringOrNull("bottomBarMinimizes"), obj.optBoolean("scrollShowsOverflow"),
    )

    private companion object {
        fun JSONObject.strings(name: String): List<String> =
            optJSONArray(name)?.let { array -> List(array.length()) { array.getString(it) } }.orEmpty()
    }
}

/** How a view is turned in space, in degrees, and a matrix of three by three that it is drawn through, row by row. */
data class TepTurn(val rotationX: Float = 0f, val rotationY: Float = 0f, val projection: List<Float>? = null) {
    constructor(obj: JSONObject) : this(
        obj.optDouble("rotationX", 0.0).toFloat(), obj.optDouble("rotationY", 0.0).toFloat(),
        obj.optJSONArray("projection")?.let { parts -> List(parts.length()) { parts.getDouble(it).toFloat() } },
    )
}

/** Where a scroll view starts, where it stays as sizes change, and where content is that is smaller; from 0 to 1. Also what
 * of a view stops at the same part of the scroll view, and how often its bars were asked to show. */
data class TepScrollAnchors(
    val startX: Double? = null, val startY: Double? = null,
    val heldX: Double? = null, val heldY: Double? = null,
    val alignX: Double? = null, val alignY: Double? = null,
    val snapX: Double? = null, val snapY: Double? = null, val snapsByOne: Boolean = false,
    val barFlashes: Int = 0, val locksAxis: Boolean = false,
) {
    constructor(obj: JSONObject) : this(
        obj.place("scrollAnchorX"), obj.place("scrollAnchorY"), obj.place("scrollSizeAnchorX"), obj.place("scrollSizeAnchorY"),
        obj.place("scrollAlignmentX"), obj.place("scrollAlignmentY"),
        obj.place("scrollSnapX"), obj.place("scrollSnapY"), obj.optBoolean("scrollSnapsByOne", false), obj.optInt("scrollBarFlashes", 0),
        obj.optBoolean("scrollLocksAxis", false),
    )

    private companion object {
        fun JSONObject.place(name: String): Double? = if (has(name)) getDouble(name) else null
    }
}

/** The text to drag, or null if the view can't be dragged now. */
internal class TepDragAnswer(val text: String?, val picture: TepDragPicture? = null)

/** A PNG in base 64 to show under the finger, and its size in points. */
internal class TepDragPicture(val image: String, val width: Float, val height: Float)

internal const val ALL_EDGES = 15
