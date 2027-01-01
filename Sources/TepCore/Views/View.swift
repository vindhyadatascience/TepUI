@_exported import Foundation
#if os(Linux) && canImport(FoundationNetworking)
@_exported import FoundationNetworking
#endif
#if (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)) && canImport(CoreGraphics)
@_exported import CoreGraphics
#elseif !(os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))
@_exported import TepCoreGraphics
#endif
#if canImport(Observation)
@_exported import Observation
#endif

// Core SwiftUI-compatible `View` protocol, `@ViewBuilder`, structural combinators,
// and `ForEach` keyed collection view.

@MainActor @preconcurrency
public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Self.Body { get }
}

/// Internal protocol conformed to by primitive, container, and structural views
/// handled directly by `Reconciler`.
@MainActor
protocol _BuiltinView: View {
    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    )
}

/// A control, which has a height of its own whatever it is offered.
protocol _ControlView: _BuiltinView {
    /// Whether it is also only as wide as its label.
    static var hugsLabel: Bool { get }
}

extension _ControlView {
    static var hugsLabel: Bool { false }
}

extension Never: View {
    public var body: Never {
        fatalError("Never.body should never be evaluated")
    }
}

extension Optional: View, _BuiltinView where Wrapped: View {
    public var body: _OptionalView<Wrapped> {
        _OptionalView(self)
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        if let wrapped = self {
            let childIdentity = node.identity.appending(.branch(true))
            let existing = node.childrenByIdentity[childIdentity]
            let childNode = reconciler.reconcile(
                view: wrapped,
                existing: existing,
                identity: childIdentity,
                environment: environment,
                modifiers: modifiers,
                parent: node,
                storedIn: Self.self
            )
            reconciler.replaceChildren(of: node, with: [childNode])
        } else {
            reconciler.replaceChildren(of: node, with: [])
        }
    }
}

// MARK: - @ViewBuilder

@resultBuilder
public enum ViewBuilder {
    public static func buildBlock() -> EmptyView {
        EmptyView()
    }

    public static func buildBlock<Content: View>(_ content: Content) -> Content {
        content
    }

    public static func buildBlock<each Content: View>(_ content: repeat each Content) -> TupleView<repeat each Content> {
        TupleView(repeat each content)
    }

    public static func buildOptional<Content: View>(_ content: Content?) -> _OptionalView<Content> {
        _OptionalView(content)
    }

    public static func buildEither<TrueContent: View, FalseContent: View>(
        first content: TrueContent
    ) -> _ConditionalView<TrueContent, FalseContent> {
        .first(content)
    }

    public static func buildEither<TrueContent: View, FalseContent: View>(
        second content: FalseContent
    ) -> _ConditionalView<TrueContent, FalseContent> {
        .second(content)
    }

    public static func buildLimitedAvailability<Content: View>(_ content: Content) -> Content {
        content
    }
}

// MARK: - Structural Views

public struct EmptyView: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated public init() {}

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        reconciler.replaceChildren(of: node, with: [])
    }
}

/// The views that were listed in a view builder.
@MainActor
protocol _ListedViews {
    var listedViews: [AnyView] { get }
}

extension TupleView: _ListedViews {
    var listedViews: [AnyView] {
        var views: [AnyView] = []
        for view in repeat each value { views.append(AnyView(view)) }
        return views
    }
}

public struct TupleView<each Content: View>: _BuiltinView, _ComparedInput {
    public typealias Body = Never
    public var body: Never { fatalError() }

    /// Shared, not held by value: every view on the way down has several copies of what is in it on
    /// the stack, and a screen would be thousands of bytes in each.
    private final class Storage: @unchecked Sendable {
        let value: (repeat each Content)
        /// Another one that this was compared with and isn't the same as. Each view around asks again, so that what changes
        /// deep inside would be looked for once for every level.
        @MainActor var different: ObjectIdentifier?
        init(_ value: (repeat each Content)) { self.value = value }
    }

    private let storage: Storage
    nonisolated public var value: (repeat each Content) { storage.value }

    nonisolated public init(_ value: repeat each Content) {
        storage = Storage((repeat each value))
    }

    func isSameInput(as other: Self) -> Bool {
        if storage === other.storage { return true }
        if storage.different == ObjectIdentifier(other.storage) { return false }
        for (first, second) in repeat (each value, each other.value) {
            if !SameInputs.areSame(first, second) {
                storage.different = ObjectIdentifier(other.storage)
                return false
            }
        }
        return true
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var newChildren: [ViewNode] = []
        var slot = 0
        for childView in repeat each value {
            let childIdentity = node.identity.appending(.slot(slot))
            let existing = node.childrenByIdentity[childIdentity]
            let childNode = reconciler.reconcile(
                view: childView,
                existing: existing,
                identity: childIdentity,
                environment: environment,
                modifiers: modifiers,
                parent: node,
                storedIn: Self.self
            )
            newChildren.append(childNode)
            slot += 1
        }
        reconciler.replaceChildren(of: node, with: newChildren)
    }
}

public struct _OptionalView<Content: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) public let content: Content?

    nonisolated public init(_ content: Content?) {
        self.content = content
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        if let content {
            let childIdentity = node.identity.appending(.branch(true))
            let existing = node.childrenByIdentity[childIdentity]
            let childNode = reconciler.reconcile(
                view: content,
                existing: existing,
                identity: childIdentity,
                environment: environment,
                modifiers: modifiers,
                parent: node,
                storedIn: Self.self
            )
            reconciler.replaceChildren(of: node, with: [childNode])
        } else {
            reconciler.replaceChildren(of: node, with: [])
        }
    }
}

public enum _ConditionalView<TrueContent: View, FalseContent: View>: _BuiltinView, _ComparedInput {
    public typealias Body = Never
    public var body: Never { fatalError() }

    case first(TrueContent)
    case second(FalseContent)

    func isSameInput(as other: Self) -> Bool {
        switch (self, other) {
        case (.first(let a), .first(let b)): SameInputs.areSame(a, b)
        case (.second(let a), .second(let b)): SameInputs.areSame(a, b)
        default: false
        }
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        switch self {
        case .first(let content):
            let childIdentity = node.identity.appending(.branch(true))
            let existing = node.childrenByIdentity[childIdentity]
            let childNode = reconciler.reconcile(
                view: content,
                existing: existing,
                identity: childIdentity,
                environment: environment,
                modifiers: modifiers,
                parent: node,
                storedIn: Self.self
            )
            reconciler.replaceChildren(of: node, with: [childNode])
        case .second(let content):
            let childIdentity = node.identity.appending(.branch(false))
            let existing = node.childrenByIdentity[childIdentity]
            let childNode = reconciler.reconcile(
                view: content,
                existing: existing,
                identity: childIdentity,
                environment: environment,
                modifiers: modifiers,
                parent: node,
                storedIn: Self.self
            )
            reconciler.replaceChildren(of: node, with: [childNode])
        }
    }
}

// MARK: - ForEach (Keyed Identity Reconciliation)

public struct _IndexedBindingElement<Index, ID: Hashable> {
    public let index: Index
    public let id: ID
}

/// What a `ForEach` was last evaluated with.
final class _KeptRows<Rows>: _AnyKeptRows {
    let view: Rows
    /// An `[ID]`, unless some rows have the same.
    let ids: Any?
    init(_ view: Rows, ids: Any?) { (self.view, self.ids) = (view, ids) }
}

class _AnyKeptRows {
    /// Whether only the `ForEach` itself is another one now, so that rows whose element is the same can stay.
    var isAroundSame = false
    /// Whether some of the rows are selected now that weren't, or the other way round.
    var isSelectionNew = false
}

public struct ForEach<Data: RandomAccessCollection, ID: Hashable, Content: View>: _BuiltinView, _ComparedInput {
    public typealias Body = Never
    public var body: Never { fatalError() }

    // Immutable and set only by the (nonisolated, as in SwiftUI) initializers; read only while
    // reconciling on the main actor. Not Sendable, hence nonisolated(unsafe).
    nonisolated(unsafe) public let data: Data
    nonisolated(unsafe) let idProvider: (Data.Element) -> ID
    package let content: @MainActor (Data.Element) -> Content
    /// Where the id is, unless the type of the elements says so.
    nonisolated(unsafe) private var idPath: AnyKeyPath?

    func isSameInput(as other: Self) -> Bool {
        idPath == other.idPath && SameInputs.areSame(content, other.content) && SameInputs.areIdentical(data, other.data)
    }

    private typealias Row = (id: ID, content: Content)

    /// Leaves out the first and the last of `rows` that `node` shows already, by moving the bounds of the `old` and `new` part.
    /// False if a row has an id that another one has as well, which is for the slow way to sort out.
    private func trim(
        _ rows: inout ArraySlice<Row>, old: inout Range<Int>, new: inout Range<Int>, ids: [ID], on node: ViewNode,
        isShowing: (Row, ViewNode) -> Bool
    ) -> Bool {
        while let row = rows.first, let place = old.first, ids[place] == row.id, isShowing(row, node.children[place]) {
            rows.removeFirst()
            (old, new) = (old.dropFirst(), new.dropFirst())
        }
        while let row = rows.last, let place = old.last, ids[place] == row.id, isShowing(row, node.children[place]) {
            rows.removeLast()
            (old, new) = (old.dropLast(), new.dropLast())
        }
        if ids[old].elementsEqual(rows.lazy.map(\.id)) { return true }
        let replaced = Set(ids[old])
        guard Set(rows.map(\.id)).count == rows.count else { return false }
        return rows.allSatisfy {
            replaced.contains($0.id) || node.childrenByIdentity[node.identity.appending(.explicit(_AnyHashableSendable($0.id)))] == nil
        }
    }

    nonisolated public init(
        _ data: Data,
        id: KeyPath<Data.Element, ID>,
        @ViewBuilder content: @escaping @MainActor (Data.Element) -> Content
    ) {
        self.data = data
        self.idProvider = { $0[keyPath: id] }
        self.idPath = id
        self.content = content
    }

    nonisolated public init(
        _ data: Data,
        @ViewBuilder content: @escaping @MainActor (Data.Element) -> Content
    ) where Data.Element: Identifiable, Data.Element.ID == ID {
        self.data = data
        self.idProvider = { $0.id }
        self.content = content
    }

    nonisolated public init(
        _ data: Range<Int>,
        @ViewBuilder content: @escaping @MainActor (Int) -> Content
    ) where Data == Range<Int>, ID == Int {
        self.data = data
        self.idProvider = { $0 }
        self.content = content
    }

    nonisolated public init<C: MutableCollection & RandomAccessCollection>(
        _ data: Binding<C>,
        id: KeyPath<C.Element, ID>,
        @ViewBuilder content: @escaping (Binding<C.Element>) -> Content
    ) where Data == [_IndexedBindingElement<C.Index, ID>] {
        let snapshot = data.current
        self.data = snapshot.indices.map { idx in
            _IndexedBindingElement(index: idx, id: snapshot[idx][keyPath: id])
        }
        self.idProvider = { $0.id }
        // Used on the main thread only, as all of a view.
        nonisolated(unsafe) let id = id, content = content
        self.content = { entry in
            nonisolated(unsafe) let itemID = entry.id
            nonisolated(unsafe) let fallbackIndex = entry.index
            let elementBinding = Binding<C.Element>(
                get: {
                    let current = data.wrappedValue
                    if let matched = current.first(where: { $0[keyPath: id] == itemID }) {
                        return matched
                    }
                    return current[fallbackIndex]
                },
                set: { newValue in
                    var current = data.wrappedValue
                    if let matchedIdx = current.firstIndex(where: { $0[keyPath: id] == itemID }) {
                        current[matchedIdx] = newValue
                    } else if current.indices.contains(fallbackIndex) {
                        current[fallbackIndex] = newValue
                    }
                    data.wrappedValue = current
                }
            )
            return content(elementBinding)
        }
    }

    nonisolated public init<C: MutableCollection & RandomAccessCollection>(
        _ data: Binding<C>,
        @ViewBuilder content: @escaping (Binding<C.Element>) -> Content
    ) where Data == [_IndexedBindingElement<C.Index, ID>], C.Element: Identifiable, C.Element.ID == ID {
        self.init(data, id: \.id, content: content)
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let last = node.keptRows?.isAroundSame == true ? node.keptRows as? _KeptRows<Self> : nil
        node.keptRows = nil
        let onDelete = environment.listOnDelete
        let onMove = environment.listOnMove
        let hasEditActions = onDelete != nil || onMove != nil
        let movable = movableRows(on: node, environment: environment)
        let drops = environment.rowInsert == nil ? nil : node.stateBackings[110] as? _RowDrops ?? _RowDrops()
        node.stateBackings[110] = drops
        if drops != nil || environment.reorderContainer != nil || node.stateBackings[122] != nil {
            takeFirstDrops(on: node, movable, environment)
        }
        let isEditing: Bool
        if hasEditActions {
            isEditing = reconciler.tracked(node) { environment.editMode?.wrappedValue.isEditing } == true
            node.reevaluateSelf = { [weak reconciler, weak node] in
                guard let reconciler, let node else { return }
                self._reconcile(
                    into: node,
                    reconciler: reconciler,
                    environment: node.environment,
                    modifiers: modifiers
                )
                reconciler.propagateChildAttachmentUpward(from: node)
            }
        } else {
            isEditing = false
        }

        var childEnv = environment
        if childEnv.listOnDelete != nil { childEnv.listOnDelete = nil }
        if childEnv.listOnMove != nil { childEnv.listOnMove = nil }
        if childEnv.reorderCollection != nil { childEnv.reorderCollection = nil } // for the items of this one
        if childEnv.rowInsert != nil { childEnv.rowInsert = nil }

        let total = data.count
        let built = _LazyRows.builtRows(of: total, in: node, reconciler: reconciler)
        node.revealRow = built.count == total ? nil : { [weak node, data, idProvider] id in
            guard let node, let row = data.firstIndex(where: { _AnyHashableSendable(idProvider($0)) == id }) else { return false }
            _LazyRows.reveal(data.distance(from: data.startIndex, to: row), in: node)
            return true
        }
        node.revealAllRows = built.count == total || total > _LazyRows.threshold(reconciler.backend.rowsBuiltFirst) ? nil : { [weak node] in
            if let node { _LazyRows.reveal(0, in: node) }
        }
        // Rows that can be edited, moved or dropped on, or that aren't all there, depend on more than this.
        let isPlain = !hasEditActions && movable == nil && drops == nil && built.count == total
        // In a list, a row also shows whether it is selected.
        let list = environment.listOfRows
        let showsElements = list == nil || (list === environment.listSelection && environment.rowMenu == nil)
        let reselected = list?.changedRows(in: node) ?? []
        // Of the rows there were, and of those there are, the part to do again. If nothing around them has changed, and no row
        // shows more than its element, that is from the first to the last one that differs.
        var old = 0..<node.children.count, new = built
        var lastIDs = isPlain && showsElements && !_LazyRows.isWindowed(node) ? last?.ids as? [ID] : nil
        if lastIDs?.count != old.count { lastIDs = nil }
        if lastIDs != nil, let last, !last.isSelectionNew, idPath == last.view.idPath, SameInputs.areSame(content, last.view.content),
           let before = last.view.data as? [Data.Element], let now = data as? [Data.Element],
           let changed = SameInputs.changedPart(from: before, to: now) { (old, new) = changed }
        func make() -> ArraySlice<Row> {
            reconciler.tracked(node) { data.dropFirst(new.lowerBound).prefix(new.count).map { (idProvider($0), content($0)) } }[...]
        }
        func isShowing(_ row: Row, on child: ViewNode) -> Bool {
            (reselected.isEmpty || !reselected.contains(AnyHashable(row.id))) && reconciler.isShowing(row.content, on: child)
        }
        var rows = make()
        if let ids = lastIDs, !trim(&rows, old: &old, new: &new, ids: ids, on: node, isShowing: isShowing) {
            (lastIDs, new) = (nil, built)
            rows = make()
        }
        // As when another row is selected.
        let sameIDs = old == new ? lastIDs : nil
        let isMoving = _LazyRows.isMoving(node)
        if let list, sameIDs == nil, !isMoving { list.forget(lastIDs.map { $0[old].map { AnyHashable($0) } }, in: node) }
        var newChildren: [ViewNode] = []
        newChildren.reserveCapacity(new.count)
        var timesSeen: [ID: Int] = [:]
        timesSeen.reserveCapacity(rows.count)
        for (idx, (id, rowContent)) in zip(new, rows) {
            if let sameIDs, sameIDs[idx] == id, isShowing((id, rowContent), on: node.children[idx]) {
                newChildren.append(node.children[idx])
                continue
            }
            var childIdentity = node.identity.appending(.explicit(_AnyHashableSendable(id)))
            // Rows with the same id are an app bug, but each still needs a node of its own.
            if let repeats = timesSeen[id] {
                childIdentity = childIdentity.appending(.slot(repeats))
                timesSeen[id] = repeats + 1
            } else {
                timesSeen[id] = 1
            }
            let existing = node.childrenByIdentity[childIdentity]
            if isMoving, let existing {
                newChildren.append(existing)
                continue
            }
            let childNode: ViewNode
            var modifiers = modifiers
            var childEnv = childEnv
            if let index = environment.listOfRows?.index(of: AnyHashable(id)) {
                modifiers.listRowIndex = index
                modifiers.listRowIsSelected = environment.listSelection?.isSelected(AnyHashable(id)) ?? false
                childEnv.listOfRows = nil // what is in the row isn't a row
            }
            if let targets = environment.scrollTargets.forRows {
                modifiers.positionSources = (modifiers.positionSources ?? []) + [targets.source(for: _AnyHashableSendable(id))]
                childEnv.scrollTargets.forRows = nil
            }
            if let row = movable?.row(for: AnyHashable(id)) {
                modifiers.movableRow = row
                modifiers.dragPayload = row.payload
            }
            if let insert = environment.rowInsert { modifiers.rowDrop = drops?.row(for: AnyHashable(id), at: idx, insert) }
            let visibility = environment.scrollTargets.visibilityForRows
            if !visibility.isEmpty { childEnv.scrollTargets.visibilityForRows = [] }
            let menu = environment.rowMenu?(AnyHashable(id))
            if menu != nil { childEnv.rowMenu = nil }
            existing?.keep(ifSame: &childEnv)
            existing?.keep(ifSame: &modifiers)
            if hasEditActions {
                let rowIdx = idx
                let editableRow = _EditableRowHost(
                    content: rowContent,
                    isEditing: isEditing,
                    index: rowIdx,
                    count: total,
                    onDelete: onDelete,
                    onMove: onMove,
                    movable: menu == nil ? modifiers.movableRow : nil,
                    sharedEditing: nil,
                    delegatesToSection: true
                )
                if let menu {
                    childNode = reconciler.reconcile(
                        view: menu.around(editableRow),
                        existing: existing,
                        identity: childIdentity,
                        environment: childEnv,
                        modifiers: modifiers,
                        parent: node
                    )
                } else if !visibility.isEmpty {
                    childNode = reconciler.reconcile(
                        view: _VisibilityTarget(content: editableRow, id: _AnyHashableSendable(id), observers: visibility),
                        existing: existing,
                        identity: childIdentity,
                        environment: childEnv,
                        modifiers: modifiers,
                        parent: node
                    )
                } else {
                    childNode = reconciler.reconcile(
                        view: editableRow,
                        existing: existing,
                        identity: childIdentity,
                        environment: childEnv,
                        modifiers: modifiers,
                        parent: node
                    )
                }
            } else if let menu {
                childNode = reconciler.reconcile(
                    view: menu.around(rowContent),
                    existing: existing,
                    identity: childIdentity,
                    environment: childEnv,
                    modifiers: modifiers,
                    parent: node
                )
            } else if !visibility.isEmpty {
                childNode = reconciler.reconcile(
                    view: _VisibilityTarget(content: rowContent, id: _AnyHashableSendable(id), observers: visibility),
                    existing: existing,
                    identity: childIdentity,
                    environment: childEnv,
                    modifiers: modifiers,
                    parent: node
                )
            } else {
                childNode = reconciler.reconcile(
                    view: rowContent,
                    existing: existing,
                    identity: childIdentity,
                    environment: childEnv,
                    modifiers: modifiers,
                    parent: node
                )
            }
            newChildren.append(childNode)
        }
        if var ids = lastIDs {
            ids.replaceSubrange(old, with: rows.map(\.id))
            node.keptRows = _KeptRows(self, ids: ids)
            return reconciler.replaceChildren(of: node, in: old, with: newChildren)
        }
        // Others than plain rows stay as they are only all together.
        node.keptRows = isPlain || (movable == nil && drops == nil && environment.rowMenu == nil)
            ? _KeptRows(self, ids: isPlain && timesSeen.count == rows.count ? rows.map(\.id) : nil) : nil
        _LazyRows.unmountRows(
            notIn: newChildren,
            of: node,
            ids: { Set(data.map { _AnyHashableSendable(idProvider($0)) }) },
            reconciler: reconciler
        )
        movable?.keep(Set(rows.map { AnyHashable($0.id) }))
        newChildren = _LazyRows.addingPlaceholders(to: newChildren, built: built, total: total, in: node, reconciler: reconciler)
        reconciler.replaceChildren(of: node, with: newChildren)
    }
}

extension ForEach {
    @inline(never)
    private func takeFirstDrops(on node: ViewNode, _ movable: _ReorderCollection?, _ environment: EnvironmentValues) {
        guard data.isEmpty else { return _EmptyDrops.set(nil, for: node) }
        if let insert = environment.rowInsert {
            let row = _RowDrop()
            row.insert = insert
            _EmptyDrops.set({ row.receive($0, at: $1) }, for: node)
        } else if environment.reorderContainer != nil, let movable {
            _EmptyDrops.set({ movable.receiveFirst($0, at: $1) }, for: node)
        } else {
            _EmptyDrops.set(nil, for: node)
        }
    }
}

// MARK: - AnyView

public struct AnyView: _BuiltinView, _ComparedInput {
    public typealias Body = Never
    public var body: Never { fatalError() }

    private let wrappedTypeID: ObjectIdentifier
    nonisolated(unsafe) private let wrapped: any View
    var content: any View { wrapped }
    private let reconcileBody: @MainActor (ViewNode, Reconciler, EnvironmentValues, ModifierContext) -> ViewNode

    func isSameInput(as other: AnyView) -> Bool { SameInputs.areSame(anything: wrapped, other.wrapped) }

    nonisolated public init<V: View>(erasing view: V) { self.init(view) }

    nonisolated public init<V: View>(_ view: V) {
        self.wrappedTypeID = ObjectIdentifier(V.self)
        self.wrapped = view
        nonisolated(unsafe) let capturedView = view
        self.reconcileBody = { parentNode, reconciler, environment, modifiers in
            let childIdentity = parentNode.identity.appending(.slot(0))
            let existing = parentNode.childrenByIdentity[childIdentity]
            return reconciler.reconcile(
                view: capturedView,
                existing: existing,
                identity: childIdentity,
                environment: environment,
                modifiers: modifiers,
                parent: parentNode,
                storedIn: AnyView.self
            )
        }
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childNode = reconcileBody(node, reconciler, environment, modifiers)
        reconciler.replaceChildren(of: node, with: [childNode])
    }

    var _holdsSeveral: Bool { _SubviewOwner.holdsSeveral(wrapped) }

    func _extractSubviews(into result: inout [Subview], nextID: inout _PlaceCounter, inheritedValues: ContainerValues) {
        // Another type is another view.
        var inner = nextID.inner(.explicit(_AnyHashableSendable(wrappedTypeID)))
        _collectSubviews(from: wrapped, into: &result, nextID: &inner, inheritedValues: inheritedValues)
    }
}
