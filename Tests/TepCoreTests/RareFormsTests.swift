import Foundation
import Testing
@testable import TepAndroid
@testable import TepCore

private struct Tree: Identifiable {
    let id: String
    var children: [Tree]?
}

/// Forms of SwiftUI that few apps use. What the comments call measured was, on macOS 27.
@Suite("Less common forms") @MainActor
struct RareFormsTests {
    @MainActor private final class Shown {
        let backend = MockBackend(autoFlush: true)
        let reconciler: Reconciler
        var time = 10.0

        init(_ view: some View) {
            reconciler = Reconciler(backend: backend)
            reconciler.animator.clock = { [unowned self] in self.time }
            reconciler.mount(view)
        }

        var texts: [String] { backend.findWidgets { $0.descriptor.kind == .text }.compactMap(\.descriptor.properties.text) }

        func touch(_ phase: GestureEvent.Phase, _ x: Double, by kind: GestureEvent.PointerInputKind = .touch) {
            guard let host = backend.findWidgets(where: { $0.descriptor.properties.gestureKind == "drag" }).first else {
                Issue.record("nothing takes touches")
                return
            }
            backend.sendGestureEvent(host.handle, event: GestureEvent(kind: .drag, phase: phase, x: x, pointerKind: kind))
            reconciler.flushIfNeeded()
        }

        /// The texts of a list's rows, from top to bottom, after the arrows beside them.
        var rows: [String] {
            guard let list = backend.findFirst(kind: .list) else { return [] }
            return list.children.map { row in
                all(in: row).compactMap { widget in
                    let properties = widget.descriptor.properties
                    if widget.descriptor.kind == .button { return properties.accessibilityLabel == "Expand" ? "+" : "-" }
                    return widget.descriptor.kind == .text ? properties.text : nil
                }.joined(separator: " ")
            }
        }

        private func all(in handle: WidgetHandle) -> [MockBackend.WidgetRecord] {
            guard let widget = backend.widgets[handle] else { return [] }
            return [widget] + widget.children.flatMap { all(in: $0) }
        }

        func tapArrow(_ index: Int) {
            guard let list = backend.findFirst(kind: .list) else { return }
            let arrows = list.children.compactMap { row in all(in: row).first { $0.descriptor.kind == .button }?.handle }
            guard arrows.indices.contains(index) else { Issue.record("no arrow \(index)"); return }
            backend.tap(arrows[index])
            reconciler.flushIfNeeded()
        }
    }

    private final class Log { var lines: [String] = [] }

    // MARK: Gestures

    @Test("A drag knows how fast it was, and where it would come to rest")
    func dragSpeed() {
        var last: DragGesture.Value?
        let shown = Shown(Text("A").gesture(DragGesture(minimumDistance: 0).onChanged { last = $0 }.onEnded { last = $0 }))
        shown.touch(.changed, 0)
        #expect(last?.velocity == .zero)
        shown.time += 0.05
        shown.touch(.changed, 20)
        #expect(abs((last?.velocity.width ?? 0) - 400) < 0.01)
        #expect(abs((last?.predictedEndLocation.x ?? 0) - 120) < 0.01 && abs((last?.predictedEndTranslation.width ?? 0) - 120) < 0.01)
        // A finger that rested before it was lifted isn't fast.
        shown.time += 0.5
        shown.touch(.ended, 20)
        #expect(last?.velocity == .zero && last?.predictedEndLocation.x == 20)
    }

    @Test("A gesture for some kinds of input leaves the others alone")
    func inputKinds() {
        let log = Log()
        let shown = Shown(Text("A").onTapGesture(count: 1, inputKinds: .pencil) { _ in log.lines.append("tap") })
        for kind in [GestureEvent.PointerInputKind.touch, .mouse, .stylus] {
            shown.touch(.changed, 0, by: kind)
            shown.touch(.ended, 0, by: kind)
            log.lines.append("\(kind)")
        }
        #expect(log.lines == ["touch", "mouse", "tap", "stylus"])
    }

    @Test("A gesture with modifiers counts only while its keys are held at the start")
    func modifierKeys() {
        let log = Log()
        let shown = Shown(Text("A").gesture(DragGesture(minimumDistance: 0).modifiers(.shift).onEnded { _ in log.lines.append("drag") }))
        defer { _HeldModifierKeys.shared.keys = [] }
        shown.touch(.changed, 0)
        _HeldModifierKeys.shared.keys = [.shift, .command]
        shown.touch(.ended, 5)
        #expect(log.lines == [])
        shown.touch(.changed, 0)
        shown.touch(.ended, 5)
        #expect(log.lines == ["drag"])
    }

    // MARK: Values

    @Test("A path is saved as SwiftUI saves it, and comes back")
    func savedPath() throws {
        var path = NavigationPath()
        path.append(3)
        path.append("a b")
        let kept = try JSONEncoder().encode(path.codable)
        // Measured.
        #expect(String(decoding: kept, as: UTF8.self) == #"["Swift.String","\"a b\"","Swift.Int","3"]"#)
        let back = NavigationPath(try JSONDecoder().decode(NavigationPath.CodableRepresentation.self, from: kept))
        #expect(back.count == 2 && back.codable == path.codable)
        struct Uncodable: Hashable {}
        path.append(Uncodable())
        #expect(path.codable == nil)
    }

    @Test("Colors are mixed as the eye sees them, or in the device's space")
    func mixedColors() {
        func hex(_ color: Color) -> [Int] {
            let value = color.resolve(in: EnvironmentValues())
            return [value.red, value.green, value.blue].map { Int((Double($0) * 255).rounded()) }
        }
        let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1)
        func isNear(_ a: [Int], _ b: [Int]) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= 2 } }
        // All measured.
        #expect(isNear(hex(red.mix(with: blue, by: 0.5)), [0x8C, 0x53, 0xA2]))
        #expect(isNear(hex(red.mix(with: blue, by: 0.5, in: .device)), [128, 0, 128]))
        #expect(isNear(hex(red.mix(with: blue.opacity(0), by: 0.5)), [255, 0, 0]))

        let stops = Gradient(colors: [red, blue]).mixedStops
        #expect(stops.count == 7)
        for (place, color) in [(0.25, [197, 73, 110]), (0.5, [139, 83, 163]), (0.75, [80, 70, 211])] {
            // What a host shows there.
            let index = stops.lastIndex { $0.location <= place }!, a = stops[index], b = stops[index + 1]
            let part = (place - a.location) / (b.location - a.location)
            let shown = [(a.color.red, b.color.red), (a.color.green, b.color.green), (a.color.blue, b.color.blue)].map { ($0 + ($1 - $0) * part) * 255 }
            #expect(zip(shown, color).allSatisfy { abs($0 - Double($1)) <= 6 }, "\(shown) at \(place)")
        }
        // What only a host knows is left to it, and so is a gradient in the device's space.
        #expect(Gradient(colors: [.primary, blue]).mixedStops.count == 2)
    }

    @Test("Changes through a binding are made with its transaction")
    func bindingTransaction() {
        var value = 0, animations: [Bool] = []
        var binding = Binding(get: { value }, set: {
            value = $0
            animations.append(TepAnimationContext.shared.currentAnimation != nil)
        })
        binding.wrappedValue = 1
        binding.transaction.animation = .default
        #expect(binding.transaction.animation != nil)
        binding.wrappedValue = 2
        #expect(value == 2 && animations == [false, true])

        var given: [Bool] = []
        let told = Binding(get: { value }, set: { new, transaction in
            value = new
            given.append(transaction.animation != nil)
        })
        told.wrappedValue = 3
        withAnimation { told.wrappedValue = 4 }
        #expect(value == 4 && given == [false, true])
    }

    @Test("A view knows whether it can be dismissed")
    func presented() {
        struct Page: View {
            @Environment(\.isPresented) private var isPresented
            var body: some View { Text(isPresented ? "in a sheet" : "by itself") }
        }
        #expect(Shown(Page()).texts == ["by itself"])
        #expect(Shown(Text("Main").sheet(isPresented: .constant(true)) { Page() }).texts.contains("in a sheet"))
    }

    @Test("Modifiers are put together, one after the other")
    func concatenated() throws {
        struct Named: ViewModifier {
            let name: String
            func body(content: Content) -> some View { HStack { Text(name); content } }
        }
        #expect(Shown(Text("A").modifier(Named(name: "inner").concat(Named(name: "outer")))).texts == ["outer", "inner", "A"])
    }

    @Test("Tracks of keyframes can be made in a loop")
    func keyframeLoop() {
        let track = KeyframeTimeline(initialValue: 0.0) { KeyframeTrack { for step in 1...3 { LinearKeyframe(Double(step) * 10, duration: 1) } } }
        #expect(track.duration == 3 && abs(track.value(time: 1.5) - 15) < 0.001 && track.value(time: 3) == 30)
    }

    @Test("Toolbar items and tabs can be hidden, also after another modifier")
    func hidden() {
        let shown = Shown(NavigationStack {
            Text("Page").toolbar {
                ToolbarItem(placement: .primaryAction) { Button("Seen") {} }.hidden(false)
                ToolbarItem(placement: .primaryAction) { Button("Unseen") {} }.hidden(true)
            }
        })
        let titles = shown.backend.findWidgets { $0.descriptor.kind == .button }.compactMap(\.descriptor.properties.title)
        #expect(titles.contains("Seen") && !titles.contains("Unseen"))

        let tabs = Shown(TabView {
            Tab("One", systemImage: "1.circle") { Text("One") }
            Tab("Two", systemImage: "2.circle") { Text("Two") }.disabled(false).hidden()
        })
        #expect(tabs.backend.findFirst(kind: .tabView)?.descriptor.properties.options == ["One"])
    }

    @Test("A section tells its actions apart from its rows")
    func sectionActions() {
        struct Page: View {
            var body: some View {
                ForEach(sections: Section("Head") { Text("row").tag(7); Text("other") }.sectionActions { Text("action") }) { section in
                    section.actions
                    ForEach(subviews: section.content) { row in Text(row.containerValues.hasTag(7) ? "tagged" : "not tagged") }
                }
            }
        }
        let shown = Shown(Page())
        #expect(shown.texts == ["action", "tagged", "not tagged"])
    }

    // MARK: Trees

    private static let trees = [Tree(id: "b", children: [Tree(id: "b1"), Tree(id: "b2", children: [Tree(id: "deep")])]), Tree(id: "a")]

    @Test("A list of a tree has a row for each branch that shows")
    func outlineList() {
        let shown = Shown(List(Self.trees, children: \.children) { Text($0.id) })
        #expect(shown.rows == ["+ b", "a"])
        shown.tapArrow(0)
        #expect(shown.rows == ["- b", "b1", "+ b2", "a"])
        shown.tapArrow(1)
        #expect(shown.rows == ["- b", "b1", "- b2", "deep", "a"])
        shown.tapArrow(0)
        #expect(shown.rows == ["+ b", "a"])
    }

    @Test("An outline group in a list makes rows of the list")
    func outlineGroup() {
        let shown = Shown(List { Text("first"); OutlineGroup(Self.trees, children: \.children) { Text($0.id) } })
        #expect(shown.rows == ["first", "+ b", "a"])
        shown.tapArrow(0)
        #expect(shown.rows == ["first", "- b", "b1", "+ b2", "a"])
    }

    @Test("A tap anywhere on a branch opens it, except in a list where a tap chooses the row")
    func outlineTap() throws {
        func targets(_ shown: Shown) -> [WidgetHandle] { shown.backend.findWidgets { $0.descriptor.properties.gestureKind == "tap" }.map(\.handle) }
        let shown = Shown(List { OutlineGroup(Self.trees, children: \.children) { Text($0.id) } })
        let all = targets(shown)
        #expect(all.count == 1, "only what can be opened")
        shown.backend.tap(try #require(all.first))
        shown.reconciler.flushIfNeeded()
        #expect(shown.rows == ["- b", "b1", "+ b2", "a"])
        #expect(targets(Shown(List(Self.trees, children: \.children, selection: .constant(String?.none)) { Text($0.id) })) == [])
    }

    @Test("The rows of a tree can change what is in it, and be chosen")
    func outlineBinding() {
        struct Page: View {
            struct Item: Identifiable {
                let id: Int
                var name: String
                var children: [Item]?
            }
            // Swift 6.4.3 for Windows crashes on a closure inside of a `{ $item in }`.
            struct Row: View {
                @Binding var item: Item
                var body: some View { Text(item.name).onAppear { item.name += "!" } }
            }
            @State private var items = [Item(id: 1, name: "one", children: [Item(id: 2, name: "two")])]
            @State private var chosen: Int?
            var body: some View {
                List($items, children: \.children, selection: $chosen) { $item in
                    Row(item: $item)
                }
                Text("chosen \(chosen ?? 0), inside \(items[0].children?[0].name ?? "")")
            }
        }
        let shown = Shown(Page())
        shown.tapArrow(0)
        #expect(shown.rows == ["- one!", "two!"])
        guard let list = shown.backend.findFirst(kind: .list) else { return }
        let index = list.children.last.flatMap { shown.backend.widgets[$0]?.descriptor.properties.listRowIndex }
        shown.backend.selectOption(list.handle, index: index ?? 1)
        shown.reconciler.flushIfNeeded()
        #expect(shown.texts.last == "chosen 2, inside two!", "\(shown.texts) \(String(describing: index))")
    }

    @Test("Rows of a table can depend on a condition, or be a tree")
    func tableRows() {
        let shown = Shown(Table(of: Tree.self) { TableColumn("Name") { Text($0.id) } } rows: {
            ForEach(Self.trees) { tree in
                if tree.id == "a" { TableRow(tree) }
            }
            OutlineGroup(Self.trees, children: \.children)
        })
        let table = shown.backend.findFirst(kind: .table)
        #expect(table?.descriptor.properties.totalRowCount == 3)
        #expect(shown.texts.filter { ["a", "b"].contains($0) } == ["a", "b", "a"])
    }
}
