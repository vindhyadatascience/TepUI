/// Opaque handle identifying a live native widget managed by a `DesktopBackend`.
package struct WidgetHandle: Hashable, Sendable, CustomStringConvertible {
    public let rawValue: UInt64

    public init(rawValue: UInt64) {
        self.rawValue = rawValue
    }

    public var description: String { "Widget#\(rawValue)" }
}

/// Semantic kind of a native widget managed by a desktop or mobile backend.
package enum WidgetKind: String, Equatable, Hashable, Sendable {
    // Leaf controls
    case text
    case button
    case toggle
    case textField
    case secureField
    case textEditor
    case slider
    case stepper
    case link
    case image
    case progress
    case gauge
    case divider
    case spacer
    case color
    case shape
    case linearGradient
    case radialGradient
    case canvas
    case webView
    case videoPlayer
    case nativeHost
    case picker
    case datePicker
    case colorPicker
    case contentUnavailable

    // Layout & containers
    case vStack
    case hStack
    case zStack
    case grid
    case gridRow
    case lazyVGrid
    case lazyHGrid
    case scrollView
    case list
    case table
    case tableRow
    case form
    case section
    case disclosureGroup
    case groupBox
    case menu
    case group

    // Adaptive navigation & desktop/mobile chrome
    case navigationStack
    case navigationSplitView
    case navigationLink
    case hSplitView
    case vSplitView
    case inspector
    case searchBar
    case swipeActions
    case tabView
    case toolbar
    case window
    case sheet
    case popover
    case alert
    case confirmationDialog
    case contextMenu
}

/// Keyboard shortcut descriptor attached to a widget or menu command.
package struct KeyboardShortcutDescriptor: Equatable, Hashable, Sendable {
    public var key: String
    public var modifiers: EventModifiers

    public init(key: String, modifiers: EventModifiers = .command) {
        self.key = key
        self.modifiers = modifiers
    }
}

/// Event modifier keys matching SwiftUI's `EventModifiers`.
public struct EventModifiers: OptionSet, Equatable, Hashable, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let shift = EventModifiers(rawValue: 1 << 0)
    public static let control = EventModifiers(rawValue: 1 << 1)
    public static let option = EventModifiers(rawValue: 1 << 2)
    public static let command = EventModifiers(rawValue: 1 << 3)
    /// In the shortcuts of no other system.
    public static let capsLock = EventModifiers(rawValue: 1 << 4)
    public static let numericPad = EventModifiers(rawValue: 1 << 5)
    public static let all: EventModifiers = [.shift, .control, .option, .command, .capsLock, .numericPad]
}

/// Equatable snapshot of a widget's visual and semantic properties.
/// The reconciler compares consecutive `WidgetDescriptor` values so native backends
/// are only mutated when visual properties actually change.
///
/// The properties live in a shared, copy-on-write `Values` box: a `WidgetProperties` is one
/// reference wide, so building and passing them does not put kilobytes on the stack in every
/// `_reconcile` frame (deep view trees overflowed a 1 MB main-thread stack in debug builds),
/// and copies are free until one is changed. Read and write the properties directly
/// (`props.text = "Hi"`); `values` gives the whole value.
@dynamicMemberLookup
package struct WidgetProperties: Equatable, Hashable, Sendable {
    public struct Values: Equatable, Hashable, Sendable {
        public var text: String?
        /// The parts of `text`, if they differ in style or some are links.
        public var textRuns: [TextRun]?
        public var title: String?
        public var placeholder: String?
        public var systemImage: String?
        public var isOn: Bool?
        public var doubleValue: Double?
        public var rangeLower: Double?
        public var rangeUpper: Double?
        public var stepValue: Double?
        public var sliderDetails: SliderDetails?
        public var urlString: String?
        public var isExpanded: Bool?
        /// A Section whose first child is its header view (`Section { } header: { }`).
        /// Whether the first child of a section or a `DisclosureGroup`, or the last of a `GroupBox`, is its label.
        public var sectionHasHeaderView: Bool?
        /// The last child is a footer.
        public var sectionHasFooterView: Bool?
        /// A Section the user can collapse (`Section(_:isExpanded:)`): hosts draw a disclosure control.
        public var isCollapsible: Bool?
        public var buttonRole: String?
        public var subtitle: String?
        public var shapeKind: String?
        public var cornerRadius: Double?
        public var strokeColor: _ColorValue?
        public var strokeWidth: Double?
        public var gradientStops: [GradientStop]?
        public var gradientStart: UnitPoint?
        public var gradientEnd: UnitPoint?
        public var canvasCommands: [CanvasDrawCommand]?
        public var imageSource: ImageSource?
        public var imageData: Data?
        /// In place of `imageData`, for a host that takes pixels (`LargeImageDataTiming.asPixels`).
        public var imagePixels: CGImage?
        /// The size, in points, that encoded `imageData` is drawn at when its scale is not 1.
        public var imagePointWidth: Double?
        public var imagePointHeight: Double?
        public var imageContentMode: String?
        /// Sampling quality from `Image.interpolation(_:)` or `CGImage.shouldInterpolate`:
        /// "none" (nearest-neighbor), "low", "medium", or "high".
        public var imageInterpolation: String?
        public var imageResizing: ImageResizing?
        /// Whether the image is drawn as a shape in the foreground color.
        public var isTemplateImage: Bool?
        public var nativeViewType: String?
        /// For `nativeHost`: what its factory gets to show.
        public var nativeViewData: [String: String]?
        /// Which gesture wrapper a `.group` widget represents: "tap", "longPress", or "refresh".
        /// Backends need it because all three share `.group` and an action.
        public var gestureKind: String?
        /// `.highPriorityGesture`: the wrapper gets touches before the views in it, and takes them away
        /// from those once it has recognized its gesture.
        public var gestureGoesFirst: Bool?
        /// A custom `Layout`'s subview slot: the host lays its content out at its ideal height
        /// (unbounded, as when a layout proposes only a width) and reports that size.
        public var measuresIdealHeight: Bool?
        /// Of such a slot: the height that the layout placed its view with, if that isn't the ideal one. The view
        /// is laid out in it, and the host still reports the ideal height.
        public var placedHeight: Double?
        /// Of such a slot: the other sizes that the layout asked its view about. The host measures the view at each and
        /// tells the answers (`setSizeAnswered`), in any order, and again when one changes.
        public var askedSizes: [AskedSize]?
        /// Of the container of a custom `Layout` that asked for the height it is offered: the host reports that
        /// height with the container's width, 0 if it is unlimited.
        public var layoutHeights: LayoutHeights?
        /// A `GeometryReader` container: accepts parent-offered space without adopting its child's
        /// minimum size, preventing layout feedback loops on toolkits whose size requests raise
        /// ancestor minimums.
        public var ignoresChildMinSize: Bool?
        /// A `.group` that stands in for rows a lazy container has not built (`LazyRowsSpan`).
        public var lazyRows: LazyRowsSpan?
        public var dragPayload: String?
        /// An item that others can be dropped on to take its place. Hosts show which one that is.
        public var movableRow: _MovableRow?
        /// A row that things can be dropped before and after, or on.
        public var rowDrop: _RowDrop?
        public var acceptsDrop: Bool?
        public var selectedIndex: Int?
        /// For a `List` with a `Set` selection: which of its tagged rows are selected. Rows with a
        /// `listRowIndex` say it themselves. Each index the host reports is added or taken out;
        /// -1 empties the selection, and -2 selects all.
        public var selectedIndices: [Int]?
        public var options: [String]?
        public var tabIcons: [String]?
        public var tabBadges: [String]?
        public var canGoBack: Bool?
        public var navigationDepth: Int?
        public var columnVisibility: String?
        /// Set by `.toolbar(removing: .sidebarToggle)` in a sidebar.
        public var removesSidebarToggle: Bool?
        public var sortColumnIndex: Int?
        public var sortAscending: Bool?
        public var gridColumnCount: Int?
        /// LazyVGrid columns / LazyHGrid rows: "fixed:<size>", "flexible:<min>:<max>" or
        /// "adaptive:<min>:<max>" (max may be "inf").
        public var gridColumnSpecs: [String]?
        /// Grid: spacing between columns when it differs from `spacing` (between rows).
        public var gridHorizontalSpacing: Double?
        public var spacing: Double?
        public var horizontalAlignment: HorizontalAlignment?
        public var verticalAlignment: VerticalAlignment?
        public var alignment: Alignment?
        public var scrollAxes: Axis.Set?
        public var color: _ColorValue?
        public var minLength: Double?

        // Modifier-applied properties
        public var padding: EdgeInsets?
        /// True when `.padding` was applied before `.background` (`Text("x").padding().background(.blue)`),
        /// so the background covers the padding, as in SwiftUI; false when applied after it.
        public var paddingInsideBackground: Bool?
        /// The padding is inside a fixed-size `.frame` (`.padding().frame(width:)`), not around it.
        public var paddingInsideFrame: Bool?
        /// Set on the views of a `.toolbar`: the `ToolbarItemPlacement` raw value of their item
        /// (`automatic` for views not wrapped in a ToolbarItem).
        public var toolbarPlacement: String?
        /// A window's `.commands`: the stack holding the menus and content (`_CommandMenuHost`).
        public var hostsCommandMenus: Bool?
        /// A `.menu` that is one of the window's command menus (menu bar item), not a `Menu` view.
        public var isCommandMenu: Bool?
        /// Of a command menu that is a `MenuBarExtra`: hosts show it in the system's bar where there is one.
        public var menuBarExtra: MenuBarExtraTraits?
        public var frame: FrameConstraints?
        public var font: Font?
        public var foregroundColor: _ColorValue?
        /// What a text or a symbol is painted with in place of `foregroundColor`, which is then its first color.
        public var foregroundPaint: ForegroundPaint?
        /// Of the style, for a text or a symbol, which show it as their shadow. Hosts never see it.
        var foregroundShadow: ShadowStyle?
        public var backgroundColor: _ColorValue?
        public var tintColor: _ColorValue?
        public var borderColor: _ColorValue?
        public var borderWidth: Double?
        public var shadowColor: _ColorValue?
        public var shadowRadius: Double?
        public var shadowX: Double?
        public var shadowY: Double?
        public var animationName: String?
        /// How large a symbol is, compared to its usual size.
        public var imageScale: Double?
        /// A `BlendMode`.
        public var blendMode: String?
        public var navigationSubtitle: String?
        /// The color of the navigation bar above this view, and of the sheet it is in.
        public var barBackground: _ColorValue?
        /// The color of that bar's title and buttons, and otherwise the scheme they are for, "dark" or "light".
        public var barForeground: _ColorValue?
        public var barColorScheme: String?
        public var sheetBackground: _ColorValue?
        public var sheetCornerRadius: Double?
        /// How high a sheet can be for the page behind it to be used: a part of the screen if at most 1, or points.
        public var sheetOpenThrough: Double?
        /// A popover around this stays one where there is little room.
        public var keepsPopover: Bool?
        /// The height the sheet has now, in the same way.
        public var sheetDetent: Double?
        public var hidesSheetHandle: Bool?
        /// `HiddenBars`, for as long as the widget shows.
        public var hiddenSystemBars: Int?
        /// For a list, form or text editor: it shows what is behind it.
        public var hidesScrollBackground: Bool?
        /// A `ButtonBorderShape`'s name.
        public var buttonBorderShape: String?
        /// Degrees around the horizontal and the vertical axis, in perspective.
        public var rotationX: Double?
        public var rotationY: Double?
        /// Draws the view through this, from its top left corner. For what isn't only moved, turned and scaled.
        public var projection: ProjectionTransform?
        public var colorEffects: [_ColorEffect]?
        /// For a view in a `gridRow`: how many columns it covers, its column's alignment and its own.
        public var gridCellColumns: Int?
        public var gridColumnAlignment: HorizontalAlignment?
        public var gridCellAnchor: UnitPoint?
        /// The directions in which it asks a grid for no room of its own.
        public var gridCellUnsizedAxes: Axis.Set?
        public var transitionName: String?
        /// Not for hosts: when the core animates the transition.
        public var transitionTiming: _TransitionTiming?
        /// How far from its place the view is, in parts of its own size. As `offsetX`, across is toward the trailing edge.
        public var shiftX: Double?
        public var shiftY: Double?
        /// "vertical" or "horizontal" for a view that has been removed and is still shown until its
        /// transition is over: it takes no room in that direction.
        public var collapses: String?
        public var opacity: Double?
        public var isDisabled: Bool?
        public var isFocused: Bool?
        /// `.focusable()`: Tab and a click give it the focus. `isFocused` alone can be the state of a control inside.
        public var isFocusable: Bool?
        /// Not for `interactions: .activate`: only the keyboard gives those the focus.
        public var takesFocusOnClick: Bool?
        /// For a button drawn by a style of the app: the host tells when it is pressed and released,
        /// with the handler of `setBoolChanged`.
        public var tracksPresses: Bool?
        public var isSelected: Bool?
        public var totalRowCount: Int?
        public var visibleRowStart: Int?
        public var visibleRowEnd: Int?
        public var columnTitles: [String]?
        /// Table: per shown column, `.width` (0 = shares the free width) and minimum width.
        public var tableColumnWidths: [Double]?
        public var tableColumnMinWidths: [Double]?
        /// Table with `columnCustomization:`: every customizable column and whether it's shown.
        public var tableColumnStates: [TableColumnState]?
        /// Table: "single" or "multiple" selection (nil: not selectable).
        public var tableSelectionMode: String?
        public var isBold: Bool?
        public var isItalic: Bool?
        public var isMonospacedDigit: Bool?
        public var lineLimit: Int?
        /// A text is at least as high as this many lines.
        public var minLines: Int?
        public var truncationMode: Text.TruncationMode?
        public var minimumScaleFactor: Double?
        /// On a sheet's content: the heights the sheet can have.
        public var presentationDetents: Set<PresentationDetent>?
        public var presentationSizing: PresentationSize?
        /// Controls inside don't show that they have the focus.
        public var hidesFocusEffect: Bool?
        public var lineSpacing: Double?
        /// `.tracking` / `.kerning`: extra space after each character, in points.
        public var tracking: Double?
        /// `.labelsHidden`: a control's `title` names it for assistive technologies only.
        public var labelsHidden: Bool?
        public var textAlignment: TextAlignment?
        public var buttonStyleName: String?
        public var controlSize: ControlSize?
        /// Set when the host should report where in its window this widget is.
        public var positionSources: [PositionSource]?
        public var submitLabel: SubmitLabel?
        public var isTextSelectable: Bool?
        public var interactiveDismissDisabled: Bool?
        /// On a `.sheet`: a `.dismissalConfirmationDialog` inside asks before user dismissal.
        public var confirmsDismissal: Bool?
        public var scrollDismissesKeyboard: ScrollDismissesKeyboardMode?
        public var textContentType: String?
        public var listRowBackground: _ColorValue?
        /// A row that is selected by its id: what its `List` calls it, and whether it is selected.
        public var listRowIndex: Int?
        public var listRowIsSelected: Bool?
        public var navigationBarHidden: Bool?
        /// On a view in a page: the page has no Back button. Keys and gestures still go back.
        public var hidesBackButton: Bool?
        /// For tables.
        public var hidesColumnHeaders: Bool?
        /// Between the sections of a list or form.
        public var listSectionSpacing: Double?
        /// The least height of a list's rows, instead of the host's own.
        public var minListRowHeight: Double?
        /// Of a list or table: every other row has a tint.
        public var alternatesRows: Bool?
        /// Of a table.
        public var isBordered: Bool?
        public var hasLargeTitle: Bool?
        public var sensoryFeedback: SensoryFeedbackRequest?
        /// `.menuIndicator(.hidden)`: the menu's label draws its own indicator (or none).
        public var menuIndicatorHidden: Bool?
        /// `ScrollView(showsIndicators: false)` / `.scrollIndicators(.hidden)`: scrolls without visible scroll bars.
        public var scrollIndicatorsHidden: Bool?
        /// The person can't scroll it, but the app still can.
        public var scrollDisabled: Bool?
        /// What reaches beyond a scroll view isn't cut.
        public var scrollShowsOverflow: Bool?
        /// `.defaultScrollAnchor(_:)`: where a scroll view starts, and stays as its content or its own
        /// size changes, until someone scrolls away from there.
        public var scrollAnchor: UnitPoint?
        /// Where it stays instead once it has started, if that is another place.
        public var scrollSizeAnchor: UnitPoint?
        /// Where content is that is smaller than its scroll view, along the axes that scroll.
        public var scrollAlignment: UnitPoint?
        /// Where a scroll view stops: "paging", or "aligned" to the views in a stack with `isScrollTargetLayout`.
        public var scrollSnap: String?
        /// The part of an "aligned" view that stops at the same part of the scroll view. Nil is its beginning.
        public var scrollSnapAnchor: UnitPoint?
        /// Whether one gesture gets to the next view at most.
        public var scrollSnapsByOne: Bool?
        /// Whether a drag in a scroll view that scrolls both ways keeps to the direction it starts in.
        public var scrollLocksAxis: Bool?
        /// How often the app has asked a scroll view or list to show its bars for a moment.
        public var scrollBarFlashes: Int?
        public var isScrollTargetLayout: Bool?
        public var toggleStyleName: String?
        public var textFieldStyleName: String?
        public var pickerStyleName: String?
        /// Radio buttons side by side.
        public var hasRadiosInRow: Bool?
        /// In a menu: the menu stays open when this is chosen.
        public var keepsMenuOpen: Bool?
        /// Of a date picker: its calendar is in place, without a button to open it.
        public var showsCalendar: Bool?
        public var listStyleName: String?
        public var tabViewStyleName: String?
        /// Whether a dot for each page shows, where `tabViewStyleName` is "page": "never", "always" or
        /// "background", on a background of their own.
        public var pageDots: String?
        /// Above which tabs a sidebar has which title: one for each tab, empty where there is none.
        /// A blank one ends a section without starting another.
        public var tabSections: [String]?
        /// What a sidebar of tabs shows besides them. The children after the page are these, in this
        /// order: "header", "footer", "bottomBar", and "actions:N" beside the title above tab N.
        public var tabParts: [String]?
        /// A tab view that can have a sidebar should have it.
        public var prefersTabSidebar: Bool?
        /// When a phone's tab bar goes away: "onScrollDown" or "onScrollUp".
        public var tabBarMinimizes: String?
        /// When a phone's navigation bar goes away: "onScrollDown" or "onScrollUp".
        public var barMinimizes: String?
        /// The same for the bar below a page.
        public var bottomBarMinimizes: String?
        /// Where the title of the page is in its bar: "leading" or "center".
        public var titleAlignment: String?
        /// The tab bar goes away while this view shows.
        public var hidesTabBar: Bool?
        public var hidesBottomBar: Bool?
        /// A stack or column whose size something in it asks for (`setGeometryChanged`), for a host that reports only what it is told to.
        public var reportsSize: Bool?
        /// A search field that is a button until it is used.
        public var isSearchMinimized: Bool?
        public var searchText: String?
        public var searchPrompt: String?
        public var badgeText: String?
        /// The raw value of a `BadgeProminence`, for a view with a badge.
        public var badgeProminence: String?
        public var navigationTitle: String?
        public var keyboardShortcut: KeyboardShortcutDescriptor?
        public var accessibilityLabel: String?
        public var accessibilityHint: String?
        public var accessibilityValue: String?
        public var accessibilityHidden: Bool?
        /// False when clicks and taps pass through the view (`.allowsHitTesting(false)`), and
        /// for everything inside it.
        public var allowsHitTesting: Bool?
        public var accessibilityIdentifier: String?
        public var helpText: String?
        /// The raw value of a `PointerStyle`: how the pointer looks over the view.
        public var pointerStyle: String?
        public var isPresented: Bool?
        /// A sheet as large as its window, which only the app closes (`.fullScreenCover`).
        public var coversWindow: Bool?
        /// An alert that was shown by code, not by a view (`NSAlert`, `UIAlertController`): it is above an open sheet, while
        /// an `.alert` outside of the sheet waits for it. It says nothing about how severe the alert is.
        public var isAboveSheets: Bool?
        /// `dark` or `light`, for a sheet whose content asks for one, and for the outermost widget of a part of the window
        /// that has a scheme of its own.
        public var preferredColorScheme: String?
        public var alertTitle: String?
        public var alertMessage: String?
        public var keyboardType: String?
        public var autocapitalization: String?
        public var isMultiline: Bool?
        /// Of a field with several lines: Return submits, and only Shift-Return begins a line.
        public var returnSubmits: Bool?
        public var rotationDegrees: Double?
        public var scaleX: Double?
        public var scaleY: Double?
        /// What rotation and scale leave in place; nil is the center.
        public var transformAnchor: UnitPoint?
        /// `.clipped()`: nothing is drawn outside the view's bounds.
        public var isClipped: Bool?
        /// `.clipShape` with an outline that isn't a box with round corners: nothing is drawn outside
        /// it. In points from the view's top left corner. Hosts that show it ignore `cornerRadius`.
        public var clipPath: [Path.Command]?
        /// The order of siblings in a `ZStack`; TepCore attaches them in that order.
        public var zIndex: Double?
        public var autocorrectionDisabled: Bool?
        public var offsetX: Double?
        public var offsetY: Double?
        public var aspectRatio: Double?
        public var aspectRatioContentMode: String?
        public var fixedSizeHorizontal: Bool?
        public var fixedSizeVertical: Bool?
        public var webHTML: String?
        public var webBaseURL: String?
        public var webJavaScriptEnabled: Bool?
        public var layoutPriority: Double?
        public var ignoresSafeArea: Bool?
        /// Which edges of it, as `Edge.Set.rawValue`.
        public var safeAreaEdges: Int?
        /// `ignoresSafeArea` with `.top` among its edges: the view may run up behind a hidden title bar.
        public var ignoresTopSafeArea: Bool?
        /// `.toolbar(.hidden, for: .windowToolbar)`: the window shows no title bar while this view is in it.
        public var hidesWindowToolbar: Bool?
        /// What this is in the section of a stack or grid.
        public var sectionPart: SectionPart?
        /// Tabs for the window's title bar (`.windowTabs`).
        public var windowTabs: WindowTabsDescriptor?
        public var progressViewStyleName: String?
        public var blurRadius: Double?
        public var glassEffect: Bool?
        /// Preferred sidebar width in points for `NavigationSplitView` (from `.navigationSplitViewColumnWidth` or SplitViewController shims).
        public var sidebarWidth: Double?
        /// `.listRowSeparator(.hidden)`: no line between a List row and the one above or below it.
        public var hidesSeparatorAbove: Bool?
        public var hidesSeparatorBelow: Bool?
        /// A `contextMenu` or `swipeActions` that has something in it, which is made when the host says that it opens.
        public var fillsWhenOpened: Bool?
        /// `.listRowSeparatorTint`: the color of the line above and below a List row.
        public var separatorTintAbove: _ColorValue?
        public var separatorTintBelow: _ColorValue?
        /// Of a section in a list: what stands for it in the index at the side.
        public var sectionIndexLabel: String?
        /// Of a list: whether it has no such index, though sections have labels.
        public var hidesSectionIndex: Bool?
        /// Of a list or a section in one: the space between its rows.
        public var listRowSpacing: Double?
        public var accessibilityTraits: AccessibilityTraits?
        /// 1 to 6, for a header.
        public var headingLevel: Int?
        /// Higher ones are read first.
        public var accessibilitySortPriority: Double?
        /// `.nativeControl`: under this name the app has registered what it does with the host's own control.
        public var nativeControl: String?
        /// The direction of this widget and what is in it, if not the app's.
        public var layoutDirection: LayoutDirection?
        public var accessibilityChildren: AccessibilityChildBehavior?
        public var accessibilityActions: [AccessibilityActionEntry]?
        public var textSelection: _TextSelectionLink?
        /// An editor whose text can have `textRuns`, now or later: some hosts need another widget for it.
        public var showsTextRuns: Bool = false
        /// `.listRowInsets`: the space around a List row's content, instead of the host's own.
        public var listRowInsets: EdgeInsets?
        /// The `NavigationSplitView` columns sent as children, in order, joined with "+":
        /// "sidebar+content+detail", "sidebar+detail", "content+detail" or "detail".
        public var splitColumns: String?
        /// Width of a three-column split's content column (its `.navigationSplitViewColumnWidth`).
        public var contentColumnWidth: Double?
        /// Which child of a split view shows where there is room for one. Its action goes back.
        public var compactColumn: Int?
        /// A ZStack standing for `.overlay` ("first": the modified view comes first) or
        /// `.background` ("last"): that child alone decides the stack's size, as in SwiftUI.
        public var stackSizedBy: String?
        /// For a stack: its last child isn't shown. The others are, where and as much as that one is opaque.
        public var isMask: Bool?
        /// Scene identifier for an auxiliary `Window(id:)` / `Settings` presentation.
        public var windowSceneID: String?
        /// Shared geometry transition group identifier from `.matchedGeometryEffect(id:in:)`.
        public var matchedGeometryID: String?
        /// What a page with `.navigationTransition(.zoom)` grows out of: the source has the first, the page the second.
        public var zoomSourceID: String?
        public var zoomPageID: String?
        /// The system's own gestures don't begin at the sides of this view.
        public var keepsSideGestures: Bool?
        /// `.compositingGroup()`: fades as one, and not each of its parts. Android asks; the other hosts always do it.
        public var isDrawnAsOne: Bool?
        /// The focus goes to the views in this one before those outside.
        public var isFocusSection: Bool?
        /// Of a text: each paragraph starts at the side where its own writing does.
        public var alignsByWriting: Bool?

        public init() {}
    }

    // Mutated only while uniquely referenced (see `mutate`), so sharing it is safe.
    private final class Storage: @unchecked Sendable {
        var values: Values
        init(_ values: Values) { self.values = values }

        /// Without the copy of all values that `values[keyPath:]` makes first: most of the time of an update.
        func value<T>(_ keyPath: KeyPath<Values, T>) -> T {
            withUnsafePointer(to: &values) { $0.pointer(to: keyPath)?.pointee ?? $0.pointee[keyPath: keyPath] }
        }

        func isEqual(to other: Storage) -> Bool {
            withUnsafePointer(to: &values) { own in withUnsafePointer(to: &other.values) { own.pointee == $0.pointee } }
        }
    }

    private static let empty = Storage(Values())
    private var storage: Storage

    public init() { storage = Self.empty }

    public init(_ values: Values) { storage = Storage(values) }

    public var values: Values {
        get { storage.values }
        set { mutate { $0 = newValue } }
    }

    public subscript<T>(dynamicMember keyPath: WritableKeyPath<Values, T>) -> T {
        get { storage.value(keyPath) }
        set { mutate { $0[keyPath: keyPath] = newValue } }
    }

    private mutating func mutate(_ change: (inout Values) -> Void) {
        if !isKnownUniquelyReferenced(&storage) { storage = Storage(storage.values) }
        change(&storage.values)
    }

    public static func == (lhs: WidgetProperties, rhs: WidgetProperties) -> Bool {
        lhs.storage === rhs.storage || lhs.storage.isEqual(to: rhs.storage)
    }

    public func hash(into hasher: inout Hasher) { hasher.combine(storage.values) }
}

package struct WidgetDescriptor: Equatable, Hashable, Sendable {
    public var kind: WidgetKind
    public var properties: WidgetProperties

    public init(kind: WidgetKind, properties: WidgetProperties = WidgetProperties()) {
        self.kind = kind
        self.properties = properties
    }
}

/// Structured pointer/touch gesture event delivered by native backends (GTK4, WinUI 3, Android)
/// for `DragGesture`, `MagnificationGesture`, `MagnifyGesture`, secondary-button drags, and scroll wheels.
package struct GestureEvent: Equatable, Hashable, Sendable {
    public enum Kind: String, Equatable, Hashable, Sendable {
        case drag
        case magnification
        case scrollWheel
        /// Something is dragged over a view that takes drops, to `x` and `y`.
        case drop
    }

    public enum Phase: String, Equatable, Hashable, Sendable {
        case changed
        case ended
        /// Something else took the touch, such as a scroll view: no `onEnded`.
        case cancelled
    }

    public enum PointerButton: String, Equatable, Hashable, Sendable {
        case primary
        case secondary
        case tertiary
    }

    public enum PointerInputKind: String, Equatable, Hashable, Sendable {
        case touch
        case mouse
        case stylus
        case eraser
    }

    public var kind: Kind
    public var phase: Phase
    public var startX: Double
    public var startY: Double
    public var x: Double
    public var y: Double
    public var scale: Double
    /// How far two fingers have turned, clockwise, in degrees.
    public var rotation: Double
    public var button: PointerButton
    public var pointerKind: PointerInputKind
    public var deltaX: Double
    public var deltaY: Double

    nonisolated public init(
        kind: Kind,
        phase: Phase,
        startX: Double = 0,
        startY: Double = 0,
        x: Double = 0,
        y: Double = 0,
        scale: Double = 1.0,
        rotation: Double = 0,
        button: PointerButton = .primary,
        pointerKind: PointerInputKind = .touch,
        deltaX: Double = 0,
        deltaY: Double = 0
    ) {
        self.kind = kind
        self.phase = phase
        self.startX = startX
        self.startY = startY
        self.x = x
        self.y = y
        self.scale = scale
        self.rotation = rotation
        self.button = button
        self.pointerKind = pointerKind
        self.deltaX = deltaX
        self.deltaY = deltaY
    }
}

/// Unified backend protocol implemented by `TepWinUI` (WinUI 3),
/// `TepGTK` (GTK4 + libadwaita), `TepAndroid` (Jetpack Compose / Material 3),
/// and `MockBackend` (headless test runner).
package typealias TepBackend = DesktopBackend

/// When a backend needs a large image's `imageData`. Its point size is always sent at once.
package struct MenuBarExtraTraits: Hashable, Sendable {
    /// The symbol of its label. Without one, hosts show the app's icon.
    public var systemImage: String?
    /// With `.menuBarExtraStyle(.window)`: the menu has only the button that opens the window, which a click on the icon presses.
    public var opensWindow: Bool
}

package enum LargeImageDataTiming: Sendable {
    /// With the widget: the image is encoded on the main thread, before it shows.
    case immediately
    /// In an update that follows: the image is encoded off the main thread.
    case later
    /// Never: the tree is only measured, not shown.
    case never
    /// With the widget, and not encoded: `imagePixels`, also for a small image. An animation shows one after the other.
    case asPixels
}

/// Rows of a lazily built `ForEach` that have no widgets: the ones before or after the rows that
/// do. The host gives the placeholder the height those rows would take and asks for the rows
/// that scroll into view (`setRowsNeeded`).
package struct LazyRowsSpan: Hashable, Sendable {
    /// Identifies the `ForEach`: its placeholders before and after the built rows share it.
    public var group: UInt64
    /// The rows this placeholder stands for.
    public var first: Int
    public var count: Int
    /// The rows that are built, how many widgets they are, and how many rows there are in all.
    public var builtFirst: Int
    public var builtCount: Int
    public var builtWidgets: Int
    public var total: Int
    /// Whether all rows are built as soon as the host asks for any. It should as the placeholder comes near the part
    /// that shows, not only when it is in it.
    public var isOfShortSection: Bool

    public init(group: UInt64, first: Int, count: Int, builtFirst: Int, builtCount: Int, builtWidgets: Int, total: Int, isOfShortSection: Bool = false) {
        self.isOfShortSection = isOfShortSection
        self.group = group
        self.first = first
        self.count = count
        self.builtFirst = builtFirst
        self.builtCount = builtCount
        self.builtWidgets = builtWidgets
        self.total = total
    }
}

@MainActor
package protocol DesktopBackend: AnyObject {
    var backendName: String { get }
    /// When an image widget needs the encoded data of a large image.
    var largeImageData: LargeImageDataTiming { get }
    /// Whether the host itself mirrors the transforms of a view that goes from right to left. If not, they come mirrored.
    var mirrorsTransforms: Bool { get }
    /// Whether the host calls the `setGeometryChanged` handler with laid-out sizes.
    var reportsLaidOutSizes: Bool { get }
    /// Whether the host calls the `setPositionChanged` handler of widgets with `positionSources`.
    var reportsPositions: Bool { get }
    /// Where in the widget the click, drop or hover being handled is, if the host knows.
    var eventLocation: CGPoint? { get }
    /// Whether the host shows `lazyRows` placeholders and calls the `setRowsNeeded` handler. If
    /// not, a `List` or `LazyVStack` builds all its rows.
    var buildsRowsLazily: Bool { get }
    /// How many rows it then builds before it knows which show: more than fit in most windows. Half as many again are
    /// built at once.
    var rowsBuiltFirst: Int { get }
    /// Whether it also does so in an `hStack`: with one placeholder after the views that are built, which asks for
    /// more as it comes near the part that shows. If not, a `LazyHStack` builds all its views.
    var buildsColumnsLazily: Bool { get }
    /// For a host that also does so for short sections (`LazyRowsSpan.isOfShortSection`): how many rows of sections an
    /// update builds before the others wait. Nil if short sections are built whole.
    var sectionRowsBuiltFirst: Int? { get }
    /// Whether the host shows a circle, and clips to one, in the middle of a view that isn't square. If
    /// not, it gets a canvas and a `clipPath`.
    var clipsToCircles: Bool { get }
    /// Whether the core animates `.transition`, and keeps a removed view until it has left. If not,
    /// the host does what it can with `transitionName`.
    var showsTransitionFrames: Bool { get }
    /// Where a widget is in its window as it is drawn now, if the core is to move views of the same matched geometry.
    /// Nil if the host does, or before it was laid out.
    func place(of handle: WidgetHandle) -> CGRect?
    /// Whether one tap on a row does the primary action of its menu, as on a phone. Elsewhere it
    /// takes two clicks, as one selects the row.
    var opensRowsOnTap: Bool { get }
    /// Whether the host calls the `setBoolChanged` handler of a `contextMenu` or `swipeActions` with `true` before it
    /// opens. Until then such a widget has `properties.fillsWhenOpened` and no second child, and right after it the
    /// children are there. If not, the content is made at once.
    var fillsWhenOpened: Bool { get }
    /// Whether it does the same for a `menu`, whose label is then its only child until it opens. A shortcut in it has to
    /// work before that.
    var fillsMenusWhenOpened: Bool { get }
    /// Whether the host writes the title of a `progress` widget beside it. If not, a text of its own does.
    var showsProgressTitles: Bool { get }
    /// How far a label's icon is from its title in a row of a `List` or `Form`, unless the app says.
    var rowLabelSpacing: CGFloat? { get }
    /// Whether the bar of a page says how many rows are selected while a list is edited. The list's `title` is what it says.
    var showsSelectionInBar: Bool { get }
    /// Whether a stack in a frame needs a group around it that has the frame, as the host's stacks
    /// can't place all their children together in a larger room.
    var boxesFramedStacks: Bool { get }
    /// The same for controls, which the host would else make as large as the frame.
    var boxesFramedControls: Bool { get }
    /// Whether `.aspectRatio(_, contentMode: .fit)` needs a group around the view, with the
    /// `gestureKind` "ratio", because the host's views can't take less than they are offered.
    var boxesFixedRatios: Bool { get }
    /// Whether a frame of fixed size around such a view, with its background, needs a widget of its own: the host's
    /// views have either the ratio or the frame.
    var boxesFramesOfRatios: Bool { get }

    /// Where the lines and characters of a text are that a canvas draws. Nil if the host can't say, and it is estimated.
    func layout(_ text: CanvasText) -> CanvasTextLayout?
    /// How large a text widget with this font shows it, in the units of the layout, in which a canvas draws.
    func shownSize(of font: Font) -> Double

    func createWidget(_ descriptor: WidgetDescriptor) -> WidgetHandle
    func updateWidget(_ handle: WidgetHandle, descriptor: WidgetDescriptor)
    func destroyWidget(_ handle: WidgetHandle)
    func setChildren(_ children: [WidgetHandle], of parent: WidgetHandle)
    func setRoot(_ handle: WidgetHandle?)

    // Interactive event callback registration (separated from Equatable WidgetDescriptor)
    func setAction(_ action: (@MainActor () -> Void)?, for handle: WidgetHandle)
    func setBoolChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle)
    func setTextChanged(_ handler: (@MainActor (String) -> Void)?, for handle: WidgetHandle)
    func setDoubleChanged(_ handler: (@MainActor (Double) -> Void)?, for handle: WidgetHandle)
    func setFocusChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle)
    /// What the window's views ask for with `.preferredColorScheme`, and those of what is in front, a sheet or the window.
    /// A sheet's own is also its `preferredColorScheme`.
    func setPreferredColorScheme(_ window: ColorScheme?, inFront: ColorScheme?)
    /// The title of the page that the window shows, which is then the window's name; nil if the page has none.
    func setPageTitle(_ title: String?)
    func setSelectionChanged(_ handler: (@MainActor (Int) -> Void)?, for handle: WidgetHandle)
    func setHoverChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle)
    func setLongPress(_ action: (@MainActor () -> Void)?, for handle: WidgetHandle)
    func setKeyPress(_ handler: (@MainActor (KeyPress) -> KeyPress.Result)?, for handle: WidgetHandle)
    func setDropReceived(_ handler: (@MainActor ([String]) -> Bool)?, for handle: WidgetHandle)
    func setGestureEvent(_ handler: (@MainActor (GestureEvent) -> Void)?, for handle: WidgetHandle)
    /// The host reports the laid-out size of a `.onGeometryChange` host (gestureKind "geometry").
    func setGeometryChanged(_ handler: (@MainActor (CGSize) -> Void)?, for handle: WidgetHandle)
    /// For the slot of a custom `Layout`: called with one of its `askedSizes`, and the size the view has when offered that.
    func setSizeAnswered(_ handler: (@MainActor (AskedSize, CGSize) -> Void)?, for handle: WidgetHandle)
    /// Whether a scroll view with "own" as its `scrollSnap` asks where to stop when it is let go, before it gets there.
    var asksWhereScrollsEnd: Bool { get }
    /// `handler` gets the offset at which the scroll view would stop, and its speed in points a second, and tells
    /// another offset, or nil to go on.
    func setScrollEnding(_ handler: (@MainActor (CGPoint, CGVector) -> CGPoint?)?, for handle: WidgetHandle)
    /// The host reports where a widget with `positionSources` is in its window, when that changes.
    func setPositionChanged(_ handler: (@MainActor (CGPoint) -> Void)?, for handle: WidgetHandle)
    /// A screen reader ran the action at this place in `accessibilityActions`. The flag is for
    /// `.adjustable`: whether to increment.
    func setAccessibilityAction(_ handler: (@MainActor (Int, Bool) -> Void)?, for handle: WidgetHandle)
    /// The person selected text or moved the cursor: start and end in UTF-16 units.
    func setTextSelectionChanged(_ handler: (@MainActor (Range<Int>) -> Void)?, for handle: WidgetHandle)
    /// The host reports the rows a `lazyRows` placeholder's `ForEach` should have built.
    func setRowsNeeded(_ handler: (@MainActor (Range<Int>) -> Void)?, for handle: WidgetHandle)
    /// What a `nativeHost` shows, where Swift makes the widgets. Called again with the same view.
    func setNativeView(_ nativeView: AnyObject, for handle: WidgetHandle)

    /// Scrolls the scrolling widgets around `handle` until it shows. The widget may have been made
    /// in this same update, so lay out first. With an anchor, that point of the widget goes to the
    /// same point of the visible area, as far as the content allows; without one, scroll as little
    /// as it takes. Animate if the update does.
    func scrollIntoView(_ handle: WidgetHandle, anchor: UnitPoint?, onlyClosest: Bool)

    func measureWidget(_ handle: WidgetHandle, proposal: ProposedViewSize) -> LayoutSize
    func scheduleFlush(_ callback: @escaping @MainActor () -> Void)
    /// Calls `show` on the main thread for each frame of the display, until this is called again with nil.
    /// A backend that can't do that returns false, and the core counts the time itself.
    func wantsFrames(_ show: (@MainActor () -> Void)?) -> Bool
}

package extension DesktopBackend {
    func wantsFrames(_ show: (@MainActor () -> Void)?) -> Bool { false }
    var largeImageData: LargeImageDataTiming { .immediately }
    var mirrorsTransforms: Bool { false }
    var reportsLaidOutSizes: Bool { false }
    var reportsPositions: Bool { false }
    var eventLocation: CGPoint? { nil }
    var buildsRowsLazily: Bool { false }
    var rowsBuiltFirst: Int { 40 }
    var buildsColumnsLazily: Bool { false }
    var sectionRowsBuiltFirst: Int? { nil }
    var clipsToCircles: Bool { true }
    var showsTransitionFrames: Bool { false }
    func place(of handle: WidgetHandle) -> CGRect? { nil }
    var opensRowsOnTap: Bool { false }
    var fillsWhenOpened: Bool { false }
    var fillsMenusWhenOpened: Bool { false }
    var showsProgressTitles: Bool { true }
    var rowLabelSpacing: CGFloat? { nil }
    var showsSelectionInBar: Bool { false }
    var boxesFramedStacks: Bool { false }
    var boxesFramedControls: Bool { false }
    var boxesFixedRatios: Bool { false }
    var boxesFramesOfRatios: Bool { false }
    func layout(_ text: CanvasText) -> CanvasTextLayout? { nil }
    func shownSize(of font: Font) -> Double { font.pointSize }
    func scrollIntoView(_ handle: WidgetHandle, anchor: UnitPoint?, onlyClosest: Bool) {}
    func setAction(_ action: (@MainActor () -> Void)?, for handle: WidgetHandle) {}
    func setBoolChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle) {}
    func setTextChanged(_ handler: (@MainActor (String) -> Void)?, for handle: WidgetHandle) {}
    func setDoubleChanged(_ handler: (@MainActor (Double) -> Void)?, for handle: WidgetHandle) {}
    func setFocusChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle) {}
    func setPreferredColorScheme(_ window: ColorScheme?, inFront: ColorScheme?) {}
    func setPageTitle(_ title: String?) {}
    func setSelectionChanged(_ handler: (@MainActor (Int) -> Void)?, for handle: WidgetHandle) {}
    func setHoverChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle) {}
    func setLongPress(_ action: (@MainActor () -> Void)?, for handle: WidgetHandle) {}
    func setKeyPress(_ handler: (@MainActor (KeyPress) -> KeyPress.Result)?, for handle: WidgetHandle) {}
    func setDropReceived(_ handler: (@MainActor ([String]) -> Bool)?, for handle: WidgetHandle) {}
    func setGestureEvent(_ handler: (@MainActor (GestureEvent) -> Void)?, for handle: WidgetHandle) {}
    func setGeometryChanged(_ handler: (@MainActor (CGSize) -> Void)?, for handle: WidgetHandle) {}
    func setSizeAnswered(_ handler: (@MainActor (AskedSize, CGSize) -> Void)?, for handle: WidgetHandle) {}
    var asksWhereScrollsEnd: Bool { false }
    func setScrollEnding(_ handler: (@MainActor (CGPoint, CGVector) -> CGPoint?)?, for handle: WidgetHandle) {}
    func setPositionChanged(_ handler: (@MainActor (CGPoint) -> Void)?, for handle: WidgetHandle) {}
    func setAccessibilityAction(_ handler: (@MainActor (Int, Bool) -> Void)?, for handle: WidgetHandle) {}
    func setRowsNeeded(_ handler: (@MainActor (Range<Int>) -> Void)?, for handle: WidgetHandle) {}
    func setTextSelectionChanged(_ handler: (@MainActor (Range<Int>) -> Void)?, for handle: WidgetHandle) {}
    func setNativeView(_ nativeView: AnyObject, for handle: WidgetHandle) {}
}

/// Baseline deterministic widget measurement estimator used by headless backends
/// and before native platform font metrics are attached.
package enum DefaultMetricEstimator {
    public static func estimate(descriptor: WidgetDescriptor, proposal: ProposedViewSize, textScale: Double = 1) -> LayoutSize {
        var size = estimateContent(descriptor: descriptor, proposal: proposal, textScale: textScale)
        if let width = descriptor.properties.frame?.width, width.isFinite { size.width = width }
        if let height = descriptor.properties.frame?.height, height.isFinite { size.height = height }
        return size
    }

    /// A title on one line, with an image before it.
    static func estimateLabel(title: String?, hasImage: Bool, font: Font?, textScale: Double = 1) -> LayoutSize {
        let fontSize = (font?.pointSize ?? Font.body.pointSize) * (font?.isFixedSize == true ? 1 : textScale)
        let text = Double((title ?? "").count) * (fontSize * 0.55)
        let image = hasImage ? fontSize * 1.2 + (text > 0 ? 8 : 0) : 0
        return LayoutSize(width: text + image, height: fontSize * 1.35)
    }

    private static func estimateContent(descriptor: WidgetDescriptor, proposal: ProposedViewSize, textScale: Double) -> LayoutSize {
        let fontSize = (descriptor.properties.font?.pointSize ?? Font.body.pointSize) * (descriptor.properties.font?.isFixedSize == true ? 1 : textScale)
        switch descriptor.kind {
        case .text:
            let count = Double((descriptor.properties.text ?? "").count)
            let idealW = count * (fontSize * 0.55)
            let idealH = fontSize * 1.35
            let w = min(idealW, proposal.width.map(Double.init) ?? idealW)
            return LayoutSize(width: w, height: idealH)
        case .button:
            let count = Double((descriptor.properties.title ?? "").count)
            return LayoutSize(width: max(44, count * (fontSize * 0.55) + 24), height: max(32, fontSize * 1.8))
        case .toggle:
            let count = Double((descriptor.properties.title ?? "").count)
            return LayoutSize(width: max(56, count * (fontSize * 0.55) + 52), height: 32)
        case .textField:
            let w = proposal.width.map(Double.init) ?? 180
            return LayoutSize(width: w.isFinite ? w : 180, height: 34)
        case .divider:
            let w = proposal.width.map(Double.init) ?? 100
            return LayoutSize(width: w.isFinite ? w : 100, height: 1)
        case .spacer:
            let minLen = descriptor.properties.minLength ?? 0
            let w = proposal.width.map(Double.init) ?? minLen
            let h = proposal.height.map(Double.init) ?? minLen
            return LayoutSize(
                width: w.isFinite ? max(minLen, w) : minLen,
                height: h.isFinite ? max(minLen, h) : minLen
            )
        case .color:
            return proposal.replacingUnspecifiedDimensions(by: LayoutSize(width: 10, height: 10))
        case .image:
            return LayoutSize(width: fontSize * 1.2, height: fontSize * 1.2)
        case .progress:
            return LayoutSize(width: 24, height: 24)
        default:
            return proposal.replacingUnspecifiedDimensions(by: LayoutSize(width: 0, height: 0))
        }
    }
}

/// `.accessibilityAction` or `.accessibilityAdjustableAction`. Equal if the host shows it the same
/// way: the reconciler gives the host the newest handler at every update.
package struct AccessibilityActionEntry: Hashable, @unchecked Sendable {
    public enum Kind: String, Hashable, Sendable { 
        case `default`, escape, magicTap, named, adjustable
        /// `.accessibilityScrollAction`: the flag says whether it goes forward.
        case scroll
        /// `.accessibilityFocused`: whether the view should have the screen reader's focus is in
        /// `name`, "true" or "false". The flag that comes back says whether it has it.
        case focus
    }

    public let kind: Kind
    public let name: String
    let handler: @MainActor (Bool) -> Void

    public static func == (a: Self, b: Self) -> Bool { a.kind == b.kind && a.name == b.name }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(kind)
        hasher.combine(name)
    }
}

extension WidgetProperties {
    /// The image as a file, also if the host was given its pixels.
    public var encodedImageData: Data? { self.imageData ?? self.imagePixels.flatMap { _tepEncodeCGImageToPNG($0) } }

    /// Assistive technologies skip what is inside: `.accessibilityElement(children: .ignore)` with
    /// a label. Without one there would be nothing to read.
    public var readsOnlyItsLabel: Bool {
        self.accessibilityChildren == .ignore && self.accessibilityLabel?.isEmpty == false
    }
}

package extension WidgetDescriptor {
    /// For hosts that show the title of every control: under `.labelsHidden()` it is moved to where
    /// only assistive technologies read it.
    var hidingLabel: WidgetDescriptor {
        guard properties.labelsHidden == true, let title = properties.title, !title.isEmpty,
              [.toggle, .picker, .stepper, .slider, .datePicker, .colorPicker].contains(kind) else { return self }
        var descriptor = self
        descriptor.properties.title = ""
        if properties.accessibilityLabel == nil { descriptor.properties.accessibilityLabel = title }
        return descriptor
    }
}

extension WidgetProperties.Values {
    /// What there is between lines beyond their natural height, in points: `.lineSpacing` and the font's `leading`.
    package var extraLineSpacing: Double? {
        let points = max(0, lineSpacing ?? 0) + (font?.extraLeading ?? 0)
        return points == 0 ? nil : points
    }
}

extension WidgetProperties {
    package var extraLineSpacing: Double? { storage.values.extraLineSpacing }
}
