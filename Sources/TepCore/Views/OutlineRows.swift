// Trees in lists: `List(items, children: \.children)`, and an `OutlineGroup` among a list's rows.

import Foundation

/// The rows of a tree that show, one by one, so that a list can select each. Rows are closed at first.
public struct _OutlineRows<ID: Hashable, Row: View>: View {
    struct Node {
        let id: ID
        let row: @MainActor () -> Row
        /// Nil if there can't be any below it.
        let children: (@MainActor () -> [Node])?
    }

    private struct Shown: Identifiable {
        let id: ID
        let node: Node
        let depth: Int
    }

    let nodes: @MainActor () -> [Node]
    @State private var open: Set<ID> = []
    @Environment(\.isInSelectingList) private var selects

    nonisolated init(nodes: @escaping @MainActor () -> [Node]) { self.nodes = nodes }

    private func shown(_ nodes: [Node], depth: Int = 0) -> [Shown] {
        nodes.flatMap { node in
            [Shown(id: node.id, node: node, depth: depth)]
                + (open.contains(node.id) ? shown(node.children?() ?? [], depth: depth + 1) : [])
        }
    }

    public var body: some View {
        ForEach(shown(nodes())) { row in
            let toggle = { @MainActor in if open.remove(row.id) == nil { open.insert(row.id) } }
            let cell = _TableOutlineCell(
                depth: row.depth, isOpen: row.node.children == nil ? nil : open.contains(row.id), toggle: toggle, cell: AnyView(row.node.row())
            )
            // The arrow alone is small for a finger. In a list that selects, a tap beside it does that.
            if row.node.children != nil, !selects {
                cell.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle()).onTapGesture(perform: toggle)
            } else {
                cell
            }
        }
    }
}

extension _OutlineRows {
    nonisolated init<Data: RandomAccessCollection>(
        _ data: Data, id: KeyPath<Data.Element, ID>, children: KeyPath<Data.Element, Data?>, row: @escaping @MainActor (Data.Element) -> Row
    ) {
        nonisolated(unsafe) let data = data, id = id, children = children
        self.init(nodes: { Self.nodes(data, id, children, row) })
    }

    private static func nodes<Data: RandomAccessCollection>(
        _ data: Data, _ id: KeyPath<Data.Element, ID>, _ children: KeyPath<Data.Element, Data?>, _ row: @escaping @MainActor (Data.Element) -> Row
    ) -> [Node] {
        data.map { item -> Node in
            var below: (@MainActor () -> [Node])?
            if let items = item[keyPath: children] { below = { nodes(items, id, children, row) } }
            return Node(id: item[keyPath: id], row: { row(item) }, children: below)
        }
    }

    nonisolated init<Data: MutableCollection & RandomAccessCollection>(
        _ data: Binding<Data>, id: KeyPath<Data.Element, ID>, children: WritableKeyPath<Data.Element, Data?>,
        row: @escaping (Binding<Data.Element>) -> Row
    ) {
        nonisolated(unsafe) let id = id, children = children, row = row
        self.init(nodes: { Self.nodes(data, id, children, row) })
    }

    private static func nodes<Data: MutableCollection & RandomAccessCollection>(
        _ data: Binding<Data>, _ id: KeyPath<Data.Element, ID>, _ children: WritableKeyPath<Data.Element, Data?>,
        _ row: @escaping (Binding<Data.Element>) -> Row
    ) -> [Node] {
        let all = data.wrappedValue
        return all.indices.map { index -> Node in
            let item = all[index], itemID = item[keyPath: id]
            // Until the row is gone too, one that was removed is still read.
            func isThere(_ all: Data) -> Bool { all.indices.contains(index) && all[index][keyPath: id] == itemID }
            let binding = Binding<Data.Element>(
                get: { isThere(data.wrappedValue) ? data.wrappedValue[index] : item },
                set: { if isThere(data.wrappedValue) { data.wrappedValue[index] = $0 } }
            )
            var below: (@MainActor () -> [Node])?
            if let items = item[keyPath: children] {
                let inside = Binding<Data>(
                    get: { binding.wrappedValue[keyPath: children] ?? items }, set: { binding.wrappedValue[keyPath: children] = $0 }
                )
                below = { nodes(inside, id, children, row) }
            }
            return Node(id: itemID, row: { row(binding) }, children: below)
        }
    }
}

// MARK: - Lists

extension List {
    nonisolated public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(
        _ data: Data, id: KeyPath<Data.Element, ID>, children: KeyPath<Data.Element, Data?>,
        @ViewBuilder rowContent: @escaping @MainActor (Data.Element) -> RowContent
    ) where SelectionValue == Never, Content == _OutlineRows<ID, RowContent> {
        self.init { _OutlineRows(data, id: id, children: children, row: rowContent) }
    }

    nonisolated public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(
        _ data: Data, id: KeyPath<Data.Element, ID>, children: KeyPath<Data.Element, Data?>, selection: Binding<SelectionValue?>?,
        @ViewBuilder rowContent: @escaping @MainActor (Data.Element) -> RowContent
    ) where Content == _OutlineRows<ID, RowContent> {
        self.init(selection: selection ?? .constant(nil)) { _OutlineRows(data, id: id, children: children, row: rowContent) }
    }

    nonisolated public init<Data: RandomAccessCollection, ID: Hashable, RowContent: View>(
        _ data: Data, id: KeyPath<Data.Element, ID>, children: KeyPath<Data.Element, Data?>, selection: Binding<Set<SelectionValue>>?,
        @ViewBuilder rowContent: @escaping @MainActor (Data.Element) -> RowContent
    ) where Content == _OutlineRows<ID, RowContent> {
        self.init(selection: selection ?? .constant([])) { _OutlineRows(data, id: id, children: children, row: rowContent) }
    }

    nonisolated public init<Data: RandomAccessCollection, RowContent: View>(
        _ data: Data, children: KeyPath<Data.Element, Data?>, @ViewBuilder rowContent: @escaping @MainActor (Data.Element) -> RowContent
    ) where SelectionValue == Never, Data.Element: Identifiable, Content == _OutlineRows<Data.Element.ID, RowContent> {
        self.init(data, id: \.id, children: children, rowContent: rowContent)
    }

    nonisolated public init<Data: RandomAccessCollection, RowContent: View>(
        _ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<SelectionValue?>?,
        @ViewBuilder rowContent: @escaping @MainActor (Data.Element) -> RowContent
    ) where Data.Element: Identifiable, Content == _OutlineRows<Data.Element.ID, RowContent> {
        self.init(data, id: \.id, children: children, selection: selection, rowContent: rowContent)
    }

    nonisolated public init<Data: RandomAccessCollection, RowContent: View>(
        _ data: Data, children: KeyPath<Data.Element, Data?>, selection: Binding<Set<SelectionValue>>?,
        @ViewBuilder rowContent: @escaping @MainActor (Data.Element) -> RowContent
    ) where Data.Element: Identifiable, Content == _OutlineRows<Data.Element.ID, RowContent> {
        self.init(data, id: \.id, children: children, selection: selection, rowContent: rowContent)
    }

    nonisolated public init<Data: MutableCollection & RandomAccessCollection, ID: Hashable, RowContent: View>(
        _ data: Binding<Data>, id: KeyPath<Data.Element, ID>, children: WritableKeyPath<Data.Element, Data?>,
        @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent
    ) where SelectionValue == Never, Content == _OutlineRows<ID, RowContent> {
        self.init { _OutlineRows(data, id: id, children: children, row: rowContent) }
    }

    nonisolated public init<Data: MutableCollection & RandomAccessCollection, ID: Hashable, RowContent: View>(
        _ data: Binding<Data>, id: KeyPath<Data.Element, ID>, children: WritableKeyPath<Data.Element, Data?>, selection: Binding<SelectionValue?>?,
        @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent
    ) where Content == _OutlineRows<ID, RowContent> {
        self.init(selection: selection ?? .constant(nil)) { _OutlineRows(data, id: id, children: children, row: rowContent) }
    }

    nonisolated public init<Data: MutableCollection & RandomAccessCollection, ID: Hashable, RowContent: View>(
        _ data: Binding<Data>, id: KeyPath<Data.Element, ID>, children: WritableKeyPath<Data.Element, Data?>,
        selection: Binding<Set<SelectionValue>>?, @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent
    ) where Content == _OutlineRows<ID, RowContent> {
        self.init(selection: selection ?? .constant([])) { _OutlineRows(data, id: id, children: children, row: rowContent) }
    }

    nonisolated public init<Data: MutableCollection & RandomAccessCollection, RowContent: View>(
        _ data: Binding<Data>, children: WritableKeyPath<Data.Element, Data?>,
        @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent
    ) where SelectionValue == Never, Data.Element: Identifiable, Content == _OutlineRows<Data.Element.ID, RowContent> {
        self.init(data, id: \.id, children: children, rowContent: rowContent)
    }

    nonisolated public init<Data: MutableCollection & RandomAccessCollection, RowContent: View>(
        _ data: Binding<Data>, children: WritableKeyPath<Data.Element, Data?>, selection: Binding<SelectionValue?>?,
        @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent
    ) where Data.Element: Identifiable, Content == _OutlineRows<Data.Element.ID, RowContent> {
        self.init(data, id: \.id, children: children, selection: selection, rowContent: rowContent)
    }

    nonisolated public init<Data: MutableCollection & RandomAccessCollection, RowContent: View>(
        _ data: Binding<Data>, children: WritableKeyPath<Data.Element, Data?>, selection: Binding<Set<SelectionValue>>?,
        @ViewBuilder rowContent: @escaping (Binding<Data.Element>) -> RowContent
    ) where Data.Element: Identifiable, Content == _OutlineRows<Data.Element.ID, RowContent> {
        self.init(data, id: \.id, children: children, selection: selection, rowContent: rowContent)
    }
}

private struct OutlinesAreRowsKey: EnvironmentKey { static var defaultValue: Bool { false } }

extension EnvironmentValues {
    var isInSelectingList: Bool { listSelection != nil }

    /// In a list, where each row of an `OutlineGroup` is one of the list's.
    var outlinesAreRows: Bool {
        get { self[OutlinesAreRowsKey.self] }
        set { self[OutlinesAreRowsKey.self] = newValue }
    }
}

// MARK: - Tables

extension OutlineGroup: TableRowContent where Leaf: TableRowContent {
    public var _tableRows: [_TableRowEntry<Leaf.TableRowValue>] { outlineNodes().flatMap(Self.rows) }

    private static func rows(_ node: _OutlineRows<ID, Leaf>.Node) -> [_TableRowEntry<Leaf.TableRowValue>] {
        node.row()._tableRows.map { row in
            guard let children = node.children else { return row }
            var row = row
            row.children = { children().flatMap(rows) }
            return row
        }
    }

    nonisolated public init<Element: Identifiable>(_ data: Data, children: KeyPath<Element, Data?>)
    where Data: RandomAccessCollection, Data.Element == Element, ID == Element.ID, Leaf == TableRow<Element> {
        self.init(data, children: children) { TableRow($0) }
    }
}

extension ForEach where Content: TableRowContent {
    /// A row for each value.
    nonisolated public init(_ data: Data) where Data.Element: Identifiable, ID == Data.Element.ID, Content == TableRow<Data.Element> {
        self.init(data) { TableRow($0) }
    }

    /// For rows that depend on a condition, or several for each value.
    @_disfavoredOverload
    nonisolated public init<Value: Identifiable>(
        _ data: Data, @TableRowBuilder<Value> content: @escaping @MainActor (Data.Element) -> _TableRows<Value>
    ) where Data.Element: Identifiable, ID == Data.Element.ID, Content == _TableRows<Value> {
        self.init(data, id: \.id, content: content)
    }

    @_disfavoredOverload
    nonisolated public init<Value: Identifiable>(
        _ data: Data, id: KeyPath<Data.Element, ID>, @TableRowBuilder<Value> content: @escaping @MainActor (Data.Element) -> _TableRows<Value>
    ) where Content == _TableRows<Value> {
        self.init(data, id: id) { (item: Data.Element) -> _TableRows<Value> in content(item) }
    }
}

/// It is a view only so that `ForEach` can hold it.
extension _TableRows: View {
    public var body: some View { EmptyView() }
}
