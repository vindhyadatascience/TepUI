import Foundation
import TepCore

/// Collects the changes for WinUI 3. `Sources/TepWinUI/WinUIHost`, in C#, applies them to `Microsoft.UI.Xaml` controls.
@MainActor
package final class WinUI3Backend: TepBackend {
    public let backendName = "WinUI3"
    public let largeImageData = LargeImageDataTiming.asPixels
    public let mirrorsTransforms = true
    public let reportsLaidOutSizes = true
    public let reportsPositions = true
    public let buildsRowsLazily = true
    public let buildsColumnsLazily = true
    /// As many as a tall window shows at once, or rows would be missing in the first frame.
    public var sectionRowsBuiltFirst: Int? { 24 }

    /// Curated WinRT namespaces required by `TepWinUI` when generating projections via `swift-winrt`.
    public static let requiredWinRTNamespaces: [String] = [
        "Windows.Foundation",
        "Microsoft.UI.Dispatching",
        "Microsoft.UI.Windowing",
        "Microsoft.UI.Xaml",
        "Microsoft.UI.Xaml.Controls",
        "Microsoft.UI.Xaml.Controls.Primitives",
        "Microsoft.UI.Xaml.Input",
        "Microsoft.UI.Xaml.Media",
    ]

    /// Maps each logical SwiftUI control kind to its canonical WinUI 3 XAML class name.
    public nonisolated static func nativeControlName(for kind: WidgetKind) -> String {
        switch kind {
        case .text: return "Microsoft.UI.Xaml.Controls.TextBlock"
        case .button: return "Microsoft.UI.Xaml.Controls.Button"
        case .toggle: return "Microsoft.UI.Xaml.Controls.ToggleSwitch"
        case .textField: return "Microsoft.UI.Xaml.Controls.TextBox"
        case .secureField: return "Microsoft.UI.Xaml.Controls.PasswordBox"
        case .textEditor: return "Microsoft.UI.Xaml.Controls.TextBox(AcceptsReturn)"
        case .slider: return "Microsoft.UI.Xaml.Controls.Slider"
        case .stepper: return "Microsoft.UI.Xaml.Controls.NumberBox"
        case .link: return "Microsoft.UI.Xaml.Controls.HyperlinkButton"
        case .image: return "Microsoft.UI.Xaml.Controls.FontIcon"
        case .progress: return "Microsoft.UI.Xaml.Controls.ProgressRing"
        case .gauge: return "Microsoft.UI.Xaml.Controls.ProgressBar(Gauge)"
        case .divider: return "Microsoft.UI.Xaml.Controls.Border"
        case .spacer: return "TepWinUI.SpacerElement"
        case .color: return "Microsoft.UI.Xaml.Shapes.Rectangle"
        case .shape: return "Microsoft.UI.Xaml.Controls.Border"
        case .linearGradient: return "Microsoft.UI.Xaml.Media.LinearGradientBrush"
        case .radialGradient: return "Microsoft.UI.Xaml.Media.RadialGradientBrush"
        case .canvas: return "Microsoft.UI.Xaml.Controls.Canvas"
        case .webView: return "Microsoft.UI.Xaml.Controls.WebView2"
        case .videoPlayer: return "Microsoft.UI.Xaml.Controls.MediaPlayerElement"
        case .nativeHost: return "Microsoft.UI.Xaml.UIElement(NativeRepresentable)"
        case .picker: return "Microsoft.UI.Xaml.Controls.ComboBox"
        case .datePicker: return "Microsoft.UI.Xaml.Controls.CalendarDatePicker"
        case .colorPicker: return "Microsoft.UI.Xaml.Controls.ColorPicker"
        case .contentUnavailable: return "Microsoft.UI.Xaml.Controls.StackPanel(EmptyState)"
        case .vStack: return "TepWinUI.TepStackPanel(Vertical)"
        case .hStack: return "TepWinUI.TepStackPanel(Horizontal)"
        case .zStack: return "Microsoft.UI.Xaml.Controls.Grid"
        case .grid: return "Microsoft.UI.Xaml.Controls.Grid"
        case .gridRow: return "Microsoft.UI.Xaml.Controls.StackPanel(Horizontal)"
        case .lazyVGrid: return "Microsoft.UI.Xaml.Controls.ItemsRepeater(UniformGrid)"
        case .lazyHGrid: return "Microsoft.UI.Xaml.Controls.ItemsRepeater(HorizontalGrid)"
        case .scrollView: return "Microsoft.UI.Xaml.Controls.ScrollViewer"
        case .list: return "Microsoft.UI.Xaml.Controls.ListView"
        case .table: return "Microsoft.UI.Xaml.Controls.ItemsRepeater(Table)"
        case .tableRow: return "Microsoft.UI.Xaml.Controls.Grid(TableRow)"
        case .form: return "Microsoft.UI.Xaml.Controls.ScrollViewer(Settings)"
        case .section: return "Microsoft.UI.Xaml.Controls.StackPanel"
        case .disclosureGroup: return "Microsoft.UI.Xaml.Controls.Expander"
        case .groupBox: return "Microsoft.UI.Xaml.Controls.Border(Card)"
        case .menu: return "Microsoft.UI.Xaml.Controls.DropDownButton"
        case .navigationStack: return "Microsoft.UI.Xaml.Controls.Frame"
        case .navigationSplitView: return "Microsoft.UI.Xaml.Controls.NavigationView"
        case .navigationLink: return "Microsoft.UI.Xaml.Controls.NavigationViewItem"
        case .hSplitView: return "Microsoft.UI.Xaml.Controls.Grid(HSplitView)"
        case .vSplitView: return "Microsoft.UI.Xaml.Controls.Grid(VSplitView)"
        case .inspector: return "Microsoft.UI.Xaml.Controls.SplitView(Inspector)"
        case .searchBar: return "Microsoft.UI.Xaml.Controls.AutoSuggestBox"
        case .swipeActions: return "Microsoft.UI.Xaml.Controls.SwipeControl"
        case .tabView: return "Microsoft.UI.Xaml.Controls.TabView"
        case .toolbar: return "Microsoft.UI.Xaml.Controls.CommandBar"
        case .group: return "Microsoft.UI.Xaml.Controls.Grid"
        case .window: return "Microsoft.UI.Xaml.Window"
        case .sheet: return "Microsoft.UI.Xaml.Controls.ContentDialog"
        case .popover: return "Microsoft.UI.Xaml.Controls.Flyout"
        case .alert: return "Microsoft.UI.Xaml.Controls.ContentDialog"
        case .confirmationDialog: return "Microsoft.UI.Xaml.Controls.ContentDialog(Actions)"
        case .contextMenu: return "Microsoft.UI.Xaml.Controls.MenuFlyout"
        }
    }

    /// Maps a semantic SF Symbol name to its Segoe Fluent Icons Unicode scalar (when known).
    public static func fluentIconGlyph(for systemName: String) -> String {
        SemanticSymbol.lookup(systemName).fluentGlyph
    }

    private var nextID: UInt64 = 1
    private var liveWidgets: [WidgetHandle: WidgetDescriptor] = [:]
    private var childMap: [WidgetHandle: [WidgetHandle]] = [:]
    private var rootHandle: WidgetHandle?
    private var pendingMutations: [WinUIMutation] = []
    /// The data of each image as the host has it, which isn't sent again while other things about the image change.
    private var sentImageData: [WidgetHandle: Data] = [:]
    /// Whether there are changes the host has not collected.
    var hasPendingMutations: Bool { !pendingMutations.isEmpty }

    private var actions: [WidgetHandle: @MainActor () -> Void] = [:]
    private var boolHandlers: [WidgetHandle: @MainActor (Bool) -> Void] = [:]
    private var textHandlers: [WidgetHandle: @MainActor (String) -> Void] = [:]
    private var doubleHandlers: [WidgetHandle: @MainActor (Double) -> Void] = [:]
    private var focusHandlers: [WidgetHandle: @MainActor (Bool) -> Void] = [:]
    private var textSelectionHandlers: [WidgetHandle: @MainActor (Range<Int>) -> Void] = [:]
    private var dropHandlers: [WidgetHandle: @MainActor ([String]) -> Bool] = [:]
    private var hoverHandlers: [WidgetHandle: @MainActor (Bool) -> Void] = [:]
    private var geometryHandlers: [WidgetHandle: @MainActor (CGSize) -> Void] = [:]
    private var sizeHandlers: [WidgetHandle: @MainActor (AskedSize, CGSize) -> Void] = [:]
    private var positionHandlers: [WidgetHandle: @MainActor (CGPoint) -> Void] = [:]
    private var rowsNeededHandlers: [WidgetHandle: @MainActor (Range<Int>) -> Void] = [:]
    private var selectionHandlers: [WidgetHandle: @MainActor (Int) -> Void] = [:]
    private var longPressHandlers: [WidgetHandle: @MainActor () -> Void] = [:]
    private var accessibilityHandlers: [WidgetHandle: @MainActor (Int, Bool) -> Void] = [:]
    private var keyPressHandlers: [WidgetHandle: @MainActor (KeyPress) -> KeyPress.Result] = [:]
    private var wasKeyHandled = false
    private var gestureHandlers: [WidgetHandle: @MainActor (GestureEvent) -> Void] = [:]

    public init() {}

    public func layout(_ text: CanvasText) -> CanvasTextLayout? { TepWinUISessionRegistry.shared.canvasTexts.layout(text) }

    public func createWidget(_ descriptor: WidgetDescriptor) -> WidgetHandle {
        let handle = WidgetHandle(rawValue: nextID)
        nextID += 1
        liveWidgets[handle] = descriptor
        childMap[handle] = []
        pendingMutations.append(.create(handle: handle, descriptor: descriptor))
        #if os(Windows) && canImport(WinUI)
        // Live Microsoft.UI.Xaml.UIElement instantiation via generated swift-winrt projections.
        #endif
        return handle
    }

    public func updateWidget(_ handle: WidgetHandle, descriptor: WidgetDescriptor) {
        liveWidgets[handle] = descriptor
        pendingMutations.append(.update(handle: handle, descriptor: descriptor))
        #if os(Windows) && canImport(WinUI)
        // Minimal property diff applied onto the live WinUI 3 UIElement.
        #endif
    }

    public func destroyWidget(_ handle: WidgetHandle) {
        liveWidgets.removeValue(forKey: handle)
        childMap.removeValue(forKey: handle)
        actions.removeValue(forKey: handle)
        boolHandlers.removeValue(forKey: handle)
        textHandlers.removeValue(forKey: handle)
        doubleHandlers.removeValue(forKey: handle)
        focusHandlers.removeValue(forKey: handle)
        textSelectionHandlers.removeValue(forKey: handle)
        dropHandlers.removeValue(forKey: handle)
        hoverHandlers.removeValue(forKey: handle)
        geometryHandlers.removeValue(forKey: handle)
        sizeHandlers.removeValue(forKey: handle)
        positionHandlers.removeValue(forKey: handle)
        rowsNeededHandlers.removeValue(forKey: handle)
        selectionHandlers.removeValue(forKey: handle)
        longPressHandlers.removeValue(forKey: handle)
        accessibilityHandlers.removeValue(forKey: handle)
        keyPressHandlers.removeValue(forKey: handle)
        gestureHandlers.removeValue(forKey: handle)
        pendingMutations.append(.destroy(handle: handle))
        #if os(Windows) && canImport(WinUI)
        // Detach from visual tree and release WinRT COM reference.
        #endif
    }

    public func setChildren(_ children: [WidgetHandle], of parent: WidgetHandle) {
        childMap[parent] = children
        pendingMutations.append(.setChildren(parent: parent, children: children))
        #if os(Windows) && canImport(WinUI)
        // Reconcile Panel.Children / NavigationView.MenuItems / ContentControl.Content.
        #endif
    }

    public func setRoot(_ handle: WidgetHandle?) {
        rootHandle = handle
        pendingMutations.append(.setRoot(handle: handle))
        #if os(Windows) && canImport(WinUI)
        // Assign Window.Content = element.
        #endif
    }

    public func scrollIntoView(_ handle: WidgetHandle, anchor: UnitPoint?, onlyClosest: Bool) {
        pendingMutations.append(.scrollIntoView(handle: handle, anchor: anchor, onlyClosest: onlyClosest))
    }

    /// The host looks after that of a sheet, which has it as a property, by itself.
    public func setPreferredColorScheme(_ window: ColorScheme?, inFront: ColorScheme?) {
        guard window != preferredColorScheme else { return }
        preferredColorScheme = window
        // First, so that the views that come with it are made in its colors.
        pendingMutations.insert(.preferredColorScheme(window), at: 0)
    }
    private var preferredColorScheme: ColorScheme?

    public func setAction(_ action: (@MainActor () -> Void)?, for handle: WidgetHandle) {
        actions[handle] = action
    }

    public func setBoolChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle) {
        boolHandlers[handle] = handler
    }

    public func setTextChanged(_ handler: (@MainActor (String) -> Void)?, for handle: WidgetHandle) {
        textHandlers[handle] = handler
    }

    public func setDoubleChanged(_ handler: (@MainActor (Double) -> Void)?, for handle: WidgetHandle) {
        doubleHandlers[handle] = handler
    }

    public func setFocusChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle) {
        focusHandlers[handle] = handler
    }

    public func setTextSelectionChanged(_ handler: (@MainActor (Range<Int>) -> Void)?, for handle: WidgetHandle) {
        textSelectionHandlers[handle] = handler
    }

    public func setDropReceived(_ handler: (@MainActor ([String]) -> Bool)?, for handle: WidgetHandle) {
        dropHandlers[handle] = handler
    }

    public func setHoverChanged(_ handler: (@MainActor (Bool) -> Void)?, for handle: WidgetHandle) {
        hoverHandlers[handle] = handler
    }

    public func setSizeAnswered(_ handler: (@MainActor (AskedSize, CGSize) -> Void)?, for handle: WidgetHandle) {
        sizeHandlers[handle] = handler
    }

    public func setGeometryChanged(_ handler: (@MainActor (CGSize) -> Void)?, for handle: WidgetHandle) {
        geometryHandlers[handle] = handler
    }

    public func setPositionChanged(_ handler: (@MainActor (CGPoint) -> Void)?, for handle: WidgetHandle) {
        positionHandlers[handle] = handler
    }

    public func setRowsNeeded(_ handler: (@MainActor (Range<Int>) -> Void)?, for handle: WidgetHandle) {
        rowsNeededHandlers[handle] = handler
    }

    public func setSelectionChanged(_ handler: (@MainActor (Int) -> Void)?, for handle: WidgetHandle) {
        selectionHandlers[handle] = handler
    }

    public func setLongPress(_ action: (@MainActor () -> Void)?, for handle: WidgetHandle) {
        longPressHandlers[handle] = action
    }

    public func setAccessibilityAction(_ handler: (@MainActor (Int, Bool) -> Void)?, for handle: WidgetHandle) {
        accessibilityHandlers[handle] = handler
    }

    public func setKeyPress(_ handler: (@MainActor (KeyPress) -> KeyPress.Result)?, for handle: WidgetHandle) {
        keyPressHandlers[handle] = handler
    }

    public func setGestureEvent(_ handler: (@MainActor (GestureEvent) -> Void)?, for handle: WidgetHandle) {
        gestureHandlers[handle] = handler
    }

    public func measureWidget(_ handle: WidgetHandle, proposal: ProposedViewSize) -> LayoutSize {
        guard let descriptor = liveWidgets[handle] else {
            return .zero
        }
        return DefaultMetricEstimator.estimate(descriptor: descriptor, proposal: proposal)
    }

    /// What to do for each frame of the display. The host asks after each batch whether there is something.
    private(set) var showFrame: (@MainActor () -> Void)?

    public func wantsFrames(_ show: (@MainActor () -> Void)?) -> Bool {
        showFrame = show
        return true
    }

    public func scheduleFlush(_ callback: @escaping @MainActor () -> Void) {
        // While inbound events are being applied, renders wait until they all have been, so
        // handlers that change several states (or several size reports) cost one render.
        if isApplyingEvents {
            deferredFlushes.append(callback)
            return
        }
        #if os(Windows) && canImport(WinUI)
        // DispatcherQueue.TryEnqueue(callback)
        callback()
        #else
        callback()
        #endif
    }

    @discardableResult
    public func drainMutationBatch() -> [WinUIMutation] {
        let batch = pendingMutations
        pendingMutations.removeAll()
        return batch
    }

    /// The host reads an image from its file to give it caps, tiles or sharp pixels, or the foreground color.
    private func withFile(_ descriptor: WidgetDescriptor) -> WidgetDescriptor {
        let properties = descriptor.properties
        let isDrawn = properties.isOn == true && (properties.imageResizing != nil || properties.imageInterpolation == "none")
        guard properties.imagePixels != nil, isDrawn || properties.isTemplateImage == true else { return descriptor }
        var descriptor = descriptor
        descriptor.properties.imageData = properties.encodedImageData
        descriptor.properties.imagePixels = nil
        return descriptor
    }

    private func encoded(_ mutation: WinUIMutation) -> WinUIMutationOp {
        var mutation = mutation
        switch mutation {
        case .create(let handle, let descriptor): mutation = .create(handle: handle, descriptor: withFile(descriptor))
        case .update(let handle, let descriptor): mutation = .update(handle: handle, descriptor: withFile(descriptor))
        default: break
        }
        switch mutation {
        case .create(let handle, let descriptor):
            sentImageData[handle] = descriptor.properties.imageData
        case .update(let handle, var descriptor):
            let data = descriptor.properties.imageData
            guard let data, data == sentImageData[handle] else {
                sentImageData[handle] = data
                break
            }
            descriptor.properties.imageData = nil
            var op = WinUIMutationOp(mutation: .update(handle: handle, descriptor: descriptor))
            op.keepsImageData = true
            return op
        case .destroy(let handle):
            sentImageData[handle] = nil
        default: break
        }
        return WinUIMutationOp(mutation: mutation)
    }

    public func drainEncodedBatchJSON() throws -> Data {
        defer { wasKeyHandled = false }
        let batch = WinUIMutationBatch(
            abiVersion: TepWinUIABI.version,
            mutations: drainMutationBatch().map(encoded),
            animationName: TepAnimationContext.shared.takePendingBatchAnimation()?.name,
            keyWasHandled: wasKeyHandled ? true : nil
        )
        return try WireJSON.encode(batch)
    }

    /// Applies one inbound event, or a JSON array of them in order. Hosts send an array for
    /// reports that settle together (all the sizes one layout pass produced), so the view graph
    /// re-renders once for the lot instead of once per event.
    public func applyInboundEventJSON(_ data: Data) throws {
        isApplyingEvents = true
        defer {
            isApplyingEvents = false
            let flushes = deferredFlushes
            deferredFlushes.removeAll()
            for flush in flushes { flush() }
        }
        if data.first(where: { !$0.isWhitespaceByte }) == UInt8(ascii: "[") {
            for event in try JSONDecoder().decode([WinUIInboundEvent].self, from: data) {
                applyInboundEvent(event)
            }
        } else {
            applyInboundEvent(try JSONDecoder().decode(WinUIInboundEvent.self, from: data))
        }
    }

    private var isApplyingEvents = false
    private var deferredFlushes: [@MainActor () -> Void] = []

    /// What the drag that just began carries; nil if there is nothing to drag.
    public private(set) var draggedText: String?

    /// Where the pointer was in the widget, while its handler runs.
    public private(set) var eventLocation: CGPoint?

    private func applyInboundEvent(_ event: WinUIInboundEvent) {
        let handle = WidgetHandle(rawValue: event.handle)
        if let x = event.x, let y = event.y { eventLocation = CGPoint(x: x, y: y) }
        defer { eventLocation = nil }
        switch event.type {
        case .click:
            actions[handle]?()
        case .boolChanged:
            if let value = event.boolValue { boolHandlers[handle]?(value) }
        case .textChanged:
            if let value = event.textValue { textHandlers[handle]?(value) }
        case .doubleChanged:
            if let value = event.doubleValue { doubleHandlers[handle]?(value) }
        case .selectionChanged:
            if let value = event.intValue { selectionHandlers[handle]?(value) }
        case .focusChanged:
            if let value = event.boolValue { focusHandlers[handle]?(value) }
        case .drop:
            _ = dropHandlers[handle]?(event.textValues ?? [])
        case .dropMoved:
            let x = event.x ?? 0, y = event.y ?? 0
            gestureHandlers[handle]?(GestureEvent(kind: .drop, phase: .changed, startX: x, startY: y, x: x, y: y))
        case .dragBegan:
            draggedText = _DragCenter.began(event.textValue ?? "", at: eventLocation ?? .zero)
        case .dragEnded:
            draggedText = nil
            _DragCenter.ended(accepted: event.boolValue ?? false)
        case .hoverChanged:
            if let value = event.boolValue { hoverHandlers[handle]?(value) }
        case .sizeChanged:
            if let width = event.doubleValue, let height = event.heightValue {
                geometryHandlers[handle]?(CGSize(width: width, height: height))
            }
        case .sizeAnswered:
            if let height = event.y, let itsWidth = event.doubleValue, let itsHeight = event.heightValue {
                sizeHandlers[handle]?(AskedSize(width: event.x, height: height), CGSize(width: itsWidth, height: itsHeight))
            }
        case .positionChanged:
            if let x = event.x, let y = event.y { positionHandlers[handle]?(CGPoint(x: x, y: y)) }
        case .rowsNeeded:
            if let first = event.intValue, let end = event.endValue, first >= 0, first < end {
                rowsNeededHandlers[handle]?(first..<end)
            }
        case .textSelectionChanged:
            if let start = event.intValue, let end = event.endValue, start >= 0, end >= start {
                textSelectionHandlers[handle]?(start..<end)
            }
        case .accessibilityAction:
            if let index = event.intValue { accessibilityHandlers[handle]?(index, event.boolValue ?? false) }
        case .longPress:
            if let handler = longPressHandlers[handle] {
                handler()
            } else {
                actions[handle]?()
            }
        case .modifierKeys:
            _HeldModifierKeys.shared.keys = EventModifiers(rawValue: event.intValue ?? 0)
        case .keyPress:
            if let keyName = event.textValue,
               let key = KeyEquivalent.fromWireName(keyName) {
                let modifiers = EventModifiers(rawValue: event.intValue ?? 0)
                let pressEvent = KeyPress(
                    key: key, characters: String(key.character), modifiers: modifiers,
                    phase: event.keyPhase.map(KeyPress.Phases.init(rawValue:)) ?? .down, isFromTextInput: event.isFromTextInput ?? false
                )
                wasKeyHandled = keyPressHandlers[handle]?(pressEvent) == .handled
            }
        case .drag:
            let phase: GestureEvent.Phase = event.textValue.flatMap(GestureEvent.Phase.init(rawValue:)) ?? .changed
            gestureHandlers[handle]?(
                GestureEvent(
                    kind: .drag,
                    phase: phase,
                    startX: event.startX ?? 0,
                    startY: event.startY ?? 0,
                    x: event.x ?? 0,
                    y: event.y ?? 0,
                    button: event.button.flatMap(GestureEvent.PointerButton.init(rawValue:)) ?? .primary,
                    pointerKind: event.pointerKind.flatMap(GestureEvent.PointerInputKind.init(rawValue:)) ?? .touch
                )
            )
        case .scrollWheel:
            gestureHandlers[handle]?(
                GestureEvent(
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
            gestureHandlers[handle]?(
                GestureEvent(
                    kind: .magnification,
                    phase: phase,
                    startX: event.startX ?? 0,
                    startY: event.startY ?? 0,
                    scale: event.scale ?? event.doubleValue ?? 1.0,
                    rotation: event.rotation ?? 0
                )
            )
        }
    }

    public var fillsWhenOpened: Bool { true }
    public var showsProgressTitles: Bool { false }
    public var boxesFramedControls: Bool { true }
    public var showsTransitionFrames: Bool { true }

    /// Writes the pixels of the image that a widget shows as the host draws them: blue, green, red and alpha, which the
    /// colors are multiplied by. False if it doesn't show this image any more.
    func copyPixels(of handle: WidgetHandle, number: UInt64, to target: UnsafeMutableBufferPointer<UInt8>) -> Bool {
        #if (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)) && canImport(CoreGraphics)
        return false
        #else
        guard let image = liveWidgets[handle]?.properties.imagePixels, image.encodingCache.number == number,
              image.rgbaData.count == target.count else { return false }
        let isMultiplied = image.isPremultipliedAlpha
        image.rgbaData.withUnsafeBytes { source in
            var at = 0
            while at + 3 < target.count {
                let alpha = UInt32(source[at + 3])
                func color(_ value: UInt8) -> UInt8 {
                    isMultiplied || alpha == 255 ? value : UInt8((UInt32(value) * alpha + 127) / 255)
                }
                target[at] = color(source[at + 2])
                target[at + 1] = color(source[at + 1])
                target[at + 2] = color(source[at])
                target[at + 3] = UInt8(alpha)
                at += 4
            }
        }
        return true
        #endif
    }

    public func descriptor(for handle: WidgetHandle) -> WidgetDescriptor? {
        liveWidgets[handle]
    }

    public func children(of handle: WidgetHandle) -> [WidgetHandle] {
        childMap[handle] ?? []
    }

    public var currentRoot: WidgetHandle? {
        rootHandle
    }
}

private extension UInt8 {
    var isWhitespaceByte: Bool { self == 0x20 || self == 0x09 || self == 0x0A || self == 0x0D }
}
