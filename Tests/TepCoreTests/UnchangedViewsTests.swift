import Foundation
import Testing
@testable import TepCore
#if canImport(Observation)
import Observation
#endif

private struct Sometimes<Value> { var value: Value }
extension Sometimes: Equatable where Value: Equatable {}

/// An app's own property wrapper.
@propertyWrapper
private struct Own: TepCore.DynamicProperty {
    @State private var count = 0
    @Environment(\.colorScheme) private var scheme
    var step = 1
    var wrappedValue: String { "\(count) \(scheme)" }
    var projectedValue: () -> Void { { count += step } }
}

private struct OwnLeaf: View {
    @Own var own: String
    var body: some View { ran("own"); return Button("own \(own)", action: $own) }
}

private struct OldBindingLeaf: View {
    @Binding var name: String
    var body: some View { ran("old binding"); return Text(verbatim: "bound \(name)") }
}

private struct OldHolder: View {
    @ObservedObject var model: OldModel
    let ownName: String
    var body: some View { VStack { Text(verbatim: ownName); OldBindingLeaf(name: $model.name) } }
}

/// A value in the environment that counts how often it is compared.
private struct Counted: _ComparedInput {
    var value = 1
    func isSameInput(as other: Self) -> Bool { ran("compared"); return value == other.value }
}
private struct CountedKey: EnvironmentKey { static let defaultValue = Counted(value: 0) }
private extension EnvironmentValues {
    var counted: Counted { get { self[CountedKey.self] } set { self[CountedKey.self] = newValue } }
}

/// Counts how often the bodies of these tests run.
@MainActor private var bodies: [String: Int] = [:]
@MainActor private func ran(_ name: String) { bodies[name, default: 0] += 1 }

@Observable private final class Model { var name = "a" }
private final class OldModel: TepCore.ObservableObject { @TepCore.Published var name = "a" }

private struct Leaf: View {
    let name: String
    var note: String?
    var body: some View { ran(name); return Text(verbatim: name + (note ?? "")) }
}

private struct Titled: View {
    let name: String
    let title: Text
    var body: some View { ran(name); return title }
}

/// Many views that aren't the app's own.
private struct Rows: View {
    var body: some View {
        VStack { ForEach(0..<20, id: \.self) { row in HStack { Text(verbatim: "row \(row)") } } }
    }
}

/// A modifier with a state of its own.
private struct Switching: ViewModifier {
    @State private var isOn = false
    func body(content: Content) -> some View {
        VStack {
            Button(isOn ? "is on" : "is off") { isOn.toggle() }
            content
        }
    }
}

private struct Keeper: View {
    @State private var count = 0
    var body: some View { ran("keeper"); return Button("count \(count)") { count += 1 } }
}

private struct EnvironmentLeaf: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View { ran("environment"); return Text(verbatim: "\(scheme)") }
}

private struct WidthLeaf: View {
    @Environment(\.viewportSize) private var size
    var body: some View { ran("width"); return Text(verbatim: "wide \(Int(size.width))") }
}

private struct ModelLeaf: View {
    let model: Model
    var body: some View { ran("model"); return Text(verbatim: "model \(model.name)") }
}

private struct OldModelLeaf: View {
    @ObservedObject var model: OldModel
    var body: some View { ran("old"); return Text(verbatim: "old \(model.name)") }
}

private struct BindingLeaf: View {
    @Binding var value: Int
    var body: some View { ran("binding"); return Text(verbatim: "bound \(value)") }
}

private struct ClosureLeaf: View {
    let text: () -> String
    var body: some View { Text(verbatim: text()) }
}

private struct ByID: View, Equatable {
    let id: Int
    let text: () -> String
    nonisolated static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    var body: some View { ran("byID"); return Text(verbatim: text()) }
}

private struct Parent<Content: View>: View {
    @State var value = 0
    @ViewBuilder let content: (Int, Binding<Int>) -> Content
    var body: some View {
        VStack {
            Button("next") { value += 1 }
            content(value, $value)
        }
    }
}

@Suite("Views that didn't change", .serialized) @MainActor
struct UnchangedViewsTests {
    private func mounted(_ view: some View) -> (backend: MockBackend, reconciler: Reconciler) {
        bodies = [:]
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(view)
        return (backend, reconciler)
    }

    private func texts(_ backend: MockBackend) -> [String] {
        backend.findWidgets { $0.descriptor.kind == .text }.compactMap { $0.descriptor.properties.text }
    }

    private func press(_ title: String, _ test: (backend: MockBackend, reconciler: Reconciler)) throws {
        let button = try #require(test.backend.findWidgets { $0.descriptor.properties.title == title }.first)
        test.backend.tap(button.handle)
        test.reconciler.flushIfNeeded()
    }

    @Test("A view with the same values is not evaluated again, and one with others is")
    func values() throws {
        let test = mounted(Parent { value, _ in
            Leaf(name: "same")
            Leaf(name: "a long name that doesn't fit into a small string", note: "x")
            Leaf(name: "changed", note: "\(value)")
            Keeper()
            Leaf(name: "padded").padding(4)
        })
        try press("next", test)
        #expect(bodies == ["same": 1, "a long name that doesn't fit into a small string": 1, "changed": 2, "keeper": 1, "padded": 1])
        #expect(texts(test.backend).contains("changed1"))
        try press("count 0", test)
        #expect(bodies["keeper"] == 2)
        try press("next", test)
        #expect(bodies["keeper"] == 2 && test.backend.findWidgets { $0.descriptor.properties.title == "count 1" }.count == 1)
    }

    @Test("Slices are the same if they are the same part of the same elements, also when there are none")
    func slices() {
        struct Entry { let text: String }
        struct List { var entries: ArraySlice<Entry> }
        let all = [Entry(text: "a"), Entry(text: "b")]
        #expect(SameInputs.areSame(List(entries: []), List(entries: [])))
        #expect(SameInputs.areSame(List(entries: all[0..<1]), List(entries: all[0..<1])))
        #expect(!SameInputs.areSame(List(entries: all[0..<1]), List(entries: all[1..<2])))
        #expect(!SameInputs.areSame(List(entries: []), List(entries: all[...])))
    }

    @Test("A view with a text that is translated is left alone while the text is the same")
    func translatedTexts() throws {
        let test = mounted(Parent { value, _ in
            Titled(name: "plain", title: Text("Total"))
            Titled(name: "argument", title: Text("Total \(5)"))
            Titled(name: "other argument", title: Text("Total \(value)"))
            Titled(name: "joined", title: Text("a").bold() + Text("b \(1)"))
            Titled(name: "other part", title: Text("a") + Text("b \(value)"))
            Titled(name: "date", title: Text(Date(timeIntervalSince1970: 0), style: .date))
            Titled(name: "attributed", title: Text(AttributedString("a")))
            Titled(name: "kind", title: value == 0 ? Text("same") : Text(verbatim: "same"))
        })
        try press("next", test)
        #expect(bodies == [
            "plain": 1, "argument": 1, "other argument": 2, "joined": 1, "other part": 2, "date": 1, "attributed": 1, "kind": 2,
        ])
        #expect(texts(test.backend).contains("Total 1") && texts(test.backend).contains("ab 1"))
    }

    @Test("What is in a view that didn't change isn't looked through for a new frame around it")
    func newFrame() throws {
        let test = mounted(Parent { value, _ in Rows().padding(3).frame(width: Double(100 + value)) })
        let before = test.reconciler.evaluationCount
        try press("next", test)
        // The rows are more than 60 views.
        #expect(test.reconciler.evaluationCount - before < 15)
        #expect(test.backend.findWidgets { $0.descriptor.properties.frame?.width == 101 }.count == 1)
        #expect(texts(test.backend).filter { $0.hasPrefix("row") }.count == 20)
    }

    @Test("Nor the rows of a list that can be edited, until it is")
    func editableRows() throws {
        struct Screen: View {
            @State private var mode = EditMode.inactive
            @State private var width = 100.0
            var body: some View {
                VStack {
                    Button("wider") { width += 1 }
                    Button("edit") { mode = mode.isEditing ? .inactive : .active }
                    List {
                        ForEach(0..<5, id: \.self) { row in HStack { Text(verbatim: "a"); Text(verbatim: "b"); Leaf(name: "row \(row)") } }.onDelete { _ in }.onMove { _, _ in }
                        ForEach(0..<2, id: \.self) { number in Section("S") { Leaf(name: "in section \(number)") } }.onDelete { _ in }
                    }
                    .frame(width: width)
                }
                .environment(\.editMode, $mode)
            }
        }
        let test = mounted(Screen())
        try press("wider", test)
        #expect(bodies.values.allSatisfy { $0 == 1 } && bodies.count == 7, "\(bodies)")
        try press("edit", test)
        try press("edit", test)
        bodies = [:]
        let before = test.reconciler.evaluationCount
        try press("wider", test)
        #expect(bodies.isEmpty, "\(bodies)")
        #expect(test.reconciler.evaluationCount - before < 50, " \(test.reconciler.evaluationCount - before)")
    }

    @Test("A stack that is left alone still shows what changes in it by itself")
    func keptStack() throws {
        struct Own: View {
            @State private var presses = 0
            var body: some View { ran("own"); return Button("own") { presses += 1 }.overlay { Text(verbatim: "pressed \(presses)") } }
        }
        struct Reader: View {
            let model: Model
            var body: some View { ran("reader"); return Text(verbatim: "model \(model.name)") }
        }
        let model = Model()
        let test = mounted(Parent { value, _ in
            Text(verbatim: "\(value)")
            VStack {
                HStack { Own(); Reader(model: model) }.padding(3)
                GeometryReader { proxy in Text(verbatim: "width \(Int(proxy.size.width))") }
                ZStack { ForEach(0..<20, id: \.self) { Text(verbatim: "row \($0)") } }
            }
        })
        func pressNext() throws {
            let (before, ranBefore) = (test.reconciler.evaluationCount, bodies)
            try press("next", test)
            #expect(bodies == ranBefore)
            #expect(test.reconciler.evaluationCount - before < 15, "\(test.reconciler.evaluationCount - before)")
        }
        try pressNext()
        try press("own", test)
        #expect(texts(test.backend).contains("pressed 1"))
        try pressNext()
        model.name = "b"
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend).contains("model b"))
        try pressNext()
        let reader = try #require(test.backend.findWidgets { $0.descriptor.properties.gestureKind == "geometry" }.first)
        test.backend.layOut(reader.handle, size: CGSize(width: 120, height: 50))
        test.reconciler.flushIfNeeded()
        try pressNext()
        let shown = texts(test.backend)
        #expect(["4", "pressed 1", "model b", "width 120", "row 19"].allSatisfy(shown.contains), "\(shown)")
    }

    @Test("Nor when a modifier around it changes by itself")
    func modifierWithState() throws {
        let test = mounted(VStack { VStack { ForEach(0..<20, id: \.self) { Text(verbatim: "row \($0)") } }.modifier(Switching()) })
        let before = test.reconciler.evaluationCount
        try press("is off", test)
        #expect(test.reconciler.evaluationCount - before < 15)
        #expect(test.backend.findWidgets { $0.descriptor.properties.title == "is on" }.count == 1)
        #expect(texts(test.backend).count == 20)
        try press("is on", test)
        #expect(test.backend.findWidgets { $0.descriptor.properties.title == "is off" }.count == 1)
    }

    @Test("What reads something that changed is still found under a new frame")
    func newFrameAndMore() throws {
        struct Holder: View {
            let model: Model
            var body: some View {
                VStack {
                    ForEach(0..<2, id: \.self) { Text(verbatim: "\(model.name)\($0)") }
                    Group { HStack { EnvironmentLeaf() } }
                }
            }
        }
        let model = Model()
        let test = mounted(Parent { value, _ in
            Holder(model: model).frame(width: Double(100 + value)).environment(\.colorScheme, value < 2 ? .light : .dark)
        })
        try press("next", test)
        #expect(texts(test.backend) == ["a0", "a1", "light"])
        model.name = "b"
        try press("next", test)
        #expect(texts(test.backend) == ["b0", "b1", "dark"])
        #expect(test.backend.findWidgets { $0.descriptor.properties.frame?.width == 102 }.count == 1)
    }

    private struct RoomReader: View {
        @Environment(\.viewportSize) private var room
        var body: some View { Text("room \(Int(room.width))") }
    }

    @Test("A grid that gets another number of columns leaves its cells alone, but for what reads their width")
    func gridColumns() throws {
        let test = mounted(Parent { value, _ in
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: value % 2 + 1)) {
                ForEach(0..<20, id: \.self) { _ in Rows() }
                RoomReader()
            }
            .frame(width: 400)
            RoomReader()
        })
        let whole = try #require(texts(test.backend).last)
        #expect(texts(test.backend).filter { $0.hasPrefix("room") } == [whole, whole])
        for expected in ["room 200", whole, "room 200"] {
            let before = test.reconciler.evaluationCount
            try press("next", test)
            #expect(texts(test.backend).filter { $0.hasPrefix("room") } == [expected, whole])
            #expect(test.reconciler.evaluationCount - before < 100, "\(test.reconciler.evaluationCount - before) views")
        }
    }

    @Test("What has the whole room is told when that is another one, also inside the same container")
    func wholeRoom() {
        let test = mounted(Text("page"))
        let node = ViewNode(nodeID: 9_999, identity: .root, viewTypeID: ObjectIdentifier(Text.self), reconciler: test.reconciler)
        var rooms: [ContainerSize] = []
        func room(_ width: CGFloat?) -> EnvironmentValues {
            var environment = EnvironmentValues()
            if let width {
                let container = ContainerSize()
                container.width = width
                environment.container = container
                rooms.append(container)
            }
            return environment
        }
        for (width, isNew) in [(CGFloat?.none, false), (100, true), (100, false), (200, true), (nil, true)] {
            let inside = node.environmentInWholeRoom(room(width))
            #expect(inside.isNewSize == isNew, "in \(String(describing: width))")
            #expect(inside.environment.viewportWidth == width ?? EnvironmentValues().viewportWidth)
        }
        let part = node.environment(room(200), inWidth: 90)
        #expect(part.isNewSize && part.environment.viewportWidth == 90)
        let whole = node.environmentInWholeRoom(room(200))
        #expect(whole.isNewSize && whole.environment.viewportWidth == 200)
        #expect(whole.environment.container === part.environment.container)
    }

    private struct ById: Identifiable, Equatable {
        let id: Int
        var title: String
        static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    }
    private final class Changing: Identifiable { var title = "old" }
    private struct InAValue: Identifiable { let id = 1; let object: Changing }

    private struct ManyRows: View {
        let objects: [Changing], holding: [InAValue]
        @State private var byID = [ById(id: 1, title: "old")]
        @State private var names = ["a", "b"]
        @State private var suffix = ""
        @State private var other = 0
        var body: some View {
            VStack {
                Button("same id") { byID[0].title = "new" }
                Button("object") { objects[0].title = "new"; other += 1 }
                Button("suffix") { suffix = "!" }
                Button("other") { other += 1 }
                ForEach(byID) { Text(verbatim: "id \($0.title)") }
                ForEach(objects) { Text(verbatim: "object \($0.title)") }
                ForEach(holding) { Text(verbatim: "held \($0.object.title)") }
                ForEach(names, id: \.self) { Text(verbatim: $0 + suffix) }
                ForEach(names, id: \.self) { name in ran("plain row"); return Keeper().help(name) }
            }
        }
    }

    @Test("Rows are left alone only if nothing they show can be another one")
    func rows() throws {
        let object = Changing()
        let test = mounted(ManyRows(objects: [object], holding: [InAValue(object: object)]))
        func shown() -> [String] { texts(test.backend) }
        #expect(shown() == ["id old", "object old", "held old", "a", "b"])
        #expect(bodies["plain row"] == 2)
        try press("other", test)
        #expect(bodies["plain row"] == 2)
        try press("count 0", test) // a row's own state
        #expect(test.backend.findWidgets { $0.descriptor.properties.title == "count 1" }.count == 1)
        try press("same id", test)
        #expect(shown() == ["id new", "object old", "held old", "a", "b"])
        try press("object", test)
        #expect(shown() == ["id new", "object new", "held new", "a", "b"])
        try press("suffix", test)
        #expect(shown() == ["id new", "object new", "held new", "a!", "b!"])
        #expect(bodies["plain row"] == 2)
    }

    @Test("Other modifiers or another environment around a view evaluate it")
    func surroundings() throws {
        let test = mounted(Parent { value, _ in
            Leaf(name: "faded").opacity(value == 0 ? 1 : 0.5)
            EnvironmentLeaf().environment(\.colorScheme, value == 0 ? .light : .dark)
            EnvironmentLeaf().environment(\.colorScheme, .dark)
        })
        try press("next", test)
        #expect(bodies == ["faded": 1, "environment": 3])
        #expect(texts(test.backend) == ["faded", "dark", "dark"])
        #expect(test.backend.findWidgets { $0.descriptor.properties.opacity == 0.5 }.count == 1)
        test.reconciler.setColorScheme(.dark)
        #expect(texts(test.backend) == ["faded", "dark", "dark"])
    }

    private struct Outside: View {
        @Environment(\.colorScheme) private var scheme
        let note: String
        var told: (String) -> Void = { _ in }
        var body: some View {
            ran("outside " + note)
            return VStack {
                EnvironmentLeaf()
                Button("tell") { told("\(scheme)") }
            }
        }
    }

    private struct Lister: View {
        @Environment(\.colorScheme) private var scheme
        var body: some View { ran("lister"); return List { ForEach(0..<2) { row in Text(verbatim: "\(row) \(scheme)") } } }
    }

    private struct ByFont: View {
        @Environment(\.font) private var font
        var body: some View { ran("font"); return Lister() }
    }

    @Test("A view is evaluated for the environment's values that it reads, and the views in it for theirs")
    func environmentReads() throws {
        var heard = ""
        let test = mounted(Parent { value, _ in
            VStack {
                Outside(note: "x") { heard = $0 }
                ByFont()
            }.environment(\.colorScheme, value % 2 == 0 ? .light : .dark)
        })
        try press("next", test)
        // It only reads the value in an action, which has the new one.
        #expect(bodies["outside x"] == 1 && bodies["environment"] == 2 && bodies["font"] == 1, "\(bodies)")
        #expect(texts(test.backend) == ["dark", "0 dark", "1 dark"])
        try press("tell", test)
        #expect(heard == "dark")
        try press("next", test)
        #expect(texts(test.backend) == ["light", "0 light", "1 light"] && bodies["outside x"] == 1 && bodies["font"] == 1)
        try press("tell", test)
        #expect(heard == "light")
    }

    @Test("A view that kept its body shows its own changes in the new environment, with the new modifiers")
    func changesAfterwards() throws {
        struct Counter: View {
            @State private var count = 0
            var body: some View { ran("counter"); return VStack { EnvironmentLeaf(); Button("count \(count)") { count += 1 } } }
        }
        let test = mounted(Parent { value, _ in
            Counter().opacity(value == 0 ? 1 : 0.5).environment(\.colorScheme, value == 0 ? .light : .dark)
        })
        try press("next", test)
        #expect(bodies["counter"] == 1)
        try press("count 0", test)
        #expect(bodies["counter"] == 2 && texts(test.backend) == ["dark"])
        #expect(test.backend.findWidgets { $0.descriptor.properties.opacity == 0.5 }.count == 1)
    }

    @Test("Another object, language or size in the environment reaches the views that use it")
    func otherReads() throws {
        final class Old: TepCore.ObservableObject { let name: String; init(_ name: String) { self.name = name } }
        struct OldReader: View {
            @EnvironmentObject var old: Old
            var body: some View { Text(verbatim: old.name) }
        }
        struct NewReader: View {
            @Environment(Model.self) private var model
            var body: some View { Text(verbatim: model.name) }
        }
        struct Dated: View { var body: some View { Text(verbatim: 1.5.formatted(.number.locale(Localization.viewLocale ?? Locale(identifier: "en_US")))) } }
        let olds = [Old("old a"), Old("old b")], models = [Model(), Model()]
        models[1].name = "b"
        let test = mounted(Parent { value, _ in
            VStack { OldReader(); NewReader(); Dated() }
                .environmentObject(olds[value]).environment(models[value]).environment(\.locale, Locale(identifier: value == 0 ? "en_US" : "de_DE"))
        })
        #expect(texts(test.backend) == ["old a", "a", "1.5"])
        try press("next", test)
        #expect(texts(test.backend) == ["old b", "b", "1,5"])
        models[1].name = "c"
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend) == ["old b", "c", "1,5"])
    }

    @Test("Models, bindings and closures still bring their changes")
    func changes() throws {
        let model = Model(), old = OldModel()
        let test = mounted(Parent { value, binding in
            ModelLeaf(model: model)
            OldModelLeaf(model: old)
            BindingLeaf(value: binding)
            ClosureLeaf { "closure \(value)" }
            ClosureLeaf { "through \(binding.wrappedValue)" }
        })
        try press("next", test)
        #expect(bodies == ["model": 1, "old": 1, "binding": 2])
        #expect(texts(test.backend) == ["model a", "old a", "bound 1", "closure 1", "through 1"])
        model.name = "b"
        old.name = "b"
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend).prefix(2) == ["model b", "old b"])
    }

    private struct Record { var name = "a"; var isOn = false; var parts = ["p", "q"] }

    private struct Middle: View {
        @Binding var record: Record
        @FocusState private var hasFocus: Bool
        var body: some View { ran("middle"); return VStack { NameLeaf(name: $record.name); PartLeaf(part: $record.parts[1]); Toggle("on", isOn: $record.isOn) } }
    }

    private struct NameLeaf: View {
        @Binding var name: String
        var body: some View { ran("name"); return Text(verbatim: "name \(name)") }
    }

    private struct PartLeaf: View {
        @Binding var part: String
        var body: some View { Text(verbatim: "part \(part)") }
    }

    private struct Holder: View {
        @State private var record = Record()
        @State private var other = 0
        var body: some View {
            ran("holder")
            return VStack {
                Button("other") { other += 1 }
                Button("rename") { record.name += "!"; record.parts[1] += "?" }
                Text(verbatim: "\(other)")
                Middle(record: $record)
            }
        }
    }

    @Test("A container that changes leaves the view alone that a closure gives it, with the closures and bindings in it")
    func passedOn() throws {
        struct Core { let model: Model; let label: (Int) -> String; let binding: Binding<Int> }
        struct Panel: View {
            let core: Core
            var body: some View { ran("panel"); return Text(verbatim: core.label(core.binding.wrappedValue) + core.model.name) }
        }
        struct Split<Right: View>: View {
            @ViewBuilder var right: () -> Right
            @State private var width = 1
            var body: some View { ran("split"); return VStack { Button("wider \(width)") { width += 1 }; right() } }
        }
        struct Page: View {
            let model: Model
            @State private var count = 0
            var body: some View {
                let (count, prefix) = (count, "n\(model.name)")
                let core = Core(model: model, label: { "\(prefix) \($0) \(count) " }, binding: Binding(get: { count * 2 }, set: { _ in }))
                VStack { Button("count") { self.count += 1 }; Split { Panel(core: core) } }
            }
        }
        let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend), model = Model()
        reconciler.mount(Page(model: model))
        defer { reconciler.unmount() }
        func shows(_ text: String) -> Bool { backend.widgets.values.contains { $0.descriptor.properties.text == text } }
        func tap(_ prefix: String) throws {
            bodies = [:]
            let button = backend.widgets.values.first { $0.descriptor.properties.title?.hasPrefix(prefix) == true }
            backend.tap(try #require(button).handle)
            reconciler.flushIfNeeded()
        }
        #expect(shows("na 0 0 a"))
        try tap("wider")
        #expect(bodies == ["split": 1])
        try tap("count")
        #expect(bodies["panel"] == 1 && shows("na 2 1 a"))
        try tap("wider")
        #expect(bodies == ["split": 1])
        model.name = "b"
        reconciler.flushIfNeeded()
        #expect(shows("nb 2 1 b"))
    }

    @Test("A binding leaves the views alone that only pass it on, and reaches those that read it")
    func bindings() throws {
        let test = mounted(Holder())
        try press("other", test)
        #expect(bodies == ["holder": 2, "middle": 1, "name": 1] && texts(test.backend).first == "1", "\(bodies)")
        try press("rename", test)
        #expect(texts(test.backend).contains("name a!") && texts(test.backend).contains("part q?") && bodies["middle"] == 1 && bodies["name"] == 2, "\(bodies)")
        let toggle = try #require(test.backend.findWidgets { $0.descriptor.kind == .toggle }.first)
        test.backend.setToggle(toggle.handle, isOn: true)
        test.reconciler.flushIfNeeded()
        #expect(test.backend.findWidgets { $0.descriptor.kind == .toggle }.first?.descriptor.properties.isOn == true && bodies["middle"] == 1)
    }

    @Test("Bindings of an observable object, of an old one and with closures bring their changes through a view between")
    func otherBindings() throws {
        struct Between: View {
            @Binding var name: String
            var body: some View { ran("between"); return HStack { NameLeaf(name: $name) } }
        }
        struct Top: View {
            @State private var count = 0
            @Bindable var model: Model
            @ObservedObject var old: OldModel
            var body: some View {
                Button("next") { count += 1 }
                Button("write") { model.name += "+"; old.name += "+" }
                Text(verbatim: "\(count)")
                Between(name: $model.name)
                Between(name: $old.name)
                Between(name: Binding(get: { "own \(count)" }, set: { _ in }))
            }
        }
        let test = mounted(VStack { Top(model: Model(), old: OldModel()) })
        try press("next", test)
        #expect(texts(test.backend) == ["1", "name a", "name a", "name own 1"])
        #expect(bodies["between"] == 4, "\(bodies)")
        try press("write", test)
        #expect(texts(test.backend) == ["1", "name a+", "name a+", "name own 1"])
    }

    @Test("Rows over a binding go when the last one is removed, and stored values and scrolling text are left alone")
    func rowsAndStores() throws {
        struct Rows: View {
            @Binding var parts: [String]
            var body: some View { ForEach($parts, id: \.self) { PartLeaf(part: $0) } }
        }
        struct Stored: View {
            @AppStorage("unchanged.views.test") private var stored = "s"
            var body: some View { ran("stored"); return Button("store \(stored)") { stored += "!" } }
        }
        struct Top: View {
            @State private var parts = ["a", "b", "c"]
            @State private var count = 0
            var body: some View {
                VStack {
                    Button("remove") { parts.removeLast() }
                    Button("next") { count += 1 }
                    Text(verbatim: "\(count)")
                    Rows(parts: $parts)
                    Stored()
                }.defaultAppStorage(Self.store)
            }
            static let store = UserDefaults(suiteName: "unchanged.views")!
        }
        Top.store.removeObject(forKey: "unchanged.views.test")
        let test = mounted(Top())
        try press("next", test)
        #expect(bodies["stored"] == 1 && texts(test.backend) == ["1", "part a", "part b", "part c"])
        try press("remove", test)
        #expect(texts(test.backend) == ["1", "part a", "part b"])
        try press("store s", test)
        #expect(bodies["stored"] == 2 && test.backend.findWidgets { $0.descriptor.properties.title == "store s!" }.count == 1)
        Top.store.removeObject(forKey: "unchanged.views.test")
    }

    @Test("equatable() asks only ==")
    func equatable() throws {
        let test = mounted(Parent { value, _ in
            ByID(id: 1) { "one \(value)" }.equatable()
            ByID(id: value) { "two \(value)" }.equatable()
        })
        try press("next", test)
        #expect(bodies == ["byID": 3])
        #expect(texts(test.backend) == ["one 0", "two 1"])
    }

    @Test("The same style around a view leaves it alone, and another one is shown")
    func styles() throws {
        struct Framed: ButtonStyle {
            let name: String
            func makeBody(configuration: Configuration) -> some View { HStack { Text(verbatim: name); configuration.label } }
        }
        struct Named: LabelStyle {
            let name: String
            func makeBody(configuration: Configuration) -> some View { HStack { Text(verbatim: name); configuration.title } }
        }
        struct Switched: ToggleStyle {
            let name: String
            func makeBody(configuration: Configuration) -> some View { HStack { Text(verbatim: name); configuration.label } }
        }
        struct Controls: View {
            let name: String
            var body: some View {
                ran(name)
                return VStack {
                    Button {} label: { Text(verbatim: "button") }
                    Label { Text(verbatim: "label") } icon: { EmptyView() }
                    Toggle(isOn: .constant(true)) { Text(verbatim: "toggle") }
                }
            }
        }
        func styled(_ name: String, _ style: String) -> some View {
            Controls(name: name).buttonStyle(Framed(name: style)).labelStyle(Named(name: style)).toggleStyle(Switched(name: style))
        }
        let test = mounted(Parent { value, _ in
            styled("same", "x")
            styled("other", "y\(value)")
            Controls(name: "built in").labelStyle(.titleOnly)
        })
        try press("next", test)
        #expect(bodies == ["same": 1, "other": 1, "built in": 1])
        #expect(texts(test.backend).filter { $0.hasPrefix("x") }.count == 3)
        #expect(texts(test.backend).filter { $0.hasPrefix("y") } == ["y1", "y1", "y1"])
    }

    @Test("A new size of a GeometryReader evaluates only what reads it")
    func sizes() throws {
        let test = mounted(GeometryReader { proxy in
            VStack {
                Text(verbatim: "\(Int(proxy.size.width))")
                Leaf(name: "rows")
                VStack { WidthLeaf() }
                HoldsWidth()
            }
        })
        test.backend.reportsLaidOutSizes = true
        let reader = try #require(test.backend.findWidgets { $0.descriptor.properties.gestureKind == "geometry" }.first)
        for width in [300, 400, 500] {
            test.backend.layOut(reader.handle, size: CGSize(width: width, height: 200))
            test.reconciler.flushIfNeeded()
            #expect(texts(test.backend) == ["\(width)", "rows", "wide \(width)", "wide \(width)"])
        }
        // The first size takes the place of the window's.
        #expect(bodies["rows", default: 0] <= 2 && bodies["holder", default: 0] <= 2, "\(bodies)")
    }

    private struct HoldsWidth: View {
        var body: some View { ran("holder"); return WidthLeaf() }
    }

    @Test("The actions of an app's windows leave what is in them alone")
    func appScene() throws {
        Counting.model.name = "first"
        let test = mounted(AppSceneView(Counting()))
        try press("next", test)
        #expect(texts(test.backend) == ["1", "dark", "kept", "first"])
        #expect(bodies == ["environment": 1, "kept": 1])
        // Now the app's own body.
        Counting.model.name = "second"
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend) == ["1", "dark", "kept", "second"])
        #expect(bodies == ["environment": 1, "kept": 1])
    }

    private struct Counting: App {
        static let model = Model()
        var body: some Scene {
            let name = Self.model.name
            WindowGroup {
                Parent { value, _ in
                    Text(verbatim: "\(value)")
                    EnvironmentLeaf().environment(\.colorScheme, .dark)
                }
                Leaf(name: "kept")
                Text(verbatim: name)
            }
        }
    }

    @Test("Rows show what is selected")
    func selection() {
        struct Rows: View {
            @State var selected: Int? = 1
            var body: some View {
                Button("two") { selected = 2 }
                List(selection: $selected) { ForEach(1..<4, id: \.self) { Leaf(name: "row \($0)") } }
            }
        }
        let test = mounted(Rows())
        #expect(throws: Never.self) { try press("two", test) }
        #expect(test.backend.findWidgets { $0.descriptor.properties.listRowIsSelected == true }.compactMap { $0.descriptor.properties.text } == ["row 2"])
    }

    @Test("A view that changed inside one that changed is evaluated once")
    func nestedChanges() throws {
        struct Inner: View {
            let model: Model
            @State private var count = 0
            var body: some View {
                ran("inner")
                return VStack {
                    Text(verbatim: "\(model.name)\(count)")
                    Button("both") { count += 1; model.name += "!" }
                    Button("own") { count += 1 }
                }
            }
        }
        struct Outer: View {
            let model: Model
            var body: some View { ran("outer"); return VStack { Text(verbatim: model.name); Inner(model: model) } }
        }
        let test = mounted(Outer(model: Model()))
        try press("both", test)
        #expect(texts(test.backend) == ["a!", "a!1"] && bodies == ["outer": 2, "inner": 2])
        // One that changes again later is evaluated again.
        try press("own", test)
        #expect(texts(test.backend) == ["a!", "a!2"] && bodies == ["outer": 2, "inner": 3])
    }

    @Test("A view that changes again after one around it evaluated it is evaluated again")
    func laterChange() throws {
        final class Late { var change: () -> Void = {} }
        struct Inner: View {
            let model: Model, late: Late
            @State private var count = 0
            var body: some View {
                late.change = { count += 1 }
                return Text(verbatim: "\(model.name)\(count)")
            }
        }
        struct Outer: View {
            let model: Model, late: Late
            var body: some View {
                VStack {
                    Inner(model: model, late: late)
                    // Changes the first view's state when that has been evaluated.
                    Text(verbatim: "after").onChange(of: model.name) { late.change() }
                    Button("next") { model.name += "!" }
                }
            }
        }
        let test = mounted(Outer(model: Model(), late: Late()))
        for name in ["a!1", "a!!2"] {
            try press("next", test)
            #expect(texts(test.backend) == [name, "after"])
        }
    }

    @Test("What a view changes when it appears or gets a size is shown, also inside one that changed")
    func ownChanges() throws {
        struct Inner: View {
            let model: Model
            @State private var appeared = "no"
            @State private var width = 0
            var body: some View {
                VStack {
                    Text(verbatim: "\(model.name) \(appeared) \(width)")
                    GeometryReader { proxy in
                        Text(verbatim: "size").onChange(of: proxy.size.width, initial: true) { width = Int(proxy.size.width) }
                    }
                }.onAppear { appeared = "yes"; model.name += "+" }
            }
        }
        struct Outer: View {
            let model: Model
            @State private var isShown = false
            var body: some View {
                VStack {
                    Text(verbatim: model.name)
                    if isShown { Inner(model: model) }
                    Button("show") { isShown = true; model.name += "!" }
                }
            }
        }
        let test = mounted(Outer(model: Model()))
        test.backend.reportsLaidOutSizes = true
        try press("show", test)
        let reader = try #require(test.backend.findWidgets { $0.descriptor.properties.gestureKind == "geometry" }.first)
        test.backend.layOut(reader.handle, size: CGSize(width: 300, height: 200))
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend) == ["a!+", "a!+ yes 300", "size"])
    }

    private struct Longest: PreferenceKey {
        static let defaultValue = 0
        static func reduce(value: inout Int, nextValue: () -> Int) { value = max(value, nextValue()) }
    }

    @Test("A preference reader between two views that changed reads the new value")
    func preferenceBetween() throws {
        struct Inner: View {
            let model: Model
            var body: some View { Text(verbatim: model.name).preference(key: Longest.self, value: model.name.count) }
        }
        struct Reader: View {
            let model: Model
            @State private var longest = 0
            var body: some View {
                VStack {
                    Text(verbatim: "\(longest)")
                    Inner(model: model).onPreferenceChange(Longest.self) { longest = $0 }
                }
            }
        }
        struct Outer: View {
            let model: Model
            var body: some View {
                VStack {
                    Text(verbatim: model.name)
                    Reader(model: model)
                    Button("next") { model.name += "!" }
                }
            }
        }
        let test = mounted(Outer(model: Model()))
        for (name, longest) in [("a!", "2"), ("a!!", "3")] {
            try press("next", test)
            #expect(texts(test.backend) == [name, longest, name])
        }
    }

    @Test("Values are compared by their fields")
    func comparisons() {
        struct Plain { var a: Int8 = 1; var b = 2.0; var c: String? = "a string that is stored elsewhere" }
        struct Holder { var plain = Plain(); weak var object: Model?; }
        enum Choice { case one, two(String) }
        let object = Model(), number = 3
        #expect(SameInputs.areSame(Plain(), Plain()) && !SameInputs.areSame(Plain(), Plain(b: 3)))
        #expect(!SameInputs.areSame(Holder(object: object), Holder(object: object)))
        #expect(!SameInputs.areSame(Choice.one, .two("a")))
        #expect(SameInputs.areSame(object, object) && !SameInputs.areSame(object, Model()))
        #expect(SameInputs.areSame(Optional(object), object) && !SameInputs.areSame(Optional(object), nil))
        let pair = (1 as Int8, "a", object), other = (1 as Int8, "b", object)
        #expect(SameInputs.areSame(pair, pair) && !SameInputs.areSame(pair, other))
        #expect(SameInputs.areSame(anything: [1, 2], [1, 2]) && !SameInputs.areSame(anything: [1, 2], ["1"]))
        struct Action { let run: () -> Void }
        struct Getter { let get: () -> Int }
        let action = Action { _ = object.name }, getter = Getter { number + object.name.count }
        func another() -> Getter { Getter { number + object.name.count } }
        #expect(SameInputs.areSame(action, action) && SameInputs.areSame(getter, getter) && !SameInputs.areSame(another(), another()))
        // Optimized it is only the object, and then a new one can't be told from the old.
        let bare = Getter { object.name.count }
        #expect(!SameInputs.areSame(bare, bare))
        #expect(SameInputs.areSame(EnvironmentValues().inheritedStyles, EnvironmentValues().inheritedStyles))
    }

    @Test("The types made from one generic type are looked up once for what none of them conforms to")
    func lookups() {
        struct Box<Value> { var value: Value }
        _ = SameInputs.comparison(of: Box<Int8>.self)
        let known = SameInputs.missingConformances
        #expect(SameInputs.areSame(Box(value: "a"), Box(value: "a")) && !SameInputs.areSame(Box(value: "a"), Box(value: "b")))
        // Neither another box nor String, which is Equatable, adds that Box isn't.
        #expect(!SameInputs.missingConformances.subtracting(known).contains { new in known.contains { $0.type == new.type } })
        #expect(known.count { $0.type == SameInputs.genericType(of: Box<Int8>.self) } == 2)
    }

    @Test("A view with an app's own property wrapper is left alone, and follows what the wrapper is made of")
    func ownWrapper() throws {
        let test = mounted(Parent { value, _ in
            OwnLeaf(own: Own(step: value < 3 ? 1 : 10)).environment(\.colorScheme, value == 2 ? .dark : .light)
        })
        for (tap, title, count) in [("next", "own 0 light", 1), ("own 0 light", "own 1 light", 2), ("next", "own 1 dark", 3), ("next", "own 1 light", 4)] {
            try press(tap, test)
            #expect(test.backend.findWidgets { $0.descriptor.properties.title == title }.count == 1 && bodies["own"] == count, "\(tap): \(bodies)")
        }
        try press("own 1 light", test) // with the new step
        #expect(test.backend.findWidgets { $0.descriptor.properties.title == "own 11 light" }.count == 1)
    }

    @Test("A view with a binding of an observable object is left alone, and follows the object")
    func objectBinding() throws {
        let models = [OldModel(), OldModel()]
        models[1].name = "other"
        let test = mounted(Parent { value, _ in OldHolder(model: models[value / 2], ownName: "value \(value)") })
        try press("next", test)
        #expect(texts(test.backend) == ["value 1", "bound a"] && bodies["old binding"] == 1)
        models[0].name = "b"
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend) == ["value 1", "bound b"] && bodies["old binding"] == 2)
        try press("next", test)
        #expect(texts(test.backend) == ["value 2", "bound other"] && bodies["old binding"] == 3)
        models[1].name = "c"
        test.reconciler.flushIfNeeded()
        #expect(texts(test.backend) == ["value 2", "bound c"])
    }

    @Test("Enums without a == are the same by their case and what is in it")
    func enums() {
        enum Kind { case none, name(String), pair(Int, note: String?), action(() -> Void), again(String) }
        func same(_ first: Kind, _ second: Kind) -> Bool { SameInputs.areSame(first, second) }
        #expect(same(.none, .none) && same(.name("a"), .name("a")) && same(.pair(1, note: "b"), .pair(1, note: "b")))
        #expect(!same(.none, .name("a")) && !same(.name("a"), .name("b")) && !same(.name("a"), .again("a")) && !same(.pair(1, note: nil), .pair(1, note: "b")))
        let object = OldModel()
        #expect(!same(.action { object.name = "a" }, .action { object.name = "b" }))
    }

    @Test("Types that conform only sometimes are compared, also after one that doesn't")
    func conditionalConformances() {
        struct Plain { var a = 1 }
        #expect(SameInputs.areSame(["a": Plain()], ["a": Plain()]) && !SameInputs.areSame(["a": Plain()], ["a": Plain(a: 2)]))
        _ = SameInputs.comparison(of: Sometimes<Plain>.self)
        #expect(SameInputs.areSame(Sometimes(value: "a"), Sometimes(value: "a")) && !SameInputs.areSame(Sometimes(value: "a"), Sometimes(value: "b")))
        // They don't share their storage.
        var first: [String: Int] = [:], second: [String: Int] = [:]
        for index in 0..<20 { first["\(index)"] = index; second["\(19 - index)"] = 19 - index }
        #expect(SameInputs.areSame(first, second) && !SameInputs.areSame(first, ["0": 0]))
        second["19"] = nil
        second["20"] = 19
        #expect(!SameInputs.areSame(first, second))
        #expect(SameInputs.areSame(Optional(Plain()), Plain()) && SameInputs.areSame(Optional("a"), "a") && !SameInputs.areSame(Optional("a"), "b"))
    }

    @Test("An environment whose values nothing was written to is the same without comparing them")
    func sharedEnvironments() {
        bodies = [:]
        var first = EnvironmentValues()
        first.counted = Counted()
        first[OldModel.self] = OldModel()
        var second = first
        second.stacksLabels = true
        #expect(!SameInputs.areSame(first, second))
        second.stacksLabels = false
        #expect(SameInputs.areSame(first, second) && bodies["compared"] == nil)
        // The objects are another storage than the values, and either can be new.
        second[OldModel.self] = OldModel()
        #expect(!SameInputs.areSame(first, second))
        // Written to, but with the same.
        second = first
        second.counted = Counted()
        #expect(SameInputs.areSame(first, second) && bodies["compared"] == 1)
        second.counted = Counted(value: 2)
        #expect(!SameInputs.areSame(first, second))
    }

    @Test("What is in the environment isn't compared again at each modifier")
    func environmentOfModifiers() throws {
        let test = mounted(Parent { value, _ in
            Text(verbatim: "value \(value)").padding(1).opacity(0.9).padding(2).background(Color.red).padding(3).opacity(0.8)
                .padding(4).background(Color.blue).padding(5).environment(\.counted, Counted())
        })
        bodies = [:]
        try press("next", test)
        #expect(texts(test.backend).contains("value 1"))
        // Once for the view that sets it.
        #expect(bodies["compared", default: 0] <= 2, "compared \(bodies["compared", default: 0]) times")
    }
}
