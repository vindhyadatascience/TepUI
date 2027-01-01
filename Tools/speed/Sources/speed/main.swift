// How long the core takes for a change on a screen with many rows, without a host: see Tools/speed/README.md.
import Foundation
@testable import TepCore

struct Item: Identifiable, Equatable {
    let id: Int
    var title: String
    static let thousand = (0..<1000).map { Item(id: $0, title: "row \($0)") }
}

struct Row: View {
    let item: Item
    var isPicked = false
    var body: some View {
        HStack {
            Text(verbatim: item.title)
            Spacer()
            Text(verbatim: isPicked ? "picked" : "\(item.id)").foregroundStyle(.secondary)
        }
    }
}

/// Views in views in views, as a card on a page has them, and all are of TepUI. What changes is deep inside.
struct Card: View {
    let number: Int, width: Double
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "star").foregroundStyle(.tint)
                Text(verbatim: "Card \(number)").font(.headline)
                Spacer()
                Text(verbatim: "new").font(.caption).padding(4).background(Color.blue.opacity(0.2)).clipShape(Capsule())
            }
            Divider()
            ForEach(0..<4) { line in
                HStack(spacing: 4) {
                    Circle().fill(.green).frame(width: 8, height: 8)
                    VStack(alignment: .leading) {
                        Text(verbatim: "Line \(line)").bold().lineLimit(1)
                        Group {
                            if line.isMultiple(of: 2) { Text(verbatim: "even").font(.footnote).foregroundStyle(.secondary) }
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3).fill(.gray).frame(height: 6)
                                RoundedRectangle(cornerRadius: 3).fill(.blue).frame(width: width * Double(line) / 8, height: 6)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .padding(.horizontal, 4)
                }
                .padding(2)
            }
        }
        .padding()
        .frame(width: width)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 2)
    }
}

enum Kind: String, CaseIterable {
    case stack = "VStack", capturing = "VStack, rows that know the picked one", list = "List", selection = "List with a selection"
    case lazy = "LazyVStack in a ScrollView", table = "Table with a selection", cards = "Page of cards"
}

/// A thousand rows, and what changes them.
struct Screen: View {
    let kind: Kind
    @State private var items = Item.thousand
    @State private var text = ""
    @State private var picked: Int? = 10

    var body: some View {
        VStack {
            Button("change a row") { items[500].title += "!" }
            Button("add a row") { items.append(Item(id: items.last!.id + 1, title: "new")) }
            Button("remove the first row") { items.removeFirst() }
            Button("pick another row") { picked = picked == 10 ? 900 : 10 }
            TextField("Name", text: $text)
            switch kind {
            case .stack: VStack { ForEach(items) { Row(item: $0) } }
            case .capturing: VStack { ForEach(items) { Row(item: $0, isPicked: $0.id == picked) } }
            case .list: List { ForEach(items) { Row(item: $0) } }
            case .selection: List(selection: $picked) { ForEach(items) { Row(item: $0) } }
            case .lazy: ScrollView { LazyVStack { ForEach(items) { Row(item: $0) } } }
            case .cards: // "pick another row" gives all another width
                ScrollView { VStack { ForEach(0..<50) { Card(number: $0, width: Double(300 + (picked ?? 0))) } } }
            case .table:
                Table(items, selection: $picked) {
                    TableColumn("Title") { Text(verbatim: $0.title) }
                    TableColumn("Number") { Text(verbatim: "\($0.id)") }
                }
            }
        }
    }
}

@MainActor
func median(of count: Int, _ work: () -> Void) -> Double {
    let clock = ContinuousClock()
    let times = (0..<count).map { _ in clock.measure(work) }.sorted()
    return Double(times[count / 2].components.attoseconds) / 1e15 + Double(times[count / 2].components.seconds) * 1000
}

func rounded(_ value: Double) -> Double { (value * 100).rounded() / 100 }

/// Work that has nothing to do with TepUI, of the kind that it does: objects, strings and dictionaries. Tells how fast the machine is.
@MainActor
func yardstick() {
    final class Node { var children: [Node] = []; let name: String; init(_ name: String) { self.name = name } }
    var nodes: [String: Node] = [:]
    let root = Node("root")
    for number in 0..<20_000 {
        let node = Node("node \(number)")
        nodes[node.name] = node
        root.children.append(node)
    }
    guard root.children.allSatisfy({ nodes[$0.name] === $0 }) else { fatalError() }
}

/// What `--check` found too slow.
var failures: [String] = []
let checks = CommandLine.arguments.contains("--check")
let machine = checks ? median(of: 15, yardstick) : 0
/// Of a VStack, the first kind: a change is compared with it.
var opening = 0.0

@MainActor
func measure(_ kind: Kind) {
    func say(_ what: String, _ time: Double) {
        guard checks else { return print("\(kind.rawValue), \(what): \(rounded(time)) ms") }
        // About twice what it was when these were set. Lower them when something gets faster.
        let (share, limit): (Double, Double) = if what == "open" {
            (time / machine, kind == .table ? 1 : 20)
        } else if kind == .cards, what == "pick another row" {
            (time / opening * 100, 120) // it was 150 when each view was compared again for every level around it
        } else {
            (time / opening * 100, kind == .stack || kind == .list || kind == .lazy ? 2.5 : kind == .capturing ? 5 : 9)
        }
        let line = "\(kind.rawValue), \(what): \(rounded(share)) \(what == "open" ? "yardsticks" : "% of opening a VStack"), at most \(limit)"
        print(line)
        if share > limit { failures.append(line) }
    }

    let open = median(of: checks ? 15 : 5) {
        let reconciler = Reconciler(backend: MockBackend(autoFlush: true))
        reconciler.mount(Screen(kind: kind))
        reconciler.unmount()
    }
    if kind == .stack { opening = open }
    say("open", open)
    let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
    reconciler.mount(Screen(kind: kind))
    for title in ["change a row", "add a row", "remove the first row", "pick another row"] {
        if title != "pick another row", kind == .cards { continue } // has no rows
        if title == "pick another row", kind == .stack || kind == .list || kind == .lazy { continue } // shows nothing of it
        let button = backend.findWidgets { $0.descriptor.properties.title == title }.first!.handle
        say(title, median(of: 40) { backend.tap(button); reconciler.flushIfNeeded() })
    }
    let field = backend.findFirst(kind: .textField)!.handle
    var typed = 0
    say("type a character", median(of: 40) { typed += 1; backend.enterText(field, text: "\(typed)"); reconciler.flushIfNeeded() })
    reconciler.unmount()
}

// `speed List` measures the kinds of screens that begin with it.
// `speed --check` measures all, and fails if one takes a larger share than it should: that doesn't depend on the machine as times do.
let wanted = checks ? "" : CommandLine.arguments.dropFirst().joined(separator: " ")
Kind.allCases.filter { $0.rawValue.hasPrefix(wanted) }.forEach(measure)
if !failures.isEmpty {
    print("\nTOO SLOW:\n" + failures.joined(separator: "\n"))
    exit(1)
}
