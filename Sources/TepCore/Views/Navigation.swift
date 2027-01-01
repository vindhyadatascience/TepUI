// SwiftUI-compatible NavigationPath, interactive NavigationStack (push/pop + path binding),
// NavigationLink (destination & value forms), and .navigationDestination(for: / isPresented:).

import Foundation

// MARK: - NavigationPath

/// Type-erased navigation stack path matching SwiftUI's `NavigationPath`.
public struct NavigationPath: Equatable {
    struct Entry: Equatable {
        let typeID: ObjectIdentifier
        let value: AnyHashable
    }

    var entries: [Entry]

    nonisolated public init() {
        self.entries = []
    }

    nonisolated public init<S: Sequence>(_ elements: S) where S.Element: Hashable {
        self.entries = elements.map { element in
            Entry(typeID: ObjectIdentifier(type(of: element)), value: AnyHashable(element))
        }
    }

    public var count: Int { entries.count }
    public var isEmpty: Bool { entries.isEmpty }

    public mutating func append<V: Hashable>(_ value: V) {
        entries.append(Entry(typeID: ObjectIdentifier(V.self), value: AnyHashable(value)))
    }

    public mutating func removeLast(_ k: Int = 1) {
        guard k > 0 else { return }
        let removeCount = min(k, entries.count)
        entries.removeLast(removeCount)
    }
}

extension NavigationPath {
    /// The path as it can be saved. Nil if a value in it isn't `Codable`.
    public var codable: CodableRepresentation? {
        entries.allSatisfy { $0.value.base is any Codable } ? CodableRepresentation(entries: entries) : nil
    }

    public init(_ codable: CodableRepresentation) { entries = codable.entries }

    /// The type and the value of each entry, both as text, from the last to the first: as SwiftUI writes them.
    public struct CodableRepresentation: Codable, Equatable {
        let entries: [Entry]

        init(entries: [Entry]) { self.entries = entries }

        public init(from decoder: any Decoder) throws {
            func entry<V: Codable & Hashable>(_ type: V.Type, _ text: String) throws -> Entry {
                Entry(typeID: ObjectIdentifier(type), value: AnyHashable(try JSONDecoder().decode(type, from: Data(text.utf8))))
            }
            var list = try decoder.unkeyedContainer(), entries: [Entry] = []
            while !list.isAtEnd {
                let name = try list.decode(String.self), text = try list.decode(String.self)
                guard let type = Self.basicTypes[name] ?? _typeByName(name) as? any (Codable & Hashable).Type else {
                    throw DecodingError.dataCorruptedError(in: list, debugDescription: "There is no type \(name) to show in a navigation stack.")
                }
                entries.append(try entry(type, text))
            }
            self.entries = entries.reversed()
        }

        public func encode(to encoder: any Encoder) throws {
            var list = encoder.unkeyedContainer()
            for entry in entries.reversed() {
                guard let value = entry.value.base as? any Encodable else { continue }
                let type = type(of: entry.value.base)
                try list.encode(Self.basicTypes.first { $0.value == type }?.key ?? _mangledTypeName(type) ?? String(reflecting: type))
                try list.encode(String(decoding: JSONEncoder().encode(value), as: UTF8.self))
            }
        }

        private static var basicTypes: [String: any (Codable & Hashable).Type] {
            ["Swift.String": String.self, "Swift.Int": Int.self, "Foundation.UUID": UUID.self, "Foundation.URL": URL.self]
        }
    }
}

// MARK: - Internal NavigationCoordinator

@MainActor
final class NavigationCoordinator {
    enum StackEntry {
        case value(typeID: ObjectIdentifier, hashable: AnyHashable)
        case destination(Page)
    }

    /// A page of a view, not of a value.
    struct Page {
        let id: Int
        /// The link or modifier it came from.
        let source: UInt64
        /// With a path of the app: how many of its values are under this page.
        let valuesBelow: Int
        var build: @MainActor () -> AnyView
        /// Called when the page goes in another way than by `remove(from:)`.
        let removed: (@MainActor () -> Void)?
    }

    /// With a path of the app these are only the pages of views, which the path can't hold.
    private var entries: [StackEntry] = []
    private var nextDestinationID: Int = 1
    private var destinationFactories: [ObjectIdentifier: @MainActor (AnyHashable) -> AnyView] = [:]

    /// Optional external path adapter when `NavigationStack(path:)` is used.
    var externalCount: (@MainActor () -> Int)?
    var externalTop: (@MainActor () -> (ObjectIdentifier, AnyHashable)?)?
    var externalAppend: (@MainActor (ObjectIdentifier, AnyHashable) -> Bool)?
    var externalPop: (@MainActor () -> Void)?

    /// The pushed pages that are mounted, and the pages (by node) that others cover.
    var pageDepths: [ViewIdentity: Int] = [:]
    var coveredPages: Set<UInt64> = []

    /// While the stack updates its own pages, what they register needs no update of the stack.
    var isUpdatingPages = false

    /// The first page came from a link in another column, which shows again when the page goes.
    var onLastPop: (@MainActor () -> Void)?

    /// Invalidates the owning `NavigationStack` node when internal stack state changes.
    var onStackChanged: (@MainActor () -> Void)?

    /// Stable dismiss action so pushed pages keep an identical `EnvironmentValues.dismiss` across reconciles.
    private(set) lazy var dismissAction = DismissAction { [weak self] in self?.pop() }

    var depth: Int { (externalCount?() ?? 0) + entries.count }

    var isEmpty: Bool { depth == 0 }

    private var pages: [Page] {
        entries.compactMap { if case .destination(let page) = $0 { page } else { nil } }
    }

    /// The page on top, if it isn't one of a value in the app's path.
    private var topEntry: StackEntry? {
        guard let externalCount, case .destination(let page)? = entries.last else { return entries.last }
        return page.valuesBelow >= externalCount() ? entries.last : nil
    }

    func registerDestination<Data: Hashable>(
        for dataType: Data.Type,
        factory: @escaping @MainActor (Data) -> AnyView
    ) {
        destinationFactories[ObjectIdentifier(dataType)] = { anyHash in
            guard let typed = anyHash.base as? Data else {
                return AnyView(EmptyView())
            }
            return factory(typed)
        }
        pagesMayHaveChanged()
    }

    /// A view under the page on top was updated, and with it the closure that builds the page.
    private func pagesMayHaveChanged() {
        if !isUpdatingPages, depth > 0 { onStackChanged?() }
    }

    /// The link was updated: a page that came from it is now built with its new closure.
    func updateDestination(from source: UInt64, build: @escaping @MainActor () -> AnyView) {
        for (index, entry) in entries.enumerated() {
            guard case .destination(var page) = entry, page.source == source else { continue }
            page.build = build
            entries[index] = .destination(page)
            pagesMayHaveChanged()
        }
    }

    func push<V: Hashable>(value: V) {
        let typeID = ObjectIdentifier(V.self)
        let hashable = AnyHashable(value)
        if let externalAppend {
            if externalAppend(typeID, hashable) {
                onStackChanged?()
            }
            return
        }
        entries.append(.value(typeID: typeID, hashable: hashable))
        onStackChanged?()
    }

    func pushDestination(
        from source: UInt64, build: @escaping @MainActor () -> AnyView, removed: (@MainActor () -> Void)? = nil
    ) {
        entries.append(.destination(Page(
            id: nextDestinationID, source: source, valuesBelow: externalCount?() ?? 0, build: build, removed: removed)))
        nextDestinationID += 1
        onStackChanged?()
    }

    func hasPage(from source: UInt64) -> Bool { pages.contains { $0.source == source } }

    /// Takes the page from `source` away, with those on it.
    func remove(from source: UInt64) {
        let index = entries.firstIndex { if case .destination(let page) = $0 { page.source == source } else { false } }
        guard let index, case .destination(let page) = entries[index] else { return }
        let gone = Array(entries[index...].dropFirst())
        entries.removeSubrange(index...)
        if let externalCount, let externalPop {
            for _ in 0..<max(externalCount() - page.valuesBelow, 0) { externalPop() }
        }
        finishRemoving(gone)
    }

    func pop() {
        if let externalPop, topEntry == nil {
            guard externalCount?() ?? 0 > 0 else { return }
            externalPop()
            removeUnsupported()
            finishRemoving([])
            return
        }
        guard let last = entries.popLast() else { return }
        finishRemoving([last])
    }

    func popToRoot() {
        onLastPop = nil
        guard depth > 0 else { return }
        let gone = entries
        entries = []
        if let externalCount, let externalPop {
            for _ in 0..<externalCount() { externalPop() }
        }
        finishRemoving(gone)
    }

    /// The app may have taken values off its path: the pages that were on them go too.
    func removeUnsupported() {
        guard let count = externalCount?(),
              let index = entries.firstIndex(where: { if case .destination(let page) = $0 { page.valuesBelow > count } else { false } })
        else { return }
        let gone = Array(entries[index...])
        entries.removeSubrange(index...)
        tell(gone)
    }

    private func finishRemoving(_ gone: [StackEntry]) {
        onStackChanged?()
        if depth == 0 {
            onLastPop?()
            onLastPop = nil
        }
        tell(gone)
    }

    private func tell(_ gone: [StackEntry]) {
        for case .destination(let page) in gone.reversed() { page.removed?() }
    }

    func canResolveTop() -> Bool {
        switch topEntry {
        case .destination: return true
        case .value(let typeID, _): return destinationFactories[typeID] != nil
        case nil:
            guard let (typeID, _) = externalTop?() else { return false }
            return destinationFactories[typeID] != nil
        }
    }

    func resolveTopDestination() -> (identityKey: _AnyHashableSendable, view: AnyView)? {
        let prefix: String, typeID: ObjectIdentifier, value: AnyHashable
        switch topEntry {
        case .destination(let page):
            return (_AnyHashableSendable("dest-\(page.id)"), page.build())
        case .value(let type, let hashable):
            (prefix, typeID, value) = ("val", type, hashable)
        case nil:
            guard let (type, hashable) = externalTop?() else { return nil }
            (prefix, typeID, value) = ("path", type, hashable)
        }
        let key = _AnyHashableSendable("\(prefix)-\(depth)-\(value.hashValue)")
        return (key, destinationFactories[typeID]?(value) ?? AnyView(Text(String(describing: value.base))))
    }
}

// MARK: - NavigationStack

public struct NavigationStack<Root: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    private enum PathMode: _ComparedInput {
        case internalStack
        case navigationPath(Binding<NavigationPath>)
        case typedArray(
            origin: _BindingOrigin?,
            count: @MainActor () -> Int,
            top: @MainActor () -> (ObjectIdentifier, AnyHashable)?,
            append: @MainActor (ObjectIdentifier, AnyHashable) -> Bool,
            pop: @MainActor () -> Void
        )

        func isSameInput(as other: PathMode) -> Bool {
            switch (self, other) {
            case (.internalStack, .internalStack):
                return true
            case (.navigationPath(let first), .navigationPath(let second)):
                return first.isSameInput(as: second)
            case (.typedArray(let firstOrigin, _, _, _, _), .typedArray(let secondOrigin, _, _, _, _)):
                return firstOrigin != nil && firstOrigin == secondOrigin
            default:
                return false
            }
        }
    }

    nonisolated(unsafe) private let pathMode: PathMode
    nonisolated(unsafe) public let root: Root

    nonisolated public init(@ViewBuilder root: () -> Root) {
        self.pathMode = .internalStack
        self.root = root()
    }

    nonisolated public init(path: Binding<NavigationPath>, @ViewBuilder root: () -> Root) {
        self.pathMode = .navigationPath(path)
        self.root = root()
    }

    nonisolated public init<Data: Hashable>(path: Binding<[Data]>, @ViewBuilder root: () -> Root) {
        self.pathMode = .typedArray(
            origin: path.origin,
            count: { path.wrappedValue.count },
            top: {
                guard let last = path.wrappedValue.last else { return nil }
                return (ObjectIdentifier(Data.self), AnyHashable(last))
            },
            append: { _, hashable in
                guard let typed = hashable.base as? Data else { return false }
                path.wrappedValue.append(typed)
                return true
            },
            pop: {
                if !path.wrappedValue.isEmpty {
                    path.wrappedValue.removeLast()
                }
            }
        )
        self.root = root()
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let coordinator: NavigationCoordinator
        if let existing = node.stateBackings[0] as? NavigationCoordinator {
            coordinator = existing
        } else {
            let created = NavigationCoordinator()
            node.stateBackings[0] = created
            coordinator = created
        }

        coordinator.onStackChanged = { [weak node] in
            node?.markDirty()
        }

        switch pathMode {
        case .internalStack:
            coordinator.externalCount = nil
            coordinator.externalTop = nil
            coordinator.externalAppend = nil
            coordinator.externalPop = nil
        case .navigationPath(let pathBinding):
            coordinator.externalCount = { pathBinding.wrappedValue.count }
            coordinator.externalTop = {
                guard let last = pathBinding.wrappedValue.entries.last else { return nil }
                return (last.typeID, last.value)
            }
            coordinator.externalAppend = { typeID, hashable in
                pathBinding.wrappedValue.entries.append(
                    NavigationPath.Entry(typeID: typeID, value: hashable)
                )
                return true
            }
            coordinator.externalPop = {
                pathBinding.wrappedValue.removeLast()
            }
        case .typedArray(_, let count, let top, let append, let pop):
            coordinator.externalCount = count
            coordinator.externalTop = top
            coordinator.externalAppend = append
            coordinator.externalPop = pop
        }

        var navEnv = environment
        if navEnv.navigationCoordinator !== coordinator { navEnv.navigationCoordinator = coordinator }
        let page = navEnv.enterPage(of: node)
        if navEnv.listSelection != nil { navEnv.listSelection = nil } // links inside a stack push, even in a selecting List's row
        let documentCommands = environment._documentCommands
        if documentCommands != nil { navEnv._documentCommands = nil }

        coordinator.removeUnsupported()
        let currentDepth = coordinator.depth
        var props = WidgetProperties()
        props.canGoBack = currentDepth > 0
        props.navigationDepth = currentDepth
        if page.isUsed { props.reportsSize = true }
        modifiers.applying(to: &props, environment: environment)

        let backAction: (@MainActor () -> Void)? = if currentDepth > 0 {
            { @MainActor in coordinator.pop() }
        } else {
            nil
        }
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .navigationStack, properties: props),
            action: backAction,
            geometryChanged: page.sizeChanged
        )

        if let documentCommands {
            _NavigationPages.reconcile(
                root: _DocumentBarContent(commands: documentCommands.items, content: root).preference(key: _IsInOwnBar.self, value: true),
                coordinator: coordinator, into: node, reconciler: reconciler, environment: navEnv
            ) { $0 }
        } else {
            _NavigationPages.reconcile(
                root: root, coordinator: coordinator, into: node, reconciler: reconciler, environment: navEnv
            ) { $0 }
        }
        reconciler.syncNativeChildren(of: node)
    }
}

private struct IsPageCoveredKey: EnvironmentKey {
    static var defaultValue: Bool { false }
}

extension EnvironmentValues {
    /// Whether another page covers the one this is in: nothing in it appears, disappears or starts tasks.
    var isPageCovered: Bool {
        get { self[IsPageCoveredKey.self] }
        set { self[IsPageCoveredKey.self] = newValue }
    }
}

/// The pages of a navigation stack: its root and what was pushed. Only the top one is shown;
/// the ones under it stay mounted, so their state is there when they show again. As in
/// SwiftUI they disappear and appear: `.onDisappear` runs and `.task` is cancelled when a page is
/// covered, and `.onAppear` and `.task` run again when it is not. Only the root is updated while it is
/// covered, since what it presents may have changed with it.
@MainActor
enum _NavigationPages {
    static func reconcile<Root: View>(
        root: Root,
        coordinator: NavigationCoordinator,
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        wrapPushed: (AnyView) -> AnyView
    ) {
        let depth = coordinator.depth
        let rootID = node.identity.appending(.slot(0))

        func page<V: View>(_ view: V, _ identity: ViewIdentity, _ environment: EnvironmentValues, storedIn container: Any.Type? = nil) -> ViewNode {
            let existing = node.childrenByIdentity[identity]
            let wasCovered = existing.map { coordinator.coveredPages.remove($0.nodeID) != nil } ?? false
            var environment = environment
            environment.startEditMode(of: identity, in: node)
            existing?.keep(ifSame: &environment)
            let result = reconciler.reconcile(
                view: view, existing: existing, identity: identity,
                environment: environment, modifiers: ModifierContext(), parent: node,
                storedIn: container
            )
            if wasCovered { uncover(result) }
            return result
        }

        guard depth > 0 else {
            let rootNode = page(root, rootID, environment, storedIn: NavigationStack<Root>.self)
            coordinator.pageDepths = [:]
            node.presentedChildren = nil
            reconciler.replaceChildren(of: node, with: [rootNode])
            return
        }

        // The root registers its `.navigationDestination(for:)` factories, also when the path
        // starts with pages on it, and again whenever it changes: the page on top is built with them.
        coordinator.isUpdatingPages = true
        var rootEnvironment = environment
        rootEnvironment.isPageCovered = true
        rootEnvironment.startEditMode(of: rootID, in: node)
        let covered = node.childrenByIdentity[rootID]
        if let covered, coordinator.coveredPages.insert(covered.nodeID).inserted { cover(covered) }
        let rootNode = reconciler.reconcile(
            view: root, existing: covered, identity: rootID,
            environment: rootEnvironment, modifiers: ModifierContext(), parent: node
        )
        if covered == nil { reconciler.replaceChildren(of: node, with: node.children + [rootNode]) }
        coordinator.isUpdatingPages = false
        if coordinator.depth != depth {
            // The root has just shown a page or taken one away.
            return self.reconcile(
                root: root, coordinator: coordinator, into: node, reconciler: reconciler, environment: environment, wrapPushed: wrapPushed)
        }
        var pages = node.children.filter { $0.identity == rootID || coordinator.pageDepths[$0.identity].map { $0 < depth } == true }
        for covered in pages where coordinator.coveredPages.insert(covered.nodeID).inserted { cover(covered) }

        if let resolved = coordinator.resolveTopDestination() {
            var pageEnvironment = environment
            pageEnvironment.dismiss = coordinator.dismissAction
            let identity = node.identity.appending(.explicit(resolved.identityKey))
            let top = page(wrapPushed(resolved.view), identity, pageEnvironment)
            coordinator.pageDepths = coordinator.pageDepths.filter { $0.value < depth }
            coordinator.pageDepths[identity] = depth
            pages.append(top)
            node.presentedChildren = [top]
        } else {
            node.presentedChildren = []
        }
        reconciler.replaceChildren(of: node, with: pages)
    }

    static func cover(_ root: ViewNode) {
        root.coveredLifecycleNodes.removeAll(keepingCapacity: true)
        guard root.hasLifecycleSubtree else { return }
        collectCover(root, into: &root.coveredLifecycleNodes)
    }

    private static func collectCover(_ node: ViewNode, into covered: inout [ViewNode]) {
        guard node.hasLifecycleSubtree else { return }
        let visibleChildren = node.presentedChildren ?? node.children
        for child in visibleChildren {
            collectCover(child, into: &covered)
        }
        if !node.seenThrough.isEmpty {
            for child in node.seenThrough.values {
                collectCover(child, into: &covered)
            }
        }
        var suspended = false
        if node.lastTaskIDEquals != nil {
            node.activeTask?.cancel()
            node.activeTask = nil
            suspended = true
        }
        if let onDisappear = node.onDisappear {
            node.onDisappear = nil
            suspended = true
            node.reconciler?.perform(.disappearance, onDisappear)
        }
        if node.hasAppeared {
            suspended = true
        }
        if suspended, node.onUncover != nil {
            node.needsUncoverAction = true
            covered.append(node)
        }
    }

    /// Re-runs stored lifecycle hooks (`.onAppear`, `.onDisappear`, `.onOpenURL`, `.task`) on nodes
    /// suspended during `cover(_:)` without clearing ancestor `evaluatedInputs` or forcing view re-evaluation.
    @discardableResult
    static func uncover(_ root: ViewNode) -> Bool {
        guard !root.coveredLifecycleNodes.isEmpty else { return false }
        let nodes = root.coveredLifecycleNodes
        root.coveredLifecycleNodes.removeAll(keepingCapacity: true)
        var ran = false
        for target in nodes {
            guard target.needsUncoverAction else { continue }
            target.needsUncoverAction = false
            guard let reconciler = target.reconciler, reconciler.isMounted(target) else { continue }
            target.onUncover?()
            ran = true
        }
        return ran
    }
}

/// The detail column of a `NavigationSplitView`: links in it push onto the column, as if it were
/// in a `NavigationStack`. A pushed page has a stack's title row and Back button; the column's
/// own content is shown as it is.
struct _ColumnNavigation<Content: View>: _BuiltinView {
    typealias Body = Never
    var body: Never { fatalError() }

    let content: Content
    let coordinator: NavigationCoordinator

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        coordinator.onStackChanged = { [weak node] in node?.markDirty() }
        var columnEnvironment = environment
        columnEnvironment.navigationCoordinator = coordinator
        columnEnvironment.leadingColumn = nil
        columnEnvironment.selectingColumn = nil
        let page = columnEnvironment.enterColumn(of: node, reconciler)
        defer { if page.isUsed { reconciler.syncNativeChildren(of: node) } }
        _NavigationPages.reconcile(
            root: content, coordinator: coordinator, into: node, reconciler: reconciler, environment: columnEnvironment
        ) { [coordinator] page in
            AnyView(_PushedPage(content: page, depth: coordinator.depth) { coordinator.pop() })
        }
    }
}

private extension EnvironmentValues {
    /// A column has no widget that knows its size, so it gets one once something in it asks.
    @MainActor mutating func enterColumn(of node: ViewNode, _ reconciler: Reconciler) -> _ScrollContainer {
        let page = enterPage(of: node)
        if _documentCommands != nil { _documentCommands = nil }
        if page.isUsed {
            var props = WidgetProperties()
            props.frame = FrameConstraints(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            props.reportsSize = true
            _ = reconciler.upsertWidget(
                on: node, descriptor: WidgetDescriptor(kind: .group, properties: props), geometryChanged: page.sizeChanged)
        }
        return page
    }
}

/// The sidebar or the middle column of a `NavigationSplitView`.
struct _LeadingColumnPage<Content: View>: _BuiltinView {
    typealias Body = Never
    var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content

    func _reconcile(
        into node: ViewNode, reconciler: Reconciler, environment: EnvironmentValues, modifiers: ModifierContext
    ) {
        var environment = environment
        let page = environment.enterColumn(of: node, reconciler)
        let id = node.identity.appending(.slot(0))
        let child = reconciler.reconcile(
            view: content, existing: node.childrenByIdentity[id], identity: id,
            environment: environment, modifiers: modifiers, parent: node
        )
        if page.isUsed { reconciler.attachChildren([child], to: node) } else { reconciler.replaceChildren(of: node, with: [child]) }
    }
}

private struct _PushedPage: _BuiltinView {
    typealias Body = Never
    var body: Never { fatalError() }

    let content: AnyView
    let depth: Int
    let pop: @MainActor () -> Void

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var props = WidgetProperties()
        props.canGoBack = true
        props.navigationDepth = depth
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .navigationStack, properties: props), action: pop)
        let childID = node.identity.appending(.slot(0))
        let child = reconciler.reconcile(
            view: content, existing: node.childrenByIdentity[childID], identity: childID,
            environment: environment, modifiers: ModifierContext(), parent: node
        )
        reconciler.attachChildren([child], to: node)
    }
}

// MARK: - NavigationLink (Destination & Value Forms)

public struct NavigationLink<LabelView: View, Destination: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    private enum Target {
        case destination(@MainActor () -> AnyView)
        case value(AnyHashable?, @MainActor (NavigationCoordinator) -> Void)
        case activation(Binding<Bool>)
    }

    public let title: String?
    nonisolated(unsafe) private let label: LabelView?
    nonisolated(unsafe) private let target: Target
    var activation: _LinkActivation?
    var isDetailLink = true

    /// The link of one with an activation: it only sets that.
    private init(activating link: Self, _ isActive: Binding<Bool>) {
        (title, label, target) = (link.title, link.label, .activation(isActive))
    }

    nonisolated public init(
        @ViewBuilder destination: @escaping @MainActor () -> Destination,
        @ViewBuilder label: () -> LabelView
    ) {
        self.title = nil
        self.label = label()
        self.target = .destination { AnyView(destination()) }
    }

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        @ViewBuilder destination: @escaping @MainActor () -> Destination
    ) where LabelView == Text {
        self.title = title
        self.label = nil
        self.target = .destination { AnyView(destination()) }
    }

    /// Legacy SwiftUI initializer taking a destination view value directly (`NavigationLink("Add", destination: AddView())`).
    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        destination: Destination
    ) where LabelView == Text {
        self.title = title
        self.label = nil
        nonisolated(unsafe) let dest = destination
        self.target = .destination { AnyView(dest) }
    }

    /// Legacy SwiftUI initializer taking a destination view value directly (`NavigationLink(destination: DetailView()) { ... }`).
    nonisolated public init(
        destination: Destination,
        @ViewBuilder label: () -> LabelView
    ) {
        self.title = nil
        self.label = label()
        nonisolated(unsafe) let dest = destination
        self.target = .destination { AnyView(dest) }
    }

    nonisolated public init<P: Hashable>(
        value: P?,
        @ViewBuilder label: () -> LabelView
    ) where Destination == Never {
        self.title = nil
        self.label = label()
        // Captured once into the main-actor push closure; SwiftUI only requires Hashable.
        nonisolated(unsafe) let value = value
        self.target = .value(value.map { AnyHashable($0) }) { coordinator in
            if let value {
                coordinator.push(value: value)
            }
        }
    }

    @_disfavoredOverload
    nonisolated public init<P: Hashable>(
        _ title: String,
        value: P?
    ) where LabelView == Text, Destination == Never {
        self.title = title
        self.label = nil
        // Captured once into the main-actor push closure; SwiftUI only requires Hashable.
        nonisolated(unsafe) let value = value
        self.target = .value(value.map { AnyHashable($0) }) { coordinator in
            if let value {
                coordinator.push(value: value)
            }
        }
    }

    nonisolated public init<P: Hashable>(
        _ titleKey: LocalizedStringKey,
        value: P?
    ) where LabelView == Text, Destination == Never {
        self.init(titleKey.stringValue, value: value)
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        if let activation {
            reconciler.releaseWidget(of: node)
            let id = node.identity.appending(.slot(1))
            let child = reconciler.reconcile(
                view: Self(activating: self, activation.isActive)
                    .navigationDestination(isPresented: activation.isActive, destination: activation.destination),
                existing: node.childrenByIdentity[id], identity: id,
                environment: environment, modifiers: modifiers, parent: node
            )
            reconciler.replaceChildren(of: node, with: [child])
            return
        }
        var props = WidgetProperties()
        props.title = title
        modifiers.applying(to: &props, environment: environment)
        let list = environment.listSelection
        if case .value(let value?, _) = target, let list {
            props.isSelected = list.isSelected(value)
        }

        let isDisabled = props.isDisabled ?? false
        let coordinator = environment.navigationCoordinator
        let column = isDetailLink ? environment.leadingColumn.flatMap { $0.detail === coordinator ? $0 : nil } : nil
        let linkTarget = target
        let source = node.nodeID
        if case .destination(let build) = target { coordinator?.updateDestination(from: source, build: build) }

        let action: (@MainActor () -> Void)? = if isDisabled {
            nil
        } else {
            {
                switch linkTarget {
                case .activation(let isActive): isActive.wrappedValue = true
                case .destination(let build):
                    let push = { @MainActor in coordinator?.pushDestination(from: source, build: build) ?? () }
                    if let column { column.link(push) } else { push() }
                case .value(let value, let pushValue):
                    // In a List(selection:) (e.g. a NavigationSplitView sidebar) the value is the
                    // row's selection, as in SwiftUI; elsewhere it is pushed onto the stack.
                    if let value, let list, list.select(value) { return }
                    guard let coordinator else { return }
                    if let column { column.link { pushValue(coordinator) } } else { pushValue(coordinator) }
                }
            }
        }

        let spring = environment.springLoading(on: node, &props, action)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .navigationLink, properties: props),
            action: action,
            hoverChanged: spring?.heldOver,
            dropReceived: spring?.dropped
        )

        if let label {
            let childID = node.identity.appending(.slot(0))
            let childNode = reconciler.reconcile(
                view: label,
                existing: node.childrenByIdentity[childID],
                identity: childID,
                environment: environment,
                modifiers: ModifierContext(),
                parent: node
            )
            reconciler.attachChildren([childNode], to: node)
        }
    }
}

// MARK: - .navigationDestination Modifiers

public struct _NavigationDestinationForTypeView<Content: View, Data: Hashable, Destination: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let dataType: Data.Type
    let destination: @MainActor (Data) -> Destination

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let builder = destination
        environment.navigationCoordinator?.registerDestination(for: dataType) { value in
            AnyView(builder(value))
        }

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
    }
}

public struct _NavigationDestinationPresentedView<Content: View, Destination: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let isPresented: Binding<Bool>
    let destination: @MainActor () -> Destination

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let isShown = isPresented.wrappedValue
        if let coordinator = environment.navigationCoordinator {
            let source = node.nodeID, binding = isPresented, destination = destination
            let build = { @MainActor in AnyView(destination()) }
            switch (isShown, coordinator.hasPage(from: source)) {
            case (true, false):
                let push = { @MainActor in
                    coordinator.pushDestination(from: source, build: build) { binding.wrappedValue = false }
                }
                if let column = environment.leadingColumn, column.detail === coordinator { column.link(push) } else { push() }
            case (true, true): coordinator.updateDestination(from: source, build: build)
            case (false, true): coordinator.remove(from: source)
            case (false, false): break
            }
        }
        // Outside a stack there is nothing to push it on: it is shown in place.
        if isShown, environment.navigationCoordinator == nil {
            var destEnv = environment
            let binding = isPresented
            destEnv.dismiss = node.cachedDismiss {
                binding.wrappedValue = false
            }
            let destID = node.identity.appending(.slot(1))
            let destNode = reconciler.reconcile(
                view: reconciler.tracked(node) { destination() },
                existing: node.childrenByIdentity[destID],
                identity: destID,
                environment: destEnv,
                modifiers: modifiers,
                parent: node
            )
            reconciler.replaceChildren(of: node, with: [destNode])
        } else {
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
        }
    }
}

public extension View {
    func navigationDestination<D: Hashable, C: View>(
        for data: D.Type,
        @ViewBuilder destination: @escaping @MainActor (D) -> C
    ) -> _NavigationDestinationForTypeView<Self, D, C> {
        _NavigationDestinationForTypeView(content: self, dataType: data, destination: destination)
    }

    func navigationDestination<V: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder destination: @escaping @MainActor () -> V
    ) -> _NavigationDestinationPresentedView<Self, V> {
        _NavigationDestinationPresentedView(
            content: self,
            isPresented: isPresented,
            destination: destination
        )
    }
}
