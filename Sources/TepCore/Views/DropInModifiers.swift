// Drop-in SwiftUI baseline modifiers: styles, .task structured concurrency, .toolbar,
// .searchable, .overlay, .clipShape, typography helpers, and graceful degradation stubs.

// MARK: - Control Style Descriptors (SwiftUI Dot-Syntax Compatible)

public struct _ButtonStyleDescriptor: Equatable, Hashable, Sendable {
    public let name: String
    public static let automatic = _ButtonStyleDescriptor(name: "automatic")
    public static let bordered = _ButtonStyleDescriptor(name: "bordered")
    public static let borderedProminent = _ButtonStyleDescriptor(name: "borderedProminent")
    public static let borderless = _ButtonStyleDescriptor(name: "borderless")
    public static let plain = _ButtonStyleDescriptor(name: "plain")
    public static let glass = _ButtonStyleDescriptor(name: "glass")
    public static let glassProminent = _ButtonStyleDescriptor(name: "glassProminent")
}

// MARK: - TabViewStyle (SwiftUI Drop-In + Adaptive Presentation)

public protocol TabViewStyle: Sendable {
    nonisolated var _tabViewStyleName: String { get }
}

public struct DefaultTabViewStyle: TabViewStyle, Equatable, Hashable, Sendable {
    nonisolated public var _tabViewStyleName: String { "automatic" }
    nonisolated public init() {}
}

public struct SidebarAdaptableTabViewStyle: TabViewStyle, Equatable, Hashable, Sendable {
    nonisolated public var _tabViewStyleName: String { "sidebarAdaptable" }
    nonisolated public init() {}
}

public struct TabBarOnlyTabViewStyle: TabViewStyle, Equatable, Hashable, Sendable {
    nonisolated public var _tabViewStyleName: String { "tabBarOnly" }
    nonisolated public init() {}
}

public struct PageTabViewStyle: TabViewStyle, Equatable, Hashable, Sendable {
    public enum IndexDisplayMode: String, Equatable, Hashable, Sendable {
        case automatic
        case always
        case never
    }

    nonisolated public let indexDisplayMode: IndexDisplayMode
    nonisolated public var _tabViewStyleName: String { "page" }

    nonisolated public init(indexDisplayMode: IndexDisplayMode = .automatic) {
        self.indexDisplayMode = indexDisplayMode
    }
}

public extension TabViewStyle where Self == DefaultTabViewStyle {
    nonisolated static var automatic: DefaultTabViewStyle { DefaultTabViewStyle() }
}

public extension TabViewStyle where Self == SidebarAdaptableTabViewStyle {
    nonisolated static var sidebarAdaptable: SidebarAdaptableTabViewStyle { SidebarAdaptableTabViewStyle() }
}

public extension TabViewStyle where Self == TabBarOnlyTabViewStyle {
    nonisolated static var tabBarOnly: TabBarOnlyTabViewStyle { TabBarOnlyTabViewStyle() }
}

public extension TabViewStyle where Self == PageTabViewStyle {
    nonisolated static var page: PageTabViewStyle { PageTabViewStyle() }
    nonisolated static func page(indexDisplayMode: PageTabViewStyle.IndexDisplayMode) -> PageTabViewStyle {
        PageTabViewStyle(indexDisplayMode: indexDisplayMode)
    }
}

// MARK: - Animation & Transition Descriptors

public struct AnyTransition: Equatable, Hashable, Sendable {
    public let name: String
    public static let opacity = AnyTransition(name: "opacity")
    public static let slide = AnyTransition(name: "slide")
    public static let scale = AnyTransition(name: "scale")
    public static let identity = AnyTransition(name: "identity")

    var timing: _TransitionTiming?
    /// For one that has no name.
    var own: _OwnTransition?

    nonisolated init(name: String, timing: _TransitionTiming? = nil) {
        self.name = name
        self.timing = timing
    }

    /// Animates the transition with this and not with the animation of the update.
    nonisolated public func animation(_ animation: Animation?) -> AnyTransition {
        var result = self
        result.timing = animation.map { _TransitionTiming(insertion: $0, removal: $0) }
        return result
    }
}

// MARK: - ToolbarItem & ToolbarPlacement

public enum ToolbarItemPlacement: String, Equatable, Hashable, Sendable {
    case automatic
    case primaryAction
    case secondaryAction
    case cancellationAction
    case confirmationAction
    case destructiveAction
    case navigation
    case navigationBarLeading
    case navigationBarTrailing
    case principal
    case status
    case bottomBar
    case keyboard
    /// The menu that the title opens.
    case _titleMenu = "titleMenu"

    nonisolated public static let largeTitle: ToolbarItemPlacement = .principal
    nonisolated public static let title: ToolbarItemPlacement = .principal
    nonisolated public static let subtitle: ToolbarItemPlacement = .principal
    nonisolated public static let largeSubtitle: ToolbarItemPlacement = .principal
    /// A bar has one row, so what is for one below it is with the other items.
    nonisolated public static func accessoryBar<ID: Hashable>(id: ID) -> ToolbarItemPlacement { .automatic }
    nonisolated public static let topBarLeading: ToolbarItemPlacement = .navigationBarLeading
    nonisolated public static let topBarTrailing: ToolbarItemPlacement = .navigationBarTrailing
    /// Items here don't move into a menu when there is little room.
    nonisolated public static let topBarPinnedTrailing: ToolbarItemPlacement = .navigationBarTrailing
}

public struct ToolbarItem<Content: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    public let placement: ToolbarItemPlacement
    nonisolated(unsafe) public let content: Content

    nonisolated public init(placement: ToolbarItemPlacement = .automatic, @ViewBuilder content: () -> Content) {
        self.placement = placement
        self.content = content()
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        _reconcileToolbarItem(placement: placement, content: content, into: node, reconciler: reconciler,
                              environment: environment, modifiers: modifiers)
    }
}

/// A toolbar item is a row of its views tagged with its placement, so a backend can lay the
/// items of a `.toolbar` out in a bar (leading, principal, trailing, bottom) apart from the content.
@MainActor
func _reconcileToolbarItem<Content: View>(
    placement: ToolbarItemPlacement,
    content: Content,
    into node: ViewNode,
    reconciler: Reconciler,
    environment: EnvironmentValues,
    modifiers: ModifierContext
) {
    var tagged = modifiers
    tagged.toolbarPlacement = placement.rawValue
    var props = WidgetProperties()
    props.verticalAlignment = .center
    props.spacing = 8
    tagged.applying(to: &props, environment: environment)
    _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .hStack, properties: props))
    var environment = environment
    let isInMenu = placement == .secondaryAction && environment._secondaryActionsAreInMenu
    if environment._barLabels == .icons, !isInMenu { environment._barLabels = .iconsHere }
    let childID = node.identity.appending(.slot(0))
    let child = reconciler.reconcile(
        view: content,
        existing: node.childrenByIdentity[childID],
        identity: childID,
        environment: environment,
        modifiers: ModifierContext(),
        parent: node
    )
    reconciler.attachChildren([child], to: node)
}

public struct _ToolbarModifierView<Content: View, ToolbarContent: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let toolbarContent: ToolbarContent

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var props = WidgetProperties()
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .toolbar, properties: props)
        )
        let contentID = node.identity.appending(.slot(0))
        let contentNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[contentID],
            identity: contentID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        // Views placed directly in .toolbar { } (not in a ToolbarItem) are .automatic items.
        var barModifiers = ModifierContext()
        barModifiers.toolbarPlacement = ToolbarItemPlacement.automatic.rawValue
        let barID = node.identity.appending(.slot(1))
        let barNode = reconciler.reconcile(
            view: toolbarContent,
            existing: node.childrenByIdentity[barID],
            identity: barID,
            environment: environment,
            modifiers: barModifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.attachChildren([contentNode, barNode], to: node)
    }
}

// MARK: - Structured Concurrency .task Modifier

public struct _TaskModifierView<Content: View, ID: Equatable>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let taskID: ID
    var priority: TaskPriority?
    let action: @MainActor () async -> Void

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childID = node.identity.appending(.slot(0))
        let childNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[childID],
            identity: childID,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
        guard !reconciler.isMeasurementProbe else { return }
        node.markHasLifecycle()
        let capturedID = taskID
        let capturedPriority = priority
        let capturedAction = action
        node.onUncover = { [weak node, weak reconciler] in
            guard let node, let reconciler, reconciler.isMounted(node) else { return }
            Self.launch(id: capturedID, priority: capturedPriority, action: capturedAction, in: node)
        }
        guard !environment.isPageCovered else { return }

        if node.lastTaskIDEquals == nil, let unknown = environment.container?.unknown {
            return unknown.afterFirstSize { [weak node, weak reconciler] in
                guard let node, let reconciler, reconciler.isMounted(node), node.lastTaskIDEquals == nil else { return }
                start(in: node)
            }
        }
        start(in: node)
    }

    private func start(in node: ViewNode) {
        let sameAsPrevious = node.lastTaskIDEquals?(taskID) ?? false
        if !sameAsPrevious {
            node.needsUncoverAction = false
            Self.launch(id: taskID, priority: priority, action: action, in: node)
        }
    }

    private static func launch(id capturedID: ID, priority: TaskPriority?, action taskAction: @escaping @MainActor () async -> Void, in node: ViewNode) {
        node.activeTask?.cancel()
        node.lastTaskID = capturedID
        node.lastTaskIDEquals = { other in
            guard let typed = other as? ID else { return false }
            return typed == capturedID
        }
        node.activeTask = Task(priority: priority) { @MainActor in
            await taskAction()
            PreferencesChangeHub.shared.noticeDirectWrites()
        }
    }
}

// MARK: - Overlay Wrapper

public struct _OverlayModifierView<Content: View, OverlayContent: View>: View {
    let content: Content
    let alignment: Alignment
    let overlayContent: OverlayContent

    public var body: some View {
        if alignment.isCustom {
            _GuidedLayer(base: content, layer: overlayContent, alignment: alignment, isBehind: false)
        } else {
            ZStack(alignment: alignment, sizedBy: "first") {
                content
                overlayContent
            }
        }
    }
}

// MARK: - View Extension Drop-In Modifiers

public extension View {
    nonisolated func buttonStyle(_ style: _ButtonStyleDescriptor) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.buttonStyleName = style.name }
    }

    nonisolated func tabViewStyle<S: TabViewStyle>(_ style: S) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.tabViewStyleName = style._tabViewStyleName
            $0.pageDots = (style as? PageTabViewStyle)?.indexDisplayMode.rawValue
        }
    }

    nonisolated func bold(_ isActive: Bool = true) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.isBold = isActive }
    }

    nonisolated func italic(_ isActive: Bool = true) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.isItalic = isActive }
    }

    nonisolated func monospacedDigit() -> some View {
        _ModifierView(content: self) { $0.isMonospacedDigit = true }
    }

    nonisolated func lineLimit(_ number: Int?) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.lineLimit = number ?? 0 } // lifts the limit of a container
    }

    nonisolated func lineLimit(_ number: Int, reservesSpace: Bool) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.lineLimit = reservesSpace ? LineLimit.both(least: number, greatest: number) : number }
    }

    nonisolated func lineLimit(_ limit: ClosedRange<Int>) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.lineLimit = LineLimit.both(least: limit.lowerBound, greatest: limit.upperBound) }
    }

    nonisolated func lineLimit(_ limit: PartialRangeFrom<Int>) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.lineLimit = LineLimit.both(least: limit.lowerBound, greatest: nil) }
    }

    nonisolated func lineLimit(_ limit: PartialRangeThrough<Int>) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.lineLimit = limit.upperBound }
    }

    nonisolated func multilineTextAlignment(_ alignment: TextAlignment) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.textAlignment = alignment }
    }

    nonisolated func cornerRadius(_ radius: CGFloat, antialiased: Bool = true) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.cornerRadius = Double(radius) }
    }

    nonisolated func clipShape<S: Shape>(_ shape: S, style: FillStyle = FillStyle()) -> _ClipShapeView<Self, S> {
        _ClipShapeView(content: self, shape: shape)
    }

    func overlay<Overlay: View>(
        alignment: Alignment = .center,
        @ViewBuilder content: () -> Overlay
    ) -> _OverlayModifierView<Self, Overlay> {
        _OverlayModifierView(content: self, alignment: alignment, overlayContent: content())
    }

    func toolbar<ToolbarContent: View>(
        @ViewBuilder content: () -> ToolbarContent
    ) -> _ToolbarModifierView<Self, ToolbarContent> {
        _ToolbarModifierView(content: self, toolbarContent: content())
    }

    func task(_ action: @escaping @MainActor () async -> Void) -> _TaskModifierView<Self, Int> {
        _TaskModifierView(content: self, taskID: 0, action: action)
    }

    func task(priority: TaskPriority, _ action: @escaping @MainActor () async -> Void) -> _TaskModifierView<Self, Int> {
        _TaskModifierView(content: self, taskID: 0, priority: priority, action: action)
    }

    func task<ID: Equatable>(
        id value: ID,
        priority: TaskPriority,
        _ action: @escaping @MainActor () async -> Void
    ) -> _TaskModifierView<Self, ID> {
        _TaskModifierView(content: self, taskID: value, priority: priority, action: action)
    }

    func task<ID: Equatable>(
        id value: ID,
        _ action: @escaping @MainActor () async -> Void
    ) -> _TaskModifierView<Self, ID> {
        _TaskModifierView(content: self, taskID: value, action: action)
    }

    nonisolated func badge(_ count: Int) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.badgeText = count > 0 ? String(count) : nil }
    }

    @_disfavoredOverload
    nonisolated func badge(_ label: String?) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.badgeText = label }
    }

    nonisolated func badge(_ label: Text?) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.badgeText = label?.content }
    }
}
