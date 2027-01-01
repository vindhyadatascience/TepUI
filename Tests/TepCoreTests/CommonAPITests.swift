import Foundation
import Testing
@testable import TepAndroid
@testable import TepCore

private struct Places: PreferenceKey {
    static let defaultValue: [Anchor<CGRect>] = []
    static func reduce(value: inout [Anchor<CGRect>], nextValue: () -> [Anchor<CGRect>]) { value += nextValue() }
}

private struct Total: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

private struct NoteTitle: FocusedValueKey { typealias Value = String }

private extension FocusedValues {
    var noteTitle: String? {
        get { self[NoteTitle.self] }
        set { self[NoteTitle.self] = newValue }
    }
}

@Suite("Common APIs", .serialized) @MainActor
struct CommonAPITests {
    @Test("An anchor from one view is read in the space of another")
    func anchors() throws {
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        var seen: [CGRect] = []
        reconciler.mount(
            Text("chosen").anchorPreference(key: Places.self, value: .bounds) { [$0] }
                .overlayPreferenceValue(Places.self) { places in
                    GeometryReader { proxy in
                        let _ = seen = places.map { proxy[$0] }
                        Text("ring")
                    }
                }
        )
        let hosts = backend.findWidgets(where: { $0.descriptor.properties.positionSources != nil })
        let anchor = try #require(hosts.first { $0.children.contains { backend.widgets[$0]?.descriptor.properties.text == "chosen" } })
        let reader = try #require(hosts.first { $0.handle != anchor.handle })
        backend.layOut(anchor.handle, size: CGSize(width: 50, height: 20))
        anchor.descriptor.properties.positionSources?.forEach { $0.update(CGPoint(x: 110, y: 70)) }
        reader.descriptor.properties.positionSources?.forEach { $0.update(CGPoint(x: 100, y: 50)) }
        reconciler.flushIfNeeded()
        #expect(seen == [CGRect(x: 10, y: 20, width: 50, height: 20)])
        let stack = try #require(backend.findWidgets(where: { $0.descriptor.kind == .zStack }).first)
        #expect(stack.descriptor.properties.stackSizedBy == "first", "an overlay doesn't make the view larger")
        let frame = CGRect(x: 10, y: 10, width: 40, height: 20)
        #expect(Anchor<CGPoint>.Source.bottomTrailing.place(frame) == CGPoint(x: 50, y: 30))
        #expect(Anchor<CGPoint>.Source.point(CGPoint(x: 1, y: 2)).place(frame) == CGPoint(x: 11, y: 12))
    }

    @Test("A font around a List is for its search field and its rows")
    func fontsAroundLists() throws {
        struct Page: View {
            @State var text = "abc"
            var body: some View {
                VStack {
                    List {
                        TextField("Outer", text: $text)
                        SecureField("Secret", text: $text)
                        TextField("Own", text: $text).font(.title)
                        HStack { TextField("Row", text: $text) }.font(.caption)
                        Text("Label")
                    }
                    .searchable(text: $text, prompt: "Search")
                    TextField("Beside", text: $text)
                }
                .font(.system(size: 31))
            }
        }
        let backend = MockBackend(autoFlush: true)
        Reconciler(backend: backend).mount(Page())
        func font(_ placeholder: String) -> Font? {
            backend.findWidgets { $0.descriptor.properties.placeholder == placeholder || $0.descriptor.properties.searchPrompt == placeholder }.first?.descriptor.properties.font
        }
        #expect(font("Search") == .system(size: 31))
        #expect(font("Beside") == .system(size: 31))
        #expect(font("Outer") == .system(size: 31))
        #expect(font("Secret") == .system(size: 31))
        #expect(font("Own") == .title)
        #expect(font("Row") == .caption)
    }

    @Test("transformPreference changes what is inside, and nothing beside it")
    func transformedPreference() {
        var total = 0
        let reconciler = Reconciler(backend: MockBackend(autoFlush: true))
        reconciler.mount(
            HStack {
                VStack { Text("a").preference(key: Total.self, value: 2); Text("b").preference(key: Total.self, value: 3) }
                    .transformPreference(Total.self) { $0 *= 10 }
                Text("c").preference(key: Total.self, value: 1)
            }
            .onPreferenceChange(Total.self) { total = $0 }
        )
        #expect(total == 51)
        reconciler.unmount()
    }

    private struct ReadsText: View {
        @Environment(\.lineLimit) var lines
        @Environment(\.multilineTextAlignment) var alignment
        @Environment(\.minimumScaleFactor) var scale
        @Environment(\.lineSpacing) var spacing
        @Environment(\.truncationMode) var truncation
        @Environment(\.textCase) var textCase
        let report: (String) -> Void
        var body: some View {
            let _ = report("\(lines.map(String.init) ?? "-") \(alignment) \(scale) \(spacing) \(truncation) \(textCase.map(\.rawValue) ?? "-")")
            Text("t")
        }
    }

    @Test("The text settings of a container are environment values, and setting those sets them")
    func textSettings() {
        var seen: [String] = []
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack {
            ReadsText { seen.append($0) }
            VStack { ReadsText { seen.append($0) } }
                .lineLimit(2).multilineTextAlignment(.center).minimumScaleFactor(0.5).lineSpacing(3).truncationMode(.head).textCase(.uppercase)
            Text("limited").transformEnvironment(\.lineLimit) { $0 = $0.map { $0 + 1 } }.environment(\.lineLimit, 4)
        })
        #expect(seen == ["- leading 1.0 0.0 tail -", "2 center 0.5 3.0 head uppercase"])
        #expect(backend.findWidgets(where: { $0.descriptor.properties.text == "limited" }).first?.descriptor.properties.lineLimit == 5)
        reconciler.unmount()
    }

    private func mounted(_ view: some View) -> (MockBackend, Reconciler) {
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(view)
        return (backend, reconciler)
    }

    @Test("Rows say whether they can be deleted, moved and selected")
    func rowEdits() throws {
        final class Model: TepCore.ObservableObject { @TepCore.Published var isLocked = true; var deleted: IndexSet? }
        struct Row: View {
            @ObservedObject var model: Model
            let number: Int
            var body: some View { Text(verbatim: "\(number)").deleteDisabled(number == 1 && model.isLocked).moveDisabled(number == 0) }
        }
        struct Screen: View {
            @ObservedObject var model: Model
            @State private var mode = EditMode.active
            var body: some View {
                List { ForEach(0..<3) { Row(model: model, number: $0) }.onDelete { model.deleted = $0 }.onMove { _, _ in } }
                    .environment(\.editMode, $mode)
            }
        }
        let model = Model()
        let (backend, reconciler) = mounted(Screen(model: model))
        func count(_ title: String) -> Int {
            backend.findWidgets { $0.descriptor.kind == .button && ($0.descriptor.properties.title ?? $0.descriptor.properties.accessibilityLabel) == title }.count
        }
        /// The rows that can be dragged.
        func draggable() -> Int { backend.findWidgets { $0.descriptor.properties.dragPayload != nil }.count }
        backend.drainFlushes()
        reconciler.flushIfNeeded()
        #expect(count("Delete") == 2 && count("Move Up") == 2 && count("Move Down") == 2 && draggable() == 2)
        model.isLocked = false
        backend.drainFlushes()
        reconciler.flushIfNeeded()
        #expect(count("Delete") == 3 && draggable() == 2, "the first can only be deleted")

        let (list, _) = mounted(List(0..<3, id: \.self, selection: .constant(Set<Int>())) { Text(verbatim: "\($0)").selectionDisabled($0 == 1) })
        #expect(list.findWidgets { $0.descriptor.kind == .text }.map { $0.descriptor.properties.listRowIndex != nil } == [true, false, true])
    }

    @Test("A row or section keeps its own @State when a list starts and stops being edited")
    func rowStateSurvivesEditMode() throws {
        struct StatefulRow: View {
            let name: String
            @State private var taps = 0
            var body: some View {
                Button("\(name): \(taps)") { taps += 1 }
            }
        }
        struct MultiRowItem: View {
            let name: String
            @State private var taps = 0
            var body: some View {
                Button("\(name)-first: \(taps)") { taps += 1 }
                Text(verbatim: "\(name)-second: \(taps)")
            }
        }
        struct StatefulSectionItem: View {
            let title: String
            let empty: Bool
            @State private var isExpanded = true
            @State private var sectionTaps = 0
            var body: some View {
                Section(title, isExpanded: $isExpanded) {
                    if !empty {
                        StatefulRow(name: "\(title)-inner")
                        Button("\(title)-sec: \(sectionTaps)") { sectionTaps += 1 }
                    }
                }
            }
        }
        struct Screen: View {
            @State private var mode = EditMode.inactive
            @State private var rows = ["A", "B"]
            @State private var multi = ["M"]
            @State private var groups = ["G1", "Empty"]
            var body: some View {
                VStack {
                    Button("ToggleEdit") { mode = mode.isEditing ? .inactive : .active }
                    List {
                        ForEach(rows, id: \.self) { StatefulRow(name: $0) }
                            .onDelete { rows.remove(atOffsets: $0) }
                            .onMove { rows.move(fromOffsets: $0, toOffset: $1) }
                    }
                    List {
                        ForEach(multi, id: \.self) { MultiRowItem(name: $0) }
                            .onDelete { multi.remove(atOffsets: $0) }
                    }
                    List {
                        ForEach(groups, id: \.self) { StatefulSectionItem(title: $0, empty: $0 == "Empty") }
                            .onDelete { groups.remove(atOffsets: $0) }
                    }
                }
                .environment(\.editMode, $mode)
            }
        }

        let (backend, reconciler) = mounted(Screen())
        func button(_ title: String) -> MockBackend.WidgetRecord? {
            backend.findWidgets { $0.descriptor.kind == .button && $0.descriptor.properties.title == title }.first
        }
        func deleteCount() -> Int {
            backend.findWidgets {
                $0.descriptor.kind == .button && ($0.descriptor.properties.title ?? $0.descriptor.properties.accessibilityLabel) == "Delete"
            }.count
        }
        func tap(_ title: String) throws {
            backend.tap(try #require(button(title), "missing button \(title)").handle)
            reconciler.flushIfNeeded()
        }

        // Not editing: rows are direct children of List (no HStack wrapper around Buttons) and no Delete buttons exist.
        let lists = backend.findWidgets { $0.descriptor.kind == .list }
        #expect(lists.count == 3)
        #expect(lists[0].children.compactMap { backend.widgets[$0]?.descriptor.kind } == [.button, .button])
        #expect(deleteCount() == 0)

        // Mutate @State inside single row, multi-row item, section itself, and row inside section.
        try tap("A: 0")
        try tap("A: 1")
        try tap("M-first: 0")
        try tap("G1-inner: 0")
        try tap("G1-sec: 0")
        #expect(button("A: 2") != nil)
        #expect(button("M-first: 1") != nil)
        #expect(backend.findWidgets { $0.descriptor.kind == .text && $0.descriptor.properties.text == "M-second: 1" }.count == 1)
        #expect(button("G1-inner: 1") != nil)
        #expect(button("G1-sec: 1") != nil)

        // Enter edit mode: ALL @State survives; only first row of each non-empty item/section gets Delete (2 + 1 + 1 = 4; Empty section gets 0).
        try tap("ToggleEdit")
        #expect(deleteCount() == 4)
        #expect(button("A: 2") != nil)
        #expect(button("M-first: 1") != nil)
        #expect(backend.findWidgets { $0.descriptor.kind == .text && $0.descriptor.properties.text == "M-second: 1" }.count == 1)
        #expect(button("G1-inner: 1") != nil)
        #expect(button("G1-sec: 1") != nil)
        // Multi-row list has HStack(M-first, Spacer, Delete) followed by plain sibling Text(M-second).
        #expect(backend.widgets[lists[1].handle]?.children.compactMap { backend.widgets[$0]?.descriptor.kind } == [.hStack, .text])

        // Mutate @State while editing, then exit edit mode: ALL @State survives and direct Button rows are restored.
        try tap("A: 2")
        try tap("G1-inner: 1")
        try tap("ToggleEdit")
        #expect(deleteCount() == 0)
        #expect(button("A: 3") != nil)
        #expect(button("M-first: 1") != nil)
        #expect(button("G1-inner: 2") != nil)
        #expect(button("G1-sec: 1") != nil)
        #expect(backend.widgets[lists[0].handle]?.children.compactMap { backend.widgets[$0]?.descriptor.kind } == [.button, .button])

        // Re-enter edit mode once more to verify repeated round-trips preserve @State.
        try tap("ToggleEdit")
        #expect(deleteCount() == 4)
        #expect(button("A: 3") != nil)
        #expect(button("G1-inner: 2") != nil)
    }

    @Test("All rows of sections that a ForEach makes can be selected, also with edits and a task around them")
    func selectsAllRowsInSections() throws {
        struct Entry: Identifiable { let id: String }
        struct Page: View {
            let told: (Set<String>) -> Void
            var body: some View {
                List(selection: Binding { Set<String>() } set: { told($0) }) {
                    ForEach(["A", "B"], id: \.self) { group in
                        Section {
                            HStack { Text(verbatim: group) }.selectionDisabled()
                            ForEach((0..<100).map { Entry(id: "\(group)\($0)") }) { entry in
                                Text(verbatim: entry.id).tag(entry.id).onTapGesture(count: 2) {}
                            }.onMove { _, _ in }
                        }.task(id: 1) {}
                    }.onDelete { _ in }
                }
            }
        }
        for isLazy in [false, true] {
            let backend = MockBackend(autoFlush: true)
            if isLazy { (backend.buildsRowsLazily, backend.sectionRowsBuiltFirst) = (true, 40) }
            var all: Set<String> = []
            Reconciler(backend: backend).mount(Page { all = $0 })
            backend.selectOption(try #require(backend.findFirst(kind: .list)).handle, index: -2)
            #expect(all.count == 200 && !all.contains("A") && !all.contains("B"), "lazy: \(isLazy), \(all.count)")
        }
    }

    @Test("A host can select all rows, also those that aren't built, but not those that can't be selected")
    func selectsAllRows() throws {
        final class Chosen { var several: Set<Int> = [-5]; var one: Int? = 7 }
        struct Own: View {
            var body: some View { Text("mine").tag(900) }
        }
        let chosen = Chosen()
        let several = Binding(get: { chosen.several }, set: { chosen.several = $0 })
        let backend = MockBackend(autoFlush: true)
        (backend.buildsRowsLazily, backend.sectionRowsBuiltFirst) = (true, 40)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(List(selection: several) {
            Section("Long") { ForEach(0..<300) { Text(verbatim: "\($0)").selectionDisabled($0 == 1 || $0 == 250) } }
            Section("Shut", isExpanded: .constant(false)) { ForEach(400..<403) { Text(verbatim: "\($0)") } }
            Text("tagged").tag(500)
            Text("disabled").tag(501).disabled(true)
            Text("no row to select")
            Own()
        })
        let list = try #require(backend.widgets.values.first { $0.descriptor.kind == .list })
        #expect(backend.findWidgets { $0.descriptor.properties.text == "299" }.isEmpty, "the last ones aren't built")
        backend.selectOption(list.handle, index: -2)
        #expect(chosen.several == Set(0..<300).subtracting([1, 250]).union([500, 900]))

        // A mouse: a click selects its row alone, and one with Shift up to a row, which is told as -3 less its index.
        func index(_ text: String) throws -> Int {
            try unwrapped(backend.findWidgets { $0.descriptor.properties.text == text }.first?.descriptor.properties.listRowIndex)
        }
        for index in try [-1, index("4"), -3 - index("0")] { backend.selectOption(list.handle, index: index) }
        #expect(chosen.several == [0, 2, 3, 4], "not the row that can't be selected")
        for index in try [-1, index("30"), -3 - index("tagged")] { backend.selectOption(list.handle, index: index) }
        #expect(chosen.several == Set(30..<300).subtracting([250]).union([500]), "also rows that aren't built")

        let (single, _) = mounted(List(0..<3, id: \.self, selection: Binding(get: { chosen.one }, set: { chosen.one = $0 })) { Text(verbatim: "\($0)") })
        single.selectOption(try #require(single.widgets.values.first { $0.descriptor.kind == .list }).handle, index: -2)
        #expect(chosen.one == 7, "a list with one selected row leaves it")
    }

    /// A page that shows its name with its edit mode.
    private struct EditedPage: View {
        let name: String
        @Environment(\.editMode) private var mode

        var body: some View {
            Text(verbatim: "\(name) \(mode?.wrappedValue.isEditing == true)")
            EditButton()
        }
    }

    private struct EditedPages: View {
        let container: String
        @State private var path: [Int] = []
        @State private var tab = 0
        @State private var sheet = false

        var body: some View {
            Button("Next") { (path, tab, sheet) = ([1], 1, true) }
            Button("Back") { (path, tab, sheet) = ([], 0, false) }
            switch container {
            case "stack":
                NavigationStack(path: $path) {
                    VStack { EditedPage(name: "first") }.navigationDestination(for: Int.self) { _ in EditedPage(name: "second") }
                }
            case "tabs":
                TabView(selection: $tab) {
                    EditedPage(name: "first").tabItem { Text("1") }.tag(0)
                    EditedPage(name: "second").tabItem { Text("2") }.tag(1)
                }
            default:
                VStack { EditedPage(name: "first") }.sheet(isPresented: $sheet) { EditedPage(name: "second") }
            }
        }
    }

    @Test("Each page, tab and sheet has an edit mode of its own, and one that is opened again starts without", arguments: ["stack", "tabs", "sheet"])
    func editModeOfPages(container: String) throws {
        // As on iOS, a mode that is set around a stack or tabs isn't that of the pages.
        let (backend, reconciler) = mounted(EditedPages(container: container).environment(\.editMode, container == "sheet" ? nil : .constant(.active)))
        defer { reconciler.unmount() }
        func shows(_ text: String) -> Bool { !backend.findWidgets { $0.descriptor.properties.text == text }.isEmpty }
        func tap(_ title: String) throws {
            let button = try #require(backend.findWidgets { $0.descriptor.kind == .button && $0.descriptor.properties.title == title }.last)
            backend.tap(button.handle)
            reconciler.flushIfNeeded()
        }
        #expect(shows("first false"))
        try tap("Edit")
        #expect(shows("first true"))
        try tap("Next")
        #expect(shows("second false"))
        try tap("Edit")
        #expect(shows("second true"))
        try tap("Back")
        #expect(shows("first true"))
        try tap("Next")
        #expect(shows(container == "tabs" ? "second true" : "second false"))
    }

    #if !os(Windows)
    @Test("On Android a list that is edited says how many rows are selected, and its bar can let go of them")
    func selectionInBar() throws {
        final class Picks { var all: Set<Int> = [1, 2] }
        struct Screen: View {
            let picks: Picks
            @State private var chosen: Set<Int>
            init(_ picks: Picks) { self.picks = picks; _chosen = State(initialValue: picks.all) }
            var body: some View {
                let _ = picks.all = chosen
                VStack { EditButton(); List(0..<5, id: \.self, selection: $chosen) { Text(verbatim: "row \($0)") } }
            }
        }
        let backend = ComposeBackend(), reconciler = Reconciler(backend: backend), picks = Picks()
        reconciler.mount(Screen(picks))
        func title() -> String? { backend.liveWidgets.values.first { $0.kind == .list }?.properties.title }
        #expect(title() == nil, "only in edit mode")
        let button = try #require(backend.liveWidgets.first { $0.value.kind == .button }?.key)
        backend.dispatchClick(handle: button)
        reconciler.flushIfNeeded()
        #expect(title() == "2 selected")
        let list = try #require(backend.liveWidgets.first { $0.value.kind == .list }?.key)
        backend.dispatchSelectionChange(handle: list, index: -1)
        reconciler.flushIfNeeded()
        #expect(title() == nil && picks.all.isEmpty)
    }
    #endif

    @Test("An item that makes several rows keeps them while it is edited, with one set of buttons")
    func editsItemsOfSeveralRows() throws {
        struct Screen: View {
            let mode: EditMode
            var body: some View {
                List {
                    ForEach(0..<2) { group in
                        Text(verbatim: "group \(group)")
                        ForEach(0..<2) { Text(verbatim: "item \(group) \($0)") }
                    }
                    .onDelete { _ in }
                }
                .environment(\.editMode, .constant(mode))
            }
        }
        for mode in [EditMode.inactive, .active] {
            let (backend, _) = mounted(Screen(mode: mode))
            let list = try #require(backend.widgets.values.first { $0.descriptor.kind == .list })
            #expect(list.children.count == 6)
            #expect(backend.findWidgets { $0.descriptor.kind == .button && ($0.descriptor.properties.title ?? $0.descriptor.properties.accessibilityLabel) == "Delete" }.count == (mode == .active ? 2 : 0))
        }
    }

    @Test("A section that is moved as a whole keeps its rows while it is edited, with buttons at the first")
    func editsSectionsWithTasks() throws {
        struct Screen: View {
            let mode: EditMode
            var body: some View {
                List(selection: .constant(Set<Int>())) {
                    ForEach(0..<2) { group in section(group) }
                        .onDelete { _ in }
                        .onMove { _, _ in }
                }
                .environment(\.editMode, .constant(mode))
            }
            @ViewBuilder func section(_ group: Int) -> some View {
                Section {
                    HStack { Text(verbatim: "group \(group)") }.contextMenu { Button("Rename") {} }
                    if group == 0 {
                        ForEach(10..<12) { Text(verbatim: "item \($0)") }
                        Button("Show More") {}
                    }
                }
                .task(id: group) {}
                .task(id: mode == .active) {}
            }
        }
        for mode in [EditMode.inactive, .active] {
            let (backend, _) = mounted(Screen(mode: mode))
            let list = try #require(backend.widgets.values.first { $0.descriptor.kind == .list })
            let sections = list.children.compactMap { backend.widgets[$0] }
            #expect(sections.map(\.descriptor.kind) == [.section, .section] && sections.map(\.children.count) == [4, 1], "\(mode)")
            #expect(backend.findWidgets { $0.descriptor.properties.dragPayload != nil }.map(\.descriptor.kind) == (mode == .active ? [.hStack, .hStack] : [.section, .section]))
            let items = backend.findWidgets { $0.descriptor.properties.text?.hasPrefix("item") == true }
            #expect(items.count == 2 && items.allSatisfy { $0.descriptor.properties.listRowIndex != nil }, "they can be selected")
            #expect(backend.findWidgets { $0.descriptor.kind == .button && ($0.descriptor.properties.title ?? $0.descriptor.properties.accessibilityLabel) == "Delete" }.count == (mode == .active ? 2 : 0))
        }
    }

    @Test("The first row of a section that is edited goes on changing, and looks the same")
    func editedSectionsUpdate() throws {
        struct Screen: View {
            let mode: EditMode
            @State private var open: Int?
            var body: some View {
                List {
                    ForEach(0..<2) { group in section(group) }.onDelete { _ in }.onMove { _, _ in }
                }
                .environment(\.editMode, .constant(mode))
            }
            @ViewBuilder func section(_ group: Int) -> some View {
                let isOpen = open == group
                Section {
                    HStack {
                        Button { open = isOpen ? nil : group } label: {
                            HStack { Text(verbatim: "group \(group)"); Text(verbatim: isOpen ? "down" : "right") }
                        }
                        .buttonStyle(.plain).accessibilityLabel(isOpen ? "Close \(group)" : "Open \(group)")
                    }
                    .contextMenu { Button("Rename") {} }
                    if isOpen { Text(verbatim: "item") }
                }
                .task(id: isOpen) {}
            }
        }
        for mode in [EditMode.inactive, .active] {
            let (backend, reconciler) = mounted(Screen(mode: mode))
            func texts() -> [String] { backend.findWidgets { $0.descriptor.kind == .text }.compactMap(\.descriptor.properties.text) }
            let button = try #require(backend.findWidgets { $0.descriptor.properties.accessibilityLabel == "Open 0" }.first)
            backend.tap(button.handle)
            backend.drainFlushes()
            reconciler.flushIfNeeded()
            #expect(texts().filter { $0 == "down" }.count == 1 && texts().contains("item"), "\(mode) \(texts())")
            let sections = backend.findWidgets { $0.descriptor.kind == .section }.map(\.descriptor.properties)
            #expect(sections.count == 2 && sections.allSatisfy { $0.sectionHasHeaderView == nil && $0.sectionHasFooterView == nil })
        }
    }

    @Test("A header or footer that makes nothing is none, so that no row is taken for it")
    func emptySectionEdges() throws {
        struct Screen: View {
            let hasEdges: Bool
            var body: some View {
                List {
                    Section { Text("Row") } header: { if hasEdges { Text("Header") } } footer: { if hasEdges { Text("Footer") } }
                }
            }
        }
        for hasEdges in [false, true] {
            let (backend, _) = mounted(Screen(hasEdges: hasEdges))
            let section = try #require(backend.findFirst(kind: .section))
            #expect(section.descriptor.properties.sectionHasHeaderView == (hasEdges ? true : nil))
            #expect(section.descriptor.properties.sectionHasFooterView == (hasEdges ? true : nil))
            #expect(section.children.count == (hasEdges ? 3 : 1))
        }
    }

    @Test("defaultFocus focuses when the view appears")
    func defaultFocus() {
        struct Screen: View {
            @FocusState var field: Int?
            var body: some View {
                VStack {
                    TextField("a", text: .constant("")).focused($field, equals: 1)
                    TextField("b", text: .constant("")).focused($field, equals: 2)
                }
                .defaultFocus($field, 2)
            }
        }
        let (backend, reconciler) = mounted(Screen())
        backend.drainFlushes()
        reconciler.flushIfNeeded()
        #expect(backend.findWidgets { $0.descriptor.kind == .textField }.map { $0.descriptor.properties.isFocused == true } == [false, true])
    }

    @Test("A shape, a background and a view in a style that blends are blended")
    func blendedStyles() throws {
        let red: AnyShapeStyle = Color.red.blendMode(.multiply)
        let gradient: AnyShapeStyle = LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom).blendMode(.multiply)
        let views = [
            AnyView(Circle().fill(red)), AnyView(Circle().stroke(gradient)), AnyView(Rectangle().fill(.blue).stroke(red)),
            AnyView(Image(systemName: "star").foregroundStyle(red)), AnyView(Text("A").padding().background(red)),
        ]
        for (index, view) in views.enumerated() {
            let (backend, _) = mounted(view)
            #expect(backend.findWidgets { $0.descriptor.properties.blendMode == "multiply" }.count == 1, "\(index)")
        }
    }

    @Test("Bars, sheets, lists and buttons are told their looks")
    func surfaces() throws {
        let (backend, _) = mounted(VStack {
            List { Text("row") }.scrollContentBackground(.hidden).navigationSubtitle("sub").toolbarBackground(Color.red, for: .navigationBar)
            VStack { Button("a") {}; Button("b") {}.buttonBorderShape(.roundedRectangle(radius: 3)) }.buttonBorderShape(.capsule)
            Text("c").presentationBackground(Color.blue).presentationCornerRadius(5).rotation3DEffect(.degrees(40), axis: (x: 0, y: 2, z: 0))
        })
        let list = try #require(backend.findFirst(kind: .list)).descriptor.properties
        #expect(list.hidesScrollBackground == true && list.navigationSubtitle == "sub" && list.barBackground == Color.red.value)
        #expect(backend.findWidgets { $0.descriptor.kind == .button }.map(\.descriptor.properties.buttonBorderShape) == ["capsule", "roundedRectangle(3.0)"])
        let (plain, _) = mounted(List { Text("row") }.toolbarBackground(.thinMaterial, for: .navigationBar))
        #expect(plain.findFirst(kind: .list)?.descriptor.properties.barBackground == nil, "a bar of a material looks as it does there")
        let text = try #require(backend.findWidgets { $0.descriptor.properties.text == "c" }.first).descriptor.properties
        #expect(text.sheetBackground == Color.blue.value && text.sheetCornerRadius == 5 && text.rotationY == 40 && text.rotationX == 0)
    }

    @Test("A representation is there for screen readers, instead of the view")
    func representation() throws {
        let (backend, _) = mounted(VStack { Text("stars").accessibilityRepresentation { Slider(value: .constant(0.5)) } })
        #expect(backend.findWidgets { $0.descriptor.properties.text == "stars" }.first?.descriptor.properties.accessibilityHidden == true)
        #expect(backend.findFirst(kind: .slider)?.descriptor.properties.accessibilityHidden != true)
    }

    @Test("A background after a blur or blend mode is outside of it", arguments: [AnyView(Text("A").blur(radius: 3)), AnyView(Text("A").blendMode(.multiply))])
    func effectsInsideBackground(_ view: AnyView) throws {
        let backend = MockBackend()
        Reconciler(backend: backend).mount(view.background(Color.red))
        let text = try #require(backend.findFirst(kind: .text)?.descriptor.properties)
        #expect(text.blurRadius != nil || text.blendMode != nil)
        #expect(text.backgroundColor == nil)
        #expect(backend.widgets.values.contains { $0.descriptor.properties.backgroundColor != nil && $0.descriptor.properties.blurRadius == nil && $0.descriptor.properties.blendMode == nil })
    }

    @Test("Color effects add up, from the inside out")
    func colorEffects() throws {
        let (backend, _) = mounted(VStack {
            Text("a").brightness(0.25).colorInvert()
            Text("b").grayscale(1).background(Color.red)
        }.contrast(0.5))
        let text = try #require(backend.findFirst(kind: .text)).descriptor.properties
        let effects = try #require(text.colorEffects)
        #expect(effects.map(\.kind) == [.brightness, .invert])
        // 1 - (x + 0.25)
        let matrix = _ColorEffect.matrix(of: effects)
        #expect(matrix[0] == -1 && abs(matrix[4] - 0.75) < 1e-9 && matrix[18] == 1)
        let gray = _ColorEffect(kind: .saturation, amount: 0).matrix
        #expect(abs(gray[0] + gray[1] + gray[2] - 1) < 1e-9 && gray[0] == gray[5])
        let turned = _ColorEffect(kind: .hueRotation, amount: 360).matrix
        #expect(zip(turned, _ColorEffect.matrix(of: [])).allSatisfy { abs($0 - $1) < 1e-9 })
        let b = try #require(backend.findWidgets { $0.descriptor.properties.text == "b" }.first).descriptor.properties
        #expect(b.colorEffects != nil && b.backgroundColor == nil, "the background keeps its color")
        #expect(backend.findFirst(kind: .vStack)?.descriptor.properties.colorEffects?.map(\.kind) == [.contrast])
    }

    @Test("Redaction hides texts and pictures, and privacy only what is sensitive")
    func redaction() {
        struct Shown: View {
            @Environment(\.redactionReasons) var reasons
            var body: some View { Text(reasons.isEmpty ? "clear" : "hidden") }
        }
        func colors(_ view: some View) -> [String: Bool] {
            let (backend, reconciler) = mounted(view)
            defer { reconciler.unmount() }
            return Dictionary(uniqueKeysWithValues: backend.findWidgets { $0.descriptor.kind == .text }.map {
                ($0.descriptor.properties.text ?? "", $0.descriptor.properties.foregroundColor == .clear)
            })
        }
        #expect(colors(VStack { Shown(); Text("b").unredacted() }.redacted(reason: .placeholder)) == ["hidden": true, "b": false])
        #expect(colors(VStack { Text("a"); Text("b").privacySensitive() }.redacted(reason: .privacy)) == ["a": false, "b": true])
        #expect(colors(Shown()) == ["clear": false])
    }

    @Test("Symbols take a variant and a scale from around them")
    func symbols() {
        let (backend, _) = mounted(VStack {
            Image(systemName: "bell")
            Label("x", systemImage: "person.fill").symbolVariant(.circle)
            Image(systemName: "star").symbolVariant(.none).imageScale(.small)
        }.symbolVariant(.fill).imageScale(.large))
        let images = backend.findWidgets { $0.descriptor.properties.systemImage != nil }.map(\.descriptor.properties)
        #expect(images.map(\.systemImage) == ["bell.fill", "person.circle.fill", "star"])
        #expect(images.first?.imageScale == 1.28 && images.last?.imageScale == 0.79)
        #expect(SymbolVariants.slash.fill.applied(to: "bell") == "bell.slash.fill")
    }

    @Test("contentMargins are inside the scroll view, and grid cells keep their settings")
    func marginsAndCells() throws {
        let (backend, _) = mounted(VStack {
            ScrollView { Text("a") }
            Grid { GridRow { Text("wide").padding(4).gridCellColumns(2).gridColumnAlignment(.trailing) } }
        }.contentMargins(.horizontal, 20).contentMargins(.top, 5, for: .scrollContent).contentMargins(.all, 9, for: .scrollIndicators))
        let text = try #require(backend.findFirst(kind: .text)).descriptor.properties
        #expect(text.padding == EdgeInsets(top: 5, leading: 20, bottom: 0, trailing: 20))
        let cell = try #require(backend.findWidgets { $0.descriptor.properties.gridCellColumns == 2 }.first).descriptor.properties
        #expect(cell.gridColumnAlignment == .trailing)
    }

    @Test("The view that last had the focus gives @FocusedValue its value, and views that read it follow")
    func focusedValue() throws {
        struct Reader: View {
            @FocusedValue(\.noteTitle) var title
            var body: some View { Text("title \(title ?? "none")") }
        }
        struct Editors: View {
            @State private var first = "one"
            @State private var shows = true
            var body: some View {
                Reader()
                TextField("a", text: $first).focusedValue(\.noteTitle, first)
                if shows { TextField("b", text: .constant("")).focusedValue(\.noteTitle, "two") }
                Button("Hide") { shows = false }
            }
        }
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack { Editors() })
        func title() -> String? {
            backend.findWidgets(where: { $0.descriptor.properties.text?.hasPrefix("title") == true }).first?.descriptor.properties.text
        }
        let fields = backend.findWidgets(where: { $0.descriptor.kind == .textField }).sorted { $0.handle.rawValue < $1.handle.rawValue }
        #expect(title() == "title two", "nothing had the focus: the last one built")
        backend.setFocused(fields[0].handle, isFocused: true)
        #expect(title() == "title one")
        backend.enterText(fields[0].handle, text: "changed")
        #expect(title() == "title changed")
        backend.setFocused(fields[0].handle, isFocused: false)
        backend.setFocused(fields[1].handle, isFocused: true)
        #expect(title() == "title two")
        backend.tap(try #require(backend.findWidgets(where: { $0.descriptor.kind == .button }).first).handle)
        #expect(title() == "title changed", "the other one is gone")
        reconciler.unmount()
        #expect(FocusedValuesStore.shared.values.noteTitle == nil)
    }

    private struct Same: View, Equatable {
        var body: some View { Text("same") }
    }

    @Test("Equatable views and tasks with a priority")
    func small() async throws {
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        var ran: [String] = []
        reconciler.mount(Same().equatable().task(priority: .high) { ran.append("a") }.task(id: 1, priority: .low) { ran.append("b") })
        #expect(backend.findWidgets(where: { $0.descriptor.properties.text == "same" }).count == 1)
        for _ in 0..<200 where ran.count < 2 { try await Task.sleep(for: .milliseconds(5)) }
        #expect(ran.sorted() == ["a", "b"])
        reconciler.unmount()
    }

    #if !(os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))
    private struct Photo: Transferable {
        let bytes: Data
        static var transferRepresentation: some TransferRepresentation {
            DataRepresentation(importedContentType: .image) { Photo(bytes: $0) }
        }
    }

    private struct Movie: Transferable {
        let name: String
        let size: Int
        let file: URL
        static var transferRepresentation: some TransferRepresentation {
            FileRepresentation(contentType: .movie) { _ in SentTransferredFile(URL(fileURLWithPath: "/")) } importing: {
                Movie(name: $0.file.pathExtension, size: try Data(contentsOf: $0.file).count, file: $0.file)
            }
        }
    }

    private struct Note: Codable, Transferable {
        let text: String
        static var transferRepresentation: some TransferRepresentation {
            CodableRepresentation(contentType: .json)
            ProxyRepresentation(importing: { (text: String) in Note(text: text) })
        }
    }

    @Test("What people pick loads as the app's own types")
    func transferables() async throws {
        let photo = TepPhotosPickerItem(supportedContentTypes: [.png], data: Data([1, 2, 3]))
        #expect(try await photo.loadTransferable(type: Photo.self)?.bytes == Data([1, 2, 3]))
        #expect(try await photo.loadTransferable(type: Movie.self) == nil, "a picture isn't a movie")
        let movie = try await TepPhotosPickerItem(supportedContentTypes: [.mpeg4Movie], data: Data([1, 2])).loadTransferable(type: Movie.self)
        #expect(movie?.size == 2 && movie?.name == "mp4")
        #expect(movie.map { FileManager.default.fileExists(atPath: $0.file.deletingLastPathComponent().path) } == false, "the file was for the importer only")
        let json = TepPhotosPickerItem(supportedContentTypes: [.json], data: Data(#"{"text":"hi"}"#.utf8))
        #expect(try await json.loadTransferable(type: Note.self)?.text == "hi")
        let text = TepPhotosPickerItem(supportedContentTypes: [.utf8PlainText], data: Data("plain".utf8))
        #expect(try await text.loadTransferable(type: Note.self)?.text == "plain")
    }
    #endif
}
