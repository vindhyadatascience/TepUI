// The looks of bars, sheets, lists and buttons, and what a row allows.

import Foundation

/// Which edits a row of a `ForEach` allows: its content says so, its buttons show it.
@MainActor
final class _RowEditing: ObservableObject {
    @Published var isDeleteDisabled = false {
        didSet { if oldValue != isDeleteDisabled { notifyObservers() } }
    }
    @Published var isMoveDisabled = false {
        didSet { if oldValue != isMoveDisabled { notifyObservers() } }
    }
    private var observers: [UInt64: @MainActor () -> Void] = [:]

    func observe(id: UInt64, _ action: @escaping @MainActor () -> Void) {
        observers[id] = action
    }

    func stopObserving(id: UInt64) {
        observers.removeValue(forKey: id)
    }

    private func notifyObservers() {
        for observer in observers.values { observer() }
    }
}

private struct RowEditingKey: EnvironmentKey {
    static var defaultValue: _RowEditing? { nil }
}

/// Carries edit state from a `ForEach` to the first `Section` of an item so `Section` can wrap
/// only its first row in place without resetting row or section `@State`.
@MainActor
final class _SectionRowEdit {
    let isEditing: Bool
    let index: Int
    let count: Int
    let onDelete: (@MainActor (IndexSet) -> Void)?
    let onMove: (@MainActor (IndexSet, Int) -> Void)?
    let movable: _MovableRow?
    let editing: _RowEditing
    weak var claimedBy: ViewNode?

    init(
        isEditing: Bool,
        index: Int,
        count: Int,
        onDelete: (@MainActor (IndexSet) -> Void)?,
        onMove: (@MainActor (IndexSet, Int) -> Void)?,
        movable: _MovableRow?,
        editing: _RowEditing
    ) {
        self.isEditing = isEditing
        self.index = index
        self.count = count
        self.onDelete = onDelete
        self.onMove = onMove
        self.movable = movable
        self.editing = editing
    }
}

private struct SectionRowEditKey: EnvironmentKey {
    static var defaultValue: _SectionRowEdit? { nil }
}

extension EnvironmentValues {
    var rowEditing: _RowEditing? {
        get { self[RowEditingKey.self] }
        set { self[RowEditingKey.self] = newValue }
    }

    var sectionRowEdit: _SectionRowEdit? {
        get { self[SectionRowEditKey.self] }
        set { self[SectionRowEditKey.self] = newValue }
    }
}

private struct RowEditingView<Content: View>: View {
    let content: Content
    let part: ReferenceWritableKeyPath<_RowEditing, Bool>
    let isDisabled: Bool
    @Environment(\.rowEditing) private var row

    var body: some View {
        if let row, row[keyPath: part] != isDisabled { row[keyPath: part] = isDisabled }
        return content
    }
}

/// Stable host for an item of a `ForEach` with `.onDelete` / `.onMove`.
///
/// Keeps `content` at a constant child identity across `editMode` toggles so row and section
/// `@State` survives entering and leaving edit mode. When not editing, this node owns no native
/// widget (so `NavigationLink` / `Button` rows remain direct children of `List`). When editing, it
/// wraps only the item's first row widget in an `.hStack` alongside `_RowEditButtons`, leaving any
/// subsequent rows as sibling rows in the enclosing container (or delegating to the first `Section`
/// when the item is a `Section`).
struct _EditableRowHost<Content: View>: _BuiltinView {
    typealias Body = Never
    var body: Never { fatalError() }

    let content: Content
    let isEditing: Bool
    let index: Int
    let count: Int
    let onDelete: (@MainActor (IndexSet) -> Void)?
    let onMove: (@MainActor (IndexSet, Int) -> Void)?
    let movable: _MovableRow?
    let sharedEditing: _RowEditing?
    let delegatesToSection: Bool

    private final class LayoutMemo {
        var firstIsSection = false
        var suppressSectionDelegation = false
        /// The same object at each update while nothing is edited: a new one would be a change for all views in the row.
        var idle: _SectionRowEdit?
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let editing: _RowEditing
        if let sharedEditing {
            editing = sharedEditing
        } else if let existing = node.stateBackings[201] as? _RowEditing {
            editing = existing
        } else {
            let fresh = _RowEditing()
            node.stateBackings[201] = fresh
            editing = fresh
        }
        let memo: LayoutMemo
        if let existing = node.stateBackings[202] as? LayoutMemo {
            memo = existing
        } else {
            let fresh = LayoutMemo()
            node.stateBackings[202] = fresh
            memo = fresh
        }

        let nodeID = node.nodeID
        editing.observe(id: nodeID) { [weak node, weak editing] in
            guard let node else {
                editing?.stopObserving(id: nodeID)
                return
            }
            node.markDirty()
        }
        let contentID = node.identity.appending(.slot(0))
        let existingContent = node.childrenByIdentity[contentID]
        let allowSectionDelegation = delegatesToSection && !memo.suppressSectionDelegation

        func makeContentEnv(_ sectionEdit: _SectionRowEdit?) -> EnvironmentValues {
            var env = environment
            env.rowEditing = editing
            env.sectionRowEdit = sectionEdit
            return env
        }

        func makeContentModifiers(forSection: Bool) -> ModifierContext {
            guard isEditing else { return modifiers }
            if forSection {
                var stripped = modifiers
                stripped.movableRow = nil
                stripped.dragPayload = nil
                return stripped
            }
            return ModifierContext()
        }

        var sectionEdit = !allowSectionDelegation ? nil : !isEditing && memo.idle != nil ? memo.idle
            : _SectionRowEdit(
                isEditing: isEditing,
                index: index,
                count: count,
                onDelete: onDelete,
                onMove: onMove,
                movable: movable,
                editing: editing
            )
        memo.idle = isEditing ? nil : sectionEdit

        var contentNode = reconciler.reconcile(
            view: content,
            existing: existingContent,
            identity: contentID,
            environment: makeContentEnv(sectionEdit),
            modifiers: makeContentModifiers(forSection: memo.firstIsSection),
            parent: node
        )

        var contentWidgets = contentNode.collectWidgetNodes()
        let firstIsSection = contentWidgets.first?.lastDescriptor?.kind == .section

        // If a later sibling Section claimed sectionEdit while the first widget is a plain row,
        // disable delegation and re-reconcile contentNode once so only the first row gets buttons.
        if let edit = sectionEdit, edit.claimedBy != nil && !firstIsSection {
            memo.suppressSectionDelegation = true
            memo.firstIsSection = false
            sectionEdit = nil
            contentNode = reconciler.reconcile(
                view: content,
                existing: contentNode,
                identity: contentID,
                environment: makeContentEnv(nil),
                modifiers: makeContentModifiers(forSection: false),
                parent: node
            )
            contentWidgets = contentNode.collectWidgetNodes()
        } else if firstIsSection != memo.firstIsSection {
            memo.firstIsSection = firstIsSection
            if isEditing {
                contentNode = reconciler.reconcile(
                    view: content,
                    existing: contentNode,
                    identity: contentID,
                    environment: makeContentEnv(sectionEdit),
                    modifiers: makeContentModifiers(forSection: firstIsSection),
                    parent: node
                )
                contentWidgets = contentNode.collectWidgetNodes()
            }
        }

        let delegatedToSection = (sectionEdit?.claimedBy != nil) && firstIsSection
        let wrapsFirstRow = isEditing && !delegatedToSection && !contentWidgets.isEmpty

        if wrapsFirstRow {
            var props = WidgetProperties()
            props.spacing = 8
            props.verticalAlignment = .center
            var rowModifiers = modifiers
            rowModifiers.movableRow = movable
            rowModifiers.dragPayload = editing.isMoveDisabled ? nil : movable?.payload
            rowModifiers.applying(to: &props, environment: environment)
            _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .hStack, properties: props))
            node.wrapsFirstChildOnly = true

            let buttonsID = node.identity.appending(.slot(1))
            let buttonsView = Group {
                Spacer()
                _RowEditButtons(row: editing, index: index, count: count, onDelete: onDelete, onMove: onMove)
            }
            var buttonsEnv = environment
            buttonsEnv.rowEditing = nil
            buttonsEnv.sectionRowEdit = nil
            let buttonsNode = reconciler.reconcile(
                view: buttonsView,
                existing: node.childrenByIdentity[buttonsID],
                identity: buttonsID,
                environment: buttonsEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            reconciler.attachChildren([contentNode, buttonsNode], to: node)
        } else {
            reconciler.releaseWidget(of: node)
            node.wrapsFirstChildOnly = false
            reconciler.replaceChildren(of: node, with: [contentNode])
        }
    }
}

/// The buttons at the end of a row that is being edited.
struct _RowEditButtons: View {
    @ObservedObject var row: _RowEditing
    let index: Int
    let count: Int
    let onDelete: (@MainActor (IndexSet) -> Void)?
    let onMove: (@MainActor (IndexSet, Int) -> Void)?

    var body: some View {
        if let onDelete, !row.isDeleteDisabled {
            Button("Delete", systemImage: "trash", role: .destructive) { onDelete(IndexSet(integer: index)) }
                .labelStyle(.iconOnly).buttonStyle(.borderless)
        }
        if let onMove, !row.isMoveDisabled {
            _RowHandle(content: Menu("Move", systemImage: "equal") {
                Button("Move Up") { move(onMove, to: index - 1) }.disabled(index == 0)
                Button("Move Down") { move(onMove, to: index + 2) }.disabled(index + 1 >= count)
            }.labelStyle(.iconOnly).menuIndicator(.hidden).buttonStyle(.borderless).tint(.secondary))
        }
    }

    /// In front of the row that is at `place` now.
    private func move(_ onMove: @MainActor (IndexSet, Int) -> Void, to place: Int) {
        if (0...count).contains(place) { onMove(IndexSet(integer: index), place) }
    }
}

/// What drags the row that it is in at once, where others are dragged after a long press. It is a menu too,
/// for keyboards and screen readers.
private struct _RowHandle<Content: View>: _BuiltinView {
    typealias Body = Never
    var body: Never { fatalError() }
    let content: Content

    func _reconcile(into node: ViewNode, reconciler: Reconciler, environment: EnvironmentValues, modifiers: ModifierContext) {
        var props = WidgetProperties()
        modifiers.applying(to: &props, environment: environment)
        props.gestureKind = "rowHandle"
        _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .group, properties: props))
        let id = node.identity.appending(.slot(0))
        reconciler.attachChildren([reconciler.reconcile(
            view: content, existing: node.childrenByIdentity[id], identity: id,
            environment: environment, modifiers: ModifierContext(), parent: node
        )], to: node)
    }
}

public extension View {
    func deleteDisabled(_ isDisabled: Bool) -> some View {
        RowEditingView(content: self, part: \.isDeleteDisabled, isDisabled: isDisabled)
    }

    func moveDisabled(_ isDisabled: Bool) -> some View {
        RowEditingView(
            content: _ModifierView(content: self) { if isDisabled, $0.movableRow != nil { $0.dragPayload = nil } },
            part: \.isMoveDisabled, isDisabled: isDisabled
        )
    }

    /// The row can't be selected.
    nonisolated func selectionDisabled(_ isDisabled: Bool = true) -> _ModifierView<Self> {
        _ModifierView(content: self) { if isDisabled { $0.listRowIndex = nil } }
    }

    /// Moves the focus to `value` when the view appears, unless something in it has the focus.
    func defaultFocus<Value: Hashable>(
        _ binding: FocusState<Value>.Binding, _ value: Value, priority: DefaultFocusEvaluationPriority = .automatic
    ) -> some View {
        let content = self, binding = binding, value = value
        return _DeferredView { content.focusOnAppear(binding, value) }
    }

    private func focusOnAppear<Value: Hashable>(_ binding: FocusState<Value>.Binding, _ value: Value) -> some View {
        onAppear {
            let now = binding.wrappedValue
            let mirror = Mirror(reflecting: now)
            if now as? Bool == false || (mirror.displayStyle == .optional && mirror.children.isEmpty) { binding.wrappedValue = value }
        }
    }

    nonisolated func buttonBorderShape(_ shape: ButtonBorderShape) -> some View {
        return transformEnvironment(\.inheritedStyles.buttonBorderShape) { $0 = shape == .automatic ? nil : shape.name }
    }

    /// Whether a list, form or text editor has a background of its own.
    nonisolated func scrollContentBackground(_ visibility: Visibility) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.hidesScrollBackground = visibility == .hidden }
    }

    /// Colors the navigation bar. Of a gradient, its main color shows. With a material the bar looks as the platform has
    /// it, which is also what lets content through there, if anything does.
    nonisolated func toolbarBackground<S: ShapeStyle>(_ style: S, for bars: ToolbarPlacement...) -> _ModifierView<Self> {
        let color = style is Material ? nil : style._resolvedColorValue
        if color == nil, !(style is Material) { _hasNoEffectYet() }
        return _ModifierView(content: self) { $0.barBackground = color }
    }

    /// Bars have a background only if a color is set, so only hiding that has an effect.
    nonisolated func toolbarBackground(_ visibility: Visibility, for bars: ToolbarPlacement...) -> _ModifierView<Self> {
        _ModifierView(content: self) { if visibility == .hidden { $0.barBackground = nil } }
    }

    nonisolated func navigationSubtitle(_ subtitleKey: LocalizedStringKey) -> _ModifierView<Self> { navigationSubtitle(subtitleKey.stringValue) }

    @_disfavoredOverload
    nonisolated func navigationSubtitle<S: StringProtocol>(_ subtitle: S) -> _ModifierView<Self> {
        let text = String(subtitle)
        return _ModifierView(content: self) { $0.navigationSubtitle = text }
    }

    nonisolated func navigationSubtitle(_ subtitle: Text) -> _ModifierView<Self> { navigationSubtitle(subtitle.content) }

    /// Colors the sheet this view is in.
    nonisolated func presentationBackground<S: ShapeStyle>(_ style: S) -> _ModifierView<Self> {
        return _ModifierView(content: self) { $0.sheetBackground = style._resolvedColorValue }
    }

    nonisolated func presentationCornerRadius(_ radius: CGFloat?) -> _ModifierView<Self> {
        return _ModifierView(content: self) { $0.sheetCornerRadius = radius.map(Double.init) }
    }

    /// Turns the view in space. Around one axis exactly; around several, one after the other.
    nonisolated func rotation3DEffect(
        _ angle: Angle,
        axis: (x: CGFloat, y: CGFloat, z: CGFloat),
        anchor: UnitPoint = .center,
        anchorZ: CGFloat = 0,
        perspective: CGFloat = 1
    ) -> _ModifierView<Self> {
        let length = (axis.x * axis.x + axis.y * axis.y + axis.z * axis.z).squareRoot()
        let degrees = length == 0 ? 0 : angle.degrees / Double(length)
        let x = degrees * Double(axis.x), y = degrees * Double(axis.y), z = degrees * Double(axis.z)
        return _ModifierView(content: self) {
            $0.rotationX = x
            $0.rotationY = y
            if z != 0 { $0.rotationDegrees = z }
            $0.transformAnchor = anchor
        }
    }
}
