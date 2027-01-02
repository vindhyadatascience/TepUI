import Foundation
import TepCore

// MARK: - Outbound Wire DTOs (Swift TepCore -> Kotlin Jetpack Compose)

package struct WireRGBA: Codable, Equatable, Sendable {
    public let r: Double
    public let g: Double
    public let b: Double
    public let a: Double
    public let semantic: String?

    /// Returns the wire semantic token for theme-dependent colors that should follow the
    /// host's Light/Dark `MaterialTheme.colorScheme` instead of the light-theme RGB fallback.
    public static func themeSemanticName(_ semantic: _ColorValue.Semantic) -> String? {
        switch semantic {
        case .primary, .secondary, .tertiary, .accent,
             .background, .secondaryBackground, .tertiaryBackground,
             .material, .separator:
            return semantic.rawValue
        default:
            return nil
        }
    }
}

/// A part of a text with a style of its own; what is absent is as in the rest of the widget.
/// A press on a `link` is sent back as `textChanged` with the link.
package struct WireTextRun: Codable, Equatable, Sendable {
    public let text: String
    public let fontTextStyle: String?
    public let fontSize: Double?
    /// True if that stays when the person sets up larger text.
    public let fontSizeIsFixed: Bool?
    public let fontWeight: String?
    public let isItalic: Bool?
    public let isMonospaced: Bool?
    public let isSerif: Bool?
    /// Below 0 for narrow letters, as in `Font.Width`.
    public let fontWidth: Double?
    public let smallCaps: String?
    public let fontFace: FontFace?
    public let foreground: WireRGBA?
    public let paint: ForegroundPaint?
    public let background: WireRGBA?
    public let isUnderlined: Bool?
    public let isStruckThrough: Bool?
    public let tracking: Double?
    public let baselineOffset: Double?
    public let link: String?
    public let language: String?
    public let materialIcon: String?
    public let imageName: String?
    public let imageWidth: Double?
    public let imageHeight: Double?
}

package struct WireInsets: Codable, Equatable, Sendable {
    public let top: Double
    public let leading: Double
    public let bottom: Double
    public let trailing: Double
}

package struct WireGradientStop: Codable, Equatable, Sendable {
    public let color: WireRGBA
    public let location: Double
}

package struct WireWidgetPayload: Codable, Equatable, Sendable {
    public let kind: String
    public let text: String?
    public var textRuns: [WireTextRun]?
    public let title: String?
    public let placeholder: String?
    public let subtitle: String?
    public let materialIcon: String?
    public let isOn: Bool?
    public let hasDoubleValue: Bool?
    public let doubleValue: Double?
    public let rangeLower: Double?
    public let rangeUpper: Double?
    public let stepValue: Double?
    public let sliderDetails: SliderDetails?
    public let urlString: String?
    public let isExpanded: Bool?
    public let buttonRole: String?
    public let buttonStyle: String?
    public let controlSize: String?
    public let reportsPosition: Bool?
    public let sectionHasHeaderView: Bool?
    public let sectionHasFooterView: Bool?
    public let sectionPart: String?
    public let submitLabel: String?
    public let isTextSelectable: Bool?
    public let interactiveDismissDisabled: Bool?
    public let scrollDismissesKeyboard: String?
    public let scrollDisabled: Bool?
    public let textContentType: String?
    public let listRowBackground: WireRGBA?
    public let listRowInsets: WireInsets?
    public let listRowIndex: Int?
    public let listRowIsSelected: Bool?
    public let navigationBarHidden: Bool?
    public let hidesWindowToolbar: Bool?
    public let hidesBackButton: Bool?
    public let hidesColumnHeaders: Bool?
    public let listSectionSpacing: Double?
    public let minListRowHeight: Double?
    public let alternatesRows: Bool?
    public let isBordered: Bool?
    public let hasLargeTitle: Bool?
    public let sensoryFeedback: String?
    public let minimumScaleFactor: Double?
    public let toggleStyle: String?
    public let pickerStyle: String?
    public let hasRadiosInRow: Bool?
    public let keepsMenuOpen: Bool?
    public let showsCalendar: Bool?
    public let textFieldStyle: String?
    public let listStyle: String?
    public let tabViewStyle: String?
    public let pageDots: String?
    public let tabSections: [String]?
    public let tabParts: [String]?
    public let prefersTabSidebar: Bool?
    public let tabBarMinimizes: String?
    public let barMinimizes: String?
    public let bottomBarMinimizes: String?
    public let scrollShowsOverflow: Bool?
    public let titleAlignment: String?
    public let hidesTabBar: Bool?
    public let hidesBottomBar: Bool?
    public let isSearchMinimized: Bool?
    public let gestureKind: String?
    /// Of a menu or swipe actions: tell of opening it (`boolChanged`), and its content comes.
    public let fillsWhenOpened: Bool?
    public let gestureGoesFirst: Bool?
    public let foregroundPaint: ForegroundPaint?
    public let nativeViewType: String?
    public let nativeViewData: [String: String]?
    public let spacing: Double?
    public let minLength: Double?
    public let padding: WireInsets?
    public let paddingInsideBackground: Bool?
    public let paddingInsideFrame: Bool?
    public let frameHorizontalAlignment: String?
    public let frameVerticalAlignment: String?
    public let toolbarPlacement: String?
    public let width: Double?
    public let height: Double?
    public let minWidth: Double?
    public let maxWidth: Double?
    public let minHeight: Double?
    public let maxHeight: Double?
    public let fillMaxWidth: Bool?
    public let fillMaxHeight: Bool?
    public let horizontalAlignment: String?
    public let verticalAlignment: String?
    public let alignment: String?
    public let textAlignment: String?
    public let scrollAxes: String?
    public let scrollAnchorX: Double?
    public let scrollAnchorY: Double?
    public let scrollSizeAnchorX: Double?
    public let scrollSizeAnchorY: Double?
    public let scrollAlignmentX: Double?
    public let scrollAlignmentY: Double?
    public let fontSize: Double?
    /// True if that stays when the person sets up larger text.
    public let fontSizeIsFixed: Bool?
    public let fontTextStyle: String?
    public let fontWeight: String?
    public let isMonospaced: Bool?
    public let isSerif: Bool?
    /// Below 0 for narrow letters, as in `Font.Width`.
    public let fontWidth: Double?
    public let smallCaps: String?
    public let fontFace: FontFace?
    public let isMonospacedDigit: Bool?
    public let isBold: Bool?
    public let isItalic: Bool?
    public let lineLimit: Int?
    public let minLines: Int?
    public let lineSpacing: Double?
    public let tracking: Double?
    public let foreground: WireRGBA?
    public let background: WireRGBA?
    public let fillColor: WireRGBA?
    public let tint: WireRGBA?
    public let borderColor: WireRGBA?
    public let borderWidth: Double?
    public let shapeKind: String?
    public let strokeColor: WireRGBA?
    public let strokeWidth: Double?
    public let cornerRadius: Double?
    public let shadowColor: WireRGBA?
    public let shadowRadius: Double?
    public let shadowX: Double?
    public let shadowY: Double?
    public let opacity: Double?
    public let isDisabled: Bool?
    public let isFocused: Bool?
    public let takesFocusOnClick: Bool?
    public let tracksPresses: Bool?
    public let isSelected: Bool?
    public let accessibilityLabel: String?
    public let accessibilityHint: String?
    public let accessibilityValue: String?
    public let accessibilityHidden: Bool?
    public let accessibilityIdentifier: String?
    public let helpText: String?
    public let pointerStyle: String?
    public let badgeProminence: String?
    public let navigationTitle: String?
    public let canGoBack: Bool?
    public let navigationDepth: Int?
    public let gridColumnCount: Int?
    public let gridColumnSpecs: [String]?
    public let gridHorizontalSpacing: Double?
    public let columnTitles: [String]?
    public let sortColumnIndex: Int?
    public let sortAscending: Bool?
    public let tableColumnWidths: [Double?]?
    public let tableColumnMinWidths: [Double?]?
    public let tableColumnIDs: [String]?
    public let tableColumnTitles: [String]?
    public let tableColumnShown: [Bool]?
    public let tableSelectionMode: String?
    public let totalRowCount: Int?
    public let visibleRowStart: Int?
    public let visibleRowEnd: Int?
    public let options: [String]?
    public let tabIcons: [String]?
    public let tabBadges: [String]?
    public let selectedIndex: Int?
    public let isPresented: Bool?
    public let coversWindow: Bool?
    public let confirmsDismissal: Bool?
    public let preferredColorScheme: String?
    public let alertTitle: String?
    public let alertMessage: String?
    public let searchText: String?
    public let searchPrompt: String?
    public let badgeText: String?
    public let gradientStops: [WireGradientStop]?
    public let gradientStartX: Double?
    public let gradientStartY: Double?
    public let gradientEndX: Double?
    public let gradientEndY: Double?
    public let canvasCommands: [CanvasDrawCommand]?
    /// `LazyRowsSpan` as [group, first, count, builtFirst, builtCount, builtWidgets, total].
    public let lazyRows: [Int]?
    public let imageDataBase64: String?
    public let imageName: String?
    public let imageResizable: Bool?
    public let imageContentMode: String?
    public let imagePointWidth: Double?
    public let imagePointHeight: Double?
    public let imageInterpolation: String?
    public let imageResizing: ImageResizing?
    public let isTemplateImage: Bool?
    public let animationName: String?
    public let transitionName: String?
    public let dragPayload: String?
    public let acceptsDrop: Bool?
    public let isMovable: Bool?
    public let commandMenuRole: String?
    public let windowTabs: WindowTabsDescriptor?
    public let acceleratorKey: String?
    public let acceleratorModifiers: [String]?
    public let keyboardType: String?
    public let autocapitalization: String?
    public let isMultiline: Bool?
    public let rotationDegrees: Double?
    public let scaleX: Double?
    public let scaleY: Double?
    public let anchorX: Double?
    public let anchorY: Double?
    public let detentFractions: [Double]?
    public let detentHeights: [Double]?
    public let hidesSeparatorAbove: Bool?
    public let hidesSeparatorBelow: Bool?
    public let separatorTintAbove: WireRGBA?
    public let separatorTintBelow: WireRGBA?
    public let sectionIndexLabel: String?
    public let hidesSectionIndex: Bool?
    public let listRowSpacing: Double?
    public let accessibilityTraits: [String]?
    public let accessibilitySortPriority: Double?
    public let nativeControl: String?
    public let layoutDirection: String?
    public let accessibilityChildren: String?
    /// The kind of each action, or its name after "named:".
    public let accessibilityActions: [String]?
    /// Start and end in UTF-16 units; empty if the field only tells what the person selects.
    public let textSelection: [Int]?
    public let allowsHitTesting: Bool?
    public let isClipped: Bool?
    public let clipPath: [Path.Command]?
    public let colorMatrix: [Double]?
    public let imageScale: Double?
    public let blendMode: String?
    public let scrollSnap: String?
    public let scrollSnapX: Double?
    public let scrollSnapY: Double?
    public let scrollSnapsByOne: Bool?
    public let scrollBarFlashes: Int?
    public let scrollLocksAxis: Bool?
    public let isScrollTargetLayout: Bool?
    public let navigationSubtitle: String?
    public let barBackground: WireRGBA?
    public let barForeground: WireRGBA?
    public let barColorScheme: String?
    public let sheetBackground: WireRGBA?
    public let sheetCornerRadius: Double?
    /// Up to which height the page behind the sheet can be used: a part of the screen if at most 1, or dp.
    public let sheetOpenThrough: Double?
    public let keepsPopover: Bool?
    public let sheetDetent: Double?
    public let hidesSheetHandle: Bool?
    public let hiddenSystemBars: Int?
    public let hidesScrollBackground: Bool?
    public let rotationX: Double?
    /// A matrix of three by three, row by row.
    public let projection: [Double]?
    public let rotationY: Double?
    public let buttonBorderShape: String?
    public let gridCellColumns: Int?
    public let gridColumnAlignment: String?
    public let gridCellAnchorX: Double?
    public let gridCellAnchorY: Double?
    public let gridCellUnsizedHorizontally: Bool?
    public let gridCellUnsizedVertically: Bool?
    public let shiftX: Double?
    public let shiftY: Double?
    public let collapses: String?
    public let autocorrectionDisabled: Bool?
    public let offsetX: Double?
    public let offsetY: Double?
    public let aspectRatio: Double?
    public let aspectRatioContentMode: String?
    public let measuresIdealHeight: Bool?
    public let placedHeight: Double?
    /// A width, or -1 for none, and a height for each question of a layout.
    public let askedSizes: [Double]?
    /// The least, ideal and greatest height, the one offered, or -1 if that is unlimited, and the answer to it.
    public let layoutHeights: [Double]?
    public let fixedSizeHorizontal: Bool?
    public let fixedSizeVertical: Bool?
    public let webHTML: String?
    public let webBaseURL: String?
    public let webJavaScriptEnabled: Bool?
    public let layoutPriority: Double?
    public let ignoresSafeArea: Bool?
    public let safeAreaEdges: Int?
    public let progressViewStyle: String?
    public let blurRadius: Double?
    public let glassEffect: Bool?
    public let columnVisibility: String?
    public let removesSidebarToggle: Bool?
    public let compactColumn: Int?
    public let sidebarWidth: Double?
    public let stackSizedBy: String?
    public let isMask: Bool?
    public let windowSceneID: String?
    public let matchedGeometryID: String?
    /// Of a page that zooms and of what it zooms out of.
    public let zoomID: String?
    public let keepsSideGestures: Bool?
    public let isDrawnAsOne: Bool?
    public let truncationMode: String?
    public let isFocusSection: Bool?
    public let alignsByWriting: Bool?
    /// Of a sheet in a wide window; 0 is the size of the content.
    public let sheetWidth: Double?
    public let sheetHeight: Double?
    public let hidesFocusEffect: Bool?

    /// Android has fewer kinds of vibration than SwiftUI has names.
    static func feedbackName(_ kind: SensoryFeedback) -> String {
        switch kind.kind {
        case .success, .stop: return "confirm"
        case .warning, .error: return "reject"
        case .selection, .increase, .decrease, .alignment, .levelChange: return "tick"
        case .start: return "light"
        case .impact(let weight, _): return weight == .heavy || weight == .rigid ? "heavy" : "light"
        }
    }

    static func feedbackName(_ event: TepHapticEvent) -> String {
        switch event {
        case .impact(let style, let intensity):
            return (style == .heavy || style == .rigid) && intensity >= 0.5 ? "heavy" : "light"
        case .notification(let kind): return kind == .success ? "confirm" : "reject"
        case .selection, .alignment, .levelChange, .generic: return "tick"
        }
    }

    static func androidAcceleratorModifiers(from modifiers: EventModifiers) -> [String] {
        var result: [String] = []
        if modifiers.contains(.command) || modifiers.contains(.control) {
            result.append("Ctrl")
        }
        if modifiers.contains(.shift) {
            result.append("Shift")
        }
        if modifiers.contains(.option) {
            result.append("Alt")
        }
        return result
    }

    static func wireAlignment(_ a: HorizontalAlignment) -> String {
        switch a.kind {
        case .leading, .listRowSeparatorLeading: "leading"
        case .center: "center"
        case .trailing, .listRowSeparatorTrailing: "trailing"
        }
    }

    static func wireAlignment(_ a: VerticalAlignment) -> String {
        switch a.kind {
        case .top, .firstTextBaseline: "top"
        case .center: "center"
        case .bottom, .lastTextBaseline: "bottom"
        }
    }
}

/// What is under the finger during a drag.
package struct WireDragPicture: Codable, Equatable, Sendable {
    /// A PNG in base 64.
    public let image: String
    /// In points.
    public let width: Double
    public let height: Double

    init?(_ picture: _ViewPicture, scale: Double) {
        guard let png = TepRasterImageEncoder.encodePNG(rgba: picture.rgba, width: picture.width, height: picture.height) else { return nil }
        image = png.base64EncodedString()
        width = Double(picture.width) / scale
        height = Double(picture.height) / scale
    }
}

package struct WireMutationOp: Codable, Equatable, Sendable {
    public let op: String
    public let handle: UInt64?
    public let widget: WireWidgetPayload?
    public let children: [UInt64]?
    /// For `scrollIntoView`; absent to scroll as little as it takes. For `stopScroll` the offset.
    public var anchorX: Double?
    public var anchorY: Double?
    /// For `scrollIntoView`: not the scroll views around the closest one.
    public var onlyClosest: Bool?
    /// For `openURL`, `copyText`, `share`, `sceneState`, and `openWindow` (scene ID).
    public var text: String?
    /// Optional extra payload for `openWindow`.
    public var payload: String?
    /// For `setFullscreen`, whether `openWindow` opens another one, and whether an `update` keeps the picture.
    public var boolValue: Bool?
    /// For `requestFiles`.
    public var files: WireFileRequest?
    /// For `share`, the paths of the files.
    public var shared: [String]?
    public var sound: WireSound?
    public var notification: WireNotificationCommand?
    public var location: WireLocationCommand?
    /// For `dragBegins`; absent for a picture of the view itself.
    public var dragPicture: WireDragPicture?
}

package struct WireMutationBatch: Codable, Equatable, Sendable {
    public let abiVersion: UInt32
    public let mutations: [WireMutationOp]
    public let animationName: String?
    /// Whether something moves, so that the host should send a `frame` for each frame of the display.
    public let wantsFrames: Bool?
}

// MARK: - Inbound Wire Events (Kotlin Jetpack Compose -> Swift TepCore)

package struct WireInboundEvent: Codable, Equatable, Sendable {
    public enum EventType: String, Codable, Sendable {
        case click
        case boolChanged
        case textChanged
        case doubleChanged
        case selectionChanged
        case focusChanged
        case frame
        case drop
        /// Something is dragged over a view that takes drops, to `x` and `y`.
        case dropMoved
        /// The view with the payload in `textValue` is about to be dragged.
        case dragBegan
        /// The drag is over; `boolValue` if something took it.
        case dragEnded
        case hoverChanged
        case longPress
        /// `textValue` is the key, `textValues` what it types, `intValue` the modifiers and `x` the `KeyPress.Phases`.
        case keyPress
        /// The modifier keys that are held now are others: `intValue`.
        case modifierKeys
        case drag
        case magnification
        case scrollWheel
        case sizeChanged
        /// The view in a slot of a custom layout has the size `doubleValue`, `heightValue` at the one asked, `x`, `y`.
        case sizeAnswered
        /// A scroll view was let go and would stop at `x`, `y`; `deltaX` and `deltaY` are its speed.
        case scrollEnding
        case positionChanged
        /// The rows from `intValue` to before `x` come near what shows; `handle` is a placeholder of theirs.
        case rowsNeeded
        case accessibilityAction
        /// Text was selected, or the cursor moved: from `intValue` to `x`, in UTF-16 units.
        case textSelectionChanged
        /// The answer to the `requestFiles` whose id is in `handle`: `files`, an error in
        /// `textValue`, or neither when the person cancelled.
        case filesChosen
        /// The sound whose id is in `handle` is over; `boolValue`: it could be played.
        case soundFinished
        /// `textValue`: whether the app may show notifications; `boolValue`: whether the person looks at the app.
        case notificationAccess
        /// The notification whose id is in `textValue` is due while the app is active.
        case notificationDue
        /// `textValues`: its id, then what was typed, if anything; `button`: the action. `boolValue`: it was closed.
        case notificationAnswer
        /// `textValue`: whether the app may know where the device is.
        case locationAccess
        /// Where it is, in `places`, in the order of `AndroidLocation.place`. Without them: not to be found now.
        case location
        /// The answer to the search whose number is in `handle`, in `textValue`; without it that didn't work.
        case addresses
        /// Foldable display hinge update (`textValue` = posture, `startX` = hingeStartDp, `x` = hingeEndDp).
        case foldingFeature
        /// The angle of the device's hinge in degrees, in `doubleValue`.
        case hinge
        /// Whether the window is the one that people work in, in `boolValue`.
        case windowActive
        case anotherWindow
        /// A picture of a view was wanted before there was a window to draw it in. Now there is one.
        case picturesPossible
        /// What covers the window's content, in `places`.
        case occlusions
    }

    public let type: EventType
    public let handle: UInt64
    public let boolValue: Bool?
    public let textValue: String?
    public let doubleValue: Double?
    public let heightValue: Double?
    public let intValue: Int?
    public let textValues: [String]?
    public let startX: Double?
    public let startY: Double?
    public let x: Double?
    public let y: Double?
    public let scale: Double?
    public let rotation: Double?
    public let button: String?
    public let pointerKind: String?
    public let deltaX: Double?
    public let deltaY: Double?
    public var files: [WireChosenFile]?
    /// Left, top, width and height of each.
    public var places: [Double]?

    public init(
        type: EventType,
        handle: UInt64,
        boolValue: Bool? = nil,
        textValue: String? = nil,
        doubleValue: Double? = nil,
        heightValue: Double? = nil,
        intValue: Int? = nil,
        textValues: [String]? = nil,
        startX: Double? = nil,
        startY: Double? = nil,
        x: Double? = nil,
        y: Double? = nil,
        scale: Double? = nil,
        rotation: Double? = nil,
        button: String? = nil,
        pointerKind: String? = nil,
        deltaX: Double? = nil,
        deltaY: Double? = nil
    ) {
        self.type = type
        self.handle = handle
        self.boolValue = boolValue
        self.textValue = textValue
        self.doubleValue = doubleValue
        self.heightValue = heightValue
        self.intValue = intValue
        self.textValues = textValues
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

// MARK: - ComposeBackend Wire Encoding & Event Decoding Extensions

package extension ComposeBackend {
    private static let outboundEncoder = JSONEncoder()

    /// Drains pending mutations and serializes them into a compact UTF-8 JSON batch
    /// for single-hop JNI transfer to Kotlin's `TepStore.applyMutationBatchJson`.
    func drainEncodedBatchJSON() throws -> Data {
        let mutations = drainMutationBatch()
        let animationName = TepAnimationContext.shared.takePendingBatchAnimation()?.name
        let wantsFrames: Bool? = showFrame == nil ? nil : true
        var writer = WireBatchJSONWriter(
            capacity: max(64, mutations.count * 128),
            fallbackEncoder: Self.outboundEncoder
        )
        return try writer.encodeBatch(
            abiVersion: TepAndroidABI.version,
            mutations: mutations,
            sentPictures: &sentPictures,
            animationName: animationName,
            wantsFrames: wantsFrames
        )
    }

    private static let inboundDecoder = JSONDecoder()

    /// Decodes one inbound JSON UI event or a JSON array of events from Kotlin Compose and
    /// dispatches them in order, coalescing reconciliation flushes across the entire batch.
    func applyInboundEventJSON(_ data: Data) throws {
        try withDeferredFlushes {
            if data.first(where: { $0 != 0x20 && $0 != 0x09 && $0 != 0x0A && $0 != 0x0D }) == UInt8(ascii: "[") {
                for event in try Self.inboundDecoder.decode([WireInboundEvent].self, from: data) {
                    applyInboundEvent(event)
                }
            } else {
                applyInboundEvent(try Self.inboundDecoder.decode(WireInboundEvent.self, from: data))
            }
        }
    }

    private func applyInboundEvent(_ event: WireInboundEvent) {
        let handle = WidgetHandle(rawValue: event.handle)
        if let x = event.x, let y = event.y { eventLocation = CGPoint(x: x, y: y) }
        defer { eventLocation = nil }
        switch event.type {
        case .filesChosen:
            fileDialogs?.answer(event.handle, files: event.files, error: event.textValue)
        case .soundFinished:
            TepPlatformSounds.finished(event.handle, isWhole: event.boolValue ?? true)
        case .notificationAccess:
            (TepPlatformNotifications.host as? AndroidNotifications)?.hostTells(
                access: event.textValue.flatMap(TepNotificationAccess.init(rawValue:)) ?? .denied, isActive: event.boolValue ?? true
            )
        case .locationAccess:
            TepPlatformLocation.send(.access(event.textValue.flatMap(TepLocationAccess.init(rawValue:)) ?? .denied))
        case .location:
            TepPlatformLocation.send(event.places.flatMap(AndroidLocation.place).map { .place($0) } ?? .failed)
        case .addresses:
            (TepPlatformLocation.host as? AndroidLocation)?.found(event.handle, json: event.textValue)
        case .notificationDue:
            if let id = event.textValue { TepPlatformNotifications.send(.due(id)) }
        case .notificationAnswer:
            guard let id = event.textValues?.first else { return }
            let text = event.textValues?.dropFirst().first
            TepPlatformNotifications.send(event.boolValue == true ? .dismissed(id) : .answered(id, action: event.button, text: text))
        case .click:
            dispatchClick(handle: handle)
        case .boolChanged:
            if let value = event.boolValue {
                dispatchBoolChange(handle: handle, isOn: value)
            }
        case .textChanged:
            if let value = event.textValue {
                dispatchTextChange(handle: handle, text: value)
            }
        case .doubleChanged:
            if let value = event.doubleValue {
                dispatchDoubleChange(handle: handle, value: value)
            }
        case .selectionChanged:
            if let value = event.intValue {
                dispatchSelectionChange(handle: handle, index: value)
            }
        case .focusChanged:
            if let value = event.boolValue {
                dispatchFocusChange(handle: handle, isFocused: value)
            }
        case .drop:
            dispatchDrop(handle: handle, items: event.textValues ?? [])
        case .dropMoved:
            let x = event.x ?? 0, y = event.y ?? 0
            dispatchGestureEvent(handle: handle, event: GestureEvent(kind: .drop, phase: .changed, startX: x, startY: y, x: x, y: y))
        case .dragBegan:
            dispatchDragBegan(payload: event.textValue ?? "", at: CGPoint(x: event.x ?? 0, y: event.y ?? 0))
        case .dragEnded:
            _DragCenter.ended(accepted: event.boolValue ?? false)
        case .hoverChanged:
            if let value = event.boolValue {
                dispatchHoverChange(handle: handle, isHovering: value)
            }
        case .textSelectionChanged:
            if let start = event.intValue, let end = event.x.map({ Int($0) }), start >= 0, end >= start {
                dispatchTextSelectionChange(handle: handle, range: start..<end)
            }
        case .longPress:
            dispatchLongPress(handle: handle)
        case .modifierKeys:
            _HeldModifierKeys.shared.keys = EventModifiers(rawValue: event.intValue ?? 0)
        case .keyPress:
            if let keyName = event.textValue,
               let key = KeyEquivalent.fromWireName(keyName) {
                let modifiers = EventModifiers(rawValue: event.intValue ?? 0)
                dispatchKeyPress(
                    handle: handle,
                    event: KeyPress(
                        key: key, characters: event.textValues?.first ?? String(key.character), modifiers: modifiers,
                        // 8 is for one that a text input gets next.
                        phase: event.x.map { KeyPress.Phases(rawValue: Int($0) & 7) } ?? .down,
                        isFromTextInput: event.x.map { Int($0) & 8 != 0 } ?? false)
                )
            }
        case .drag:
            let phase: GestureEvent.Phase = event.textValue.flatMap(GestureEvent.Phase.init(rawValue:)) ?? .changed
            let button = event.button.flatMap(GestureEvent.PointerButton.init(rawValue:)) ?? .primary
            let pointerKind = event.pointerKind.flatMap(GestureEvent.PointerInputKind.init(rawValue:)) ?? .touch
            dispatchGestureEvent(
                handle: handle,
                event: GestureEvent(
                    kind: .drag,
                    phase: phase,
                    startX: event.startX ?? 0,
                    startY: event.startY ?? 0,
                    x: event.x ?? 0,
                    y: event.y ?? 0,
                    button: button,
                    pointerKind: pointerKind
                )
            )
        case .scrollWheel:
            dispatchGestureEvent(
                handle: handle,
                event: GestureEvent(
                    kind: .scrollWheel,
                    phase: .changed,
                    x: event.x ?? 0,
                    y: event.y ?? 0,
                    pointerKind: .mouse,
                    deltaX: event.deltaX ?? 0,
                    deltaY: event.deltaY ?? 0
                )
            )
        case .magnification:
            let phase: GestureEvent.Phase = event.textValue.flatMap(GestureEvent.Phase.init(rawValue:)) ?? .changed
            dispatchGestureEvent(
                handle: handle,
                event: GestureEvent(
                    kind: .magnification,
                    phase: phase,
                    startX: event.startX ?? 0,
                    startY: event.startY ?? 0,
                    scale: event.scale ?? event.doubleValue ?? 1.0,
                    rotation: event.rotation ?? 0
                )
            )
        case .accessibilityAction:
            if let index = event.intValue {
                dispatchAccessibilityAction(handle: handle, index: index, increments: event.boolValue ?? false)
            }
        case .frame:
            showFrame?()
        case .positionChanged:
            if let x = event.x, let y = event.y { dispatchPositionChange(handle: handle, origin: CGPoint(x: x, y: y)) }
        case .rowsNeeded:
            if let first = event.intValue, let end = event.x.map({ Int($0) }), 0 <= first, first < end { rowsNeededHandlers[handle]?(first..<end) }
        case .sizeChanged:
            if let width = event.doubleValue, let height = event.heightValue {
                dispatchGeometryChange(handle: handle, size: CGSize(width: width, height: height))
            }
        case .scrollEnding:
            scrollIsEnding(handle, at: CGPoint(x: event.x ?? 0, y: event.y ?? 0), velocity: CGVector(dx: event.deltaX ?? 0, dy: event.deltaY ?? 0))
        case .sizeAnswered:
            if let asked = event.y, let width = event.doubleValue, let height = event.heightValue {
                answerHandlers[handle]?(AskedSize(width: event.x, height: asked), CGSize(width: width, height: height))
            }
        case .anotherWindow:
            onAnotherWindow?()
        case .picturesPossible:
            onPicturesPossible?()
        case .occlusions:
            let numbers = event.places ?? []
            onOcclusions?(stride(from: 0, to: numbers.count - 3, by: 4).map {
                CGRect(x: numbers[$0], y: numbers[$0 + 1], width: numbers[$0 + 2], height: numbers[$0 + 3])
            })
        case .windowActive:
            onWindowActive?(event.boolValue ?? true)
        case .hinge:
            _Hinge.isAt(degrees: event.doubleValue)
        case .foldingFeature:
            let posture = event.textValue.flatMap(TepFoldPosture.init(rawValue:)) ?? .flat
            dispatchFoldingFeature(
                TepFoldingFeature(
                    posture: posture,
                    hingeStart: event.startX ?? 0,
                    hingeEnd: event.x ?? 0
                )
            )
        }
    }
}
