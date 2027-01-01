import Foundation
@testable import TepCore
import Testing

@Suite("Long lists")
@MainActor
struct LazyRowsTests {
    private func mount(_ view: some View, lazily: Bool = true) -> (MockBackend, Reconciler) {
        let backend = MockBackend(autoFlush: true)
        backend.buildsRowsLazily = lazily
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(view)
        return (backend, reconciler)
    }

    private func rows(_ backend: MockBackend) -> [Int] {
        backend.widgets.values.compactMap { $0.descriptor.properties.text.flatMap { Int($0) } }.sorted()
    }

    private func placeholders(_ backend: MockBackend) -> [(handle: WidgetHandle, span: LazyRowsSpan)] {
        backend.widgets.values
            .compactMap { record in record.descriptor.properties.lazyRows.map { (record.handle, $0) } }
            .sorted { $0.1.first < $1.1.first }
    }

    private struct LongList: View {
        var count = 1000
        var body: some View {
            List { ForEach(0..<count) { Text("\($0)") } }
        }
    }

    @Test("A long list builds its first rows and a placeholder for the rest")
    func buildsFirstRows() throws {
        let (backend, reconciler) = mount(LongList())
        defer { reconciler.unmount() }
        #expect(rows(backend) == Array(0..<40))
        let rest = try #require(placeholders(backend).first)
        #expect(placeholders(backend).count == 1)
        #expect(rest.span.first == 40 && rest.span.count == 960)
        #expect(rest.span.builtFirst == 0 && rest.span.builtCount == 40 && rest.span.builtWidgets == 40 && rest.span.total == 1000)
        // It follows the rows in the list.
        let list = try #require(backend.widgets.values.first { $0.descriptor.kind == .list })
        #expect(list.children.count == 41 && list.children.last == rest.handle)
    }

    private struct Chips: View {
        var body: some View {
            ScrollViewReader { reader in
                Button("Go") { reader.scrollTo(700) }
                ScrollView(.horizontal) { LazyHStack { ForEach(0..<1000, id: \.self) { Text("\($0)") } } }
            }
        }
    }

    @Test("A long LazyHStack builds its first views, more as the host asks, and up to one that is scrolled to")
    func acrossARow() throws {
        let backend = MockBackend(autoFlush: true)
        (backend.buildsRowsLazily, backend.buildsColumnsLazily) = (true, true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Chips())
        defer { reconciler.unmount() }
        #expect(rows(backend) == Array(0..<40))
        let rest = try #require(placeholders(backend).first)
        #expect(placeholders(backend).count == 1 && rest.span.first == 40 && rest.span.count == 960)
        backend.needRows(rest.handle, 0..<70)
        reconciler.flushIfNeeded()
        #expect(rows(backend) == Array(0..<70))
        // What is built stays.
        backend.needRows(rest.handle, 0..<50)
        reconciler.flushIfNeeded()
        #expect(rows(backend) == Array(0..<70))
        backend.tap(try #require(backend.widgets.values.first { $0.descriptor.kind == .button }).handle)
        reconciler.flushIfNeeded()
        #expect(rows(backend) == Array(0..<720) && placeholders(backend).first?.span.count == 280)
    }

    @Test("A host that doesn't show placeholders in a row gets all of its views")
    func acrossARowAtOnce() {
        let (backend, reconciler) = mount(Chips())
        defer { reconciler.unmount() }
        #expect(rows(backend).count == 1000)
    }

    private struct Sections: View {
        static let sizes = [10, 25, 8, 4, 2, 70, 5]
        @State private var isLonger = false
        var body: some View {
            List {
                Button("Longer") { isLonger = true }
                ForEach(0..<Self.sizes.count, id: \.self) { section in
                    Section("s\(section)") {
                        ForEach(0..<(Self.sizes[section] + (isLonger ? 1 : 0)), id: \.self) { Text("\(section * 100 + $0)") }
                    }
                }
            }
        }
    }

    @Test("Short sections after the first rows start with one row, and are whole once the host asks")
    func shortSections() throws {
        let backend = MockBackend(autoFlush: true)
        (backend.buildsRowsLazily, backend.sectionRowsBuiltFirst) = (true, 40)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Sections())
        defer { reconciler.unmount() }
        func built() -> [Int] { (0..<Sections.sizes.count).map { s in rows(backend).filter { $0 / 100 == s }.count } }
        // Of the third section 5 are left, and of the last ones one each. A placeholder stands for at least two rows.
        #expect(built() == [10, 25, 5, 1, 2, 40, 1])
        #expect(placeholders(backend).filter(\.span.isOfShortSection).map(\.span.count).sorted() == [3, 3, 4])
        let fourth = try #require(placeholders(backend).first { $0.span.total == 4 })
        backend.needRows(fourth.handle, 0..<4)
        #expect(built() == [10, 25, 5, 4, 2, 40, 1])
        // More rows in a section that is whole are built at once; one that waits goes on waiting.
        backend.tap(try #require(backend.findFirst(kind: .button)).handle)
        reconciler.flushIfNeeded()
        #expect(built() == [11, 26, 5, 5, 3, 40, 1])
        #expect(placeholders(backend).filter(\.span.isOfShortSection).map(\.span.total).sorted() == [6, 9])
    }

    @Test("A long first section stops at the limit too")
    func limitInSection() throws {
        let backend = MockBackend(autoFlush: true)
        (backend.buildsRowsLazily, backend.sectionRowsBuiltFirst) = (true, 20)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(List {
            Section("a") { ForEach(0..<33, id: \.self) { Text("\($0)") } }
            Section("b") { ForEach(100..<109, id: \.self) { Text("\($0)") } }
        })
        defer { reconciler.unmount() }
        #expect(rows(backend) == Array(0..<20) + [100])
        let first = try #require(placeholders(backend).first { $0.span.total == 33 })
        #expect(first.span.first == 20 && first.span.count == 13 && first.span.isOfShortSection)
        backend.needRows(first.handle, 0..<33)
        #expect(rows(backend) == Array(0..<33) + [100])
    }

    @Test("Rows that were left out when fewer were needed are made anew")
    func rowsComeBack() throws {
        let (backend, reconciler) = mount(LongList())
        defer { reconciler.unmount() }
        func need(_ range: Range<Int>) throws { backend.needRows(try #require(placeholders(backend).first).handle, range) }
        for range in [500..<560, 520..<540, 500..<560, 940..<1000, 960..<1000, 940..<1000] {
            try need(range)
            #expect(rows(backend) == Array(range))
            let list = try #require(backend.findFirst(kind: .list))
            let shown = list.children.filter { backend.widgets[$0]?.descriptor.properties.text != nil }
            #expect(shown.count == range.count, "\(range): \(shown.count)")
        }
    }

    @Test("The rows the host asks for replace the others, and rows in both stay")
    func buildsNeededRows() throws {
        let (backend, reconciler) = mount(LongList())
        defer { reconciler.unmount() }
        let kept = try #require(backend.widgets.values.first { $0.descriptor.properties.text == "35" }).handle
        backend.needRows(try #require(placeholders(backend).first).handle, 30..<70)
        #expect(rows(backend) == Array(30..<70))
        #expect(backend.widgets[kept]?.descriptor.properties.text == "35")
        let spans = placeholders(backend).map(\.span)
        #expect(spans.map(\.first) == [0, 70] && spans.map(\.count) == [30, 930])
        #expect(Set(spans.map(\.group)).count == 1)
        // Either placeholder takes requests; at the end only the one before remains.
        backend.needRows(try #require(placeholders(backend).first).handle, 960..<1000)
        #expect(rows(backend) == Array(960..<1000))
        #expect(placeholders(backend).map(\.span.count) == [960])
    }

    private struct PickedRows: View {
        @State private var picked: Int? = 35
        @State private var ending = ""
        var body: some View {
            Button("Pick") { picked = 36 }
            Button("Change") { ending = "!" }
            List(0..<1000, id: \.self, selection: $picked) { row in HStack { Text(verbatim: "\(row)\(ending)") } }
        }
    }

    @Test("Only the new rows are evaluated when others are needed, and those that stay follow the data and the selection")
    func keepsRows() throws {
        let (backend, reconciler) = mount(PickedRows())
        defer { reconciler.unmount() }
        func tap(_ title: String) throws {
            backend.tap(try #require(backend.widgets.values.first { $0.descriptor.properties.title == title }).handle)
            reconciler.flushIfNeeded()
        }
        func texts() -> Set<String> { Set(backend.widgets.values.compactMap(\.descriptor.properties.text)) }
        func picked() -> [String] {
            backend.widgets.values.filter { $0.descriptor.properties.listRowIsSelected == true }
                .compactMap { $0.children.first.flatMap { backend.widgets[$0]?.descriptor.properties.text } }
        }
        let before = reconciler.evaluationCount
        backend.needRows(try #require(placeholders(backend).first).handle, 10..<50)
        // An HStack and a Text for each of the ten.
        #expect(reconciler.evaluationCount - before == 20)
        #expect(texts() == Set((10..<50).map(String.init)) && picked() == ["35"])
        try tap("Pick")
        #expect(picked() == ["36"])
        backend.needRows(try #require(placeholders(backend).first).handle, 20..<60)
        try tap("Change")
        #expect(texts() == Set((20..<60).map { "\($0)!" }) && picked() == ["36!"])
    }

    private struct EditedRows: View {
        @State private var items = Array(0..<1000)
        @State private var mode = EditMode.inactive
        @State private var note = 0
        @State private var sections = 1
        var body: some View {
            VStack {
                Button("Note \(note)") { note += 1 }
                Button("Edit") { mode = mode.isEditing ? .inactive : .active }
                Button("Drop") { items.removeAll { $0 == 41 } }
                Button("Section") { sections += 1 }
                List {
                    ForEach(items, id: \.self) { Text(verbatim: "\($0)") }.onDelete { _ in }
                    ForEach(1..<sections, id: \.self) { section in
                        Section("s") { ForEach(0..<1000, id: \.self) { Text(verbatim: "\(section * 10_000 + $0)") } }
                    }
                }
            }
            .environment(\.editMode, $mode)
        }
    }

    @Test("Rows that can be edited are left alone after scrolling, until they or their list change")
    func editedRows() throws {
        let (backend, reconciler) = mount(EditedRows())
        defer { reconciler.unmount() }
        func tap(_ title: String) throws {
            backend.tap(try #require(backend.widgets.values.first { $0.descriptor.properties.title?.hasPrefix(title) == true }).handle)
            reconciler.flushIfNeeded()
        }
        func deleteButtons() -> Int { backend.widgets.values.count { $0.descriptor.properties.accessibilityLabel?.hasPrefix("Delete") == true || $0.descriptor.properties.title == "Delete" } }
        backend.needRows(try #require(placeholders(backend).first).handle, 30..<70)
        let before = reconciler.evaluationCount
        try tap("Note")
        #expect(reconciler.evaluationCount - before < 15, "\(reconciler.evaluationCount - before)")
        #expect(rows(backend) == Array(30..<70))
        try tap("Drop")
        #expect(rows(backend) == Array(30..<41) + Array(42..<71))
        #expect(deleteButtons() == 0)
        try tap("Edit")
        #expect(deleteButtons() == 40)
        try tap("Note")
        #expect(deleteButtons() == 40)
        try tap("Edit")
        #expect(deleteButtons() == 0 && rows(backend).count == 40)
        // A section that comes later doesn't build all of its rows either.
        try tap("Section")
        let added = rows(backend).count { $0 >= 10_000 }
        #expect(added > 0 && added < 100, "\(added)")
    }

    @Test("Rows of several widgets are counted as such")
    func countsWidgets() throws {
        let (backend, reconciler) = mount(LazyVStack {
            ForEach(0..<100) { row in
                Text("\(row)")
                Divider()
            }
        })
        defer { reconciler.unmount() }
        #expect(rows(backend).count == 40)
        #expect(try #require(placeholders(backend).first).span.builtWidgets == 80)
    }

    @Test("Sections of a list build their rows lazily; other containers do not")
    func onlyLazyContainers() {
        func built(_ view: some View, lazily: Bool = true) -> Int {
            let (backend, reconciler) = mount(view, lazily: lazily)
            defer { reconciler.unmount() }
            return rows(backend).count
        }
        let texts = ForEach(0..<100) { Text("\($0)") }
        #expect(built(List { Section("S") { texts } }) == 40)
        #expect(built(List { Section("S") { texts }; Section("T") { texts } }) == 80)
        #expect(built(LazyVStack { texts }) == 40)
        #expect(built(VStack { texts }) == 100)
        #expect(built(List { VStack { texts } }) == 100) // one row
        #expect(built(Form { Section("S") { texts } }) == 100)
        #expect(built(LongList(count: 60)) == 60)
        #expect(built(LongList(), lazily: false) == 1000)
    }

    private struct Resizable: View {
        @State var count = 1000
        var body: some View {
            VStack {
                Button("Shrink") { count = 80 }
                Button("Empty") { count = 0 }
                List { ForEach(0..<count) { Text("\($0)") } }
            }
        }
    }

    @Test("A list that gets shorter shows its last rows, then none")
    func followsTheData() throws {
        let (backend, reconciler) = mount(Resizable())
        defer { reconciler.unmount() }
        backend.needRows(try #require(placeholders(backend).first).handle, 500..<540)
        #expect(rows(backend) == Array(500..<540))
        func press(_ title: String) throws {
            backend.tap(try #require(backend.widgets.values.first { $0.descriptor.properties.title == title }).handle)
        }
        try press("Shrink")
        #expect(rows(backend) == Array(40..<80))
        #expect(placeholders(backend).map(\.span.count) == [40])
        try press("Empty")
        #expect(rows(backend).isEmpty && placeholders(backend).isEmpty)
    }

    private final class Visits: TepCombine.ObservableObject {
        @TepCombine.Published var count = 0
    }

    private struct Counter: View {
        let row: Int
        @State private var taps = 0
        @StateObject private var visits = Visits()
        var body: some View {
            Button("tap \(row): \(taps)") { taps += 1 }
            Button("visit \(row): \(visits.count)") { visits.count += 1 }
        }
    }

    private struct Counters: View {
        @State private var ids = Array(0..<200)
        var body: some View {
            VStack {
                Button("Remove 3") { ids.removeAll { $0 == 3 } }
                Button("Add 3") { ids.insert(3, at: 3) }
                List { ForEach(ids, id: \.self) { Counter(row: $0) } }
            }
        }
    }

    @Test("A row that scrolls far away and back has its state, until it leaves the data")
    func keepsState() throws {
        let (backend, reconciler) = mount(Counters())
        defer { reconciler.unmount() }
        func shows(_ title: String) -> Bool { backend.widgets.values.contains { $0.descriptor.properties.title == title } }
        func press(_ title: String) throws {
            backend.tap(try #require(backend.widgets.values.first { $0.descriptor.properties.title == title }).handle)
        }
        func scroll(to rows: Range<Int>) throws { backend.needRows(try #require(placeholders(backend).first).handle, rows) }
        try press("tap 3: 0")
        try press("visit 3: 0")
        for _ in 0..<2 {
            try scroll(to: 100..<140)
            #expect(!shows("tap 3: 1") && shows("tap 120: 0"))
            try scroll(to: 0..<40)
            #expect(shows("tap 3: 1") && shows("visit 3: 1") && shows("tap 4: 0"))
        }
        // It still updates what is shown.
        try press("tap 3: 1")
        try press("visit 3: 1")
        #expect(shows("tap 3: 2"))
        reconciler.flushIfNeeded()
        #expect(shows("visit 3: 2"))
        // Taken out of the data while it is away, it starts over.
        try scroll(to: 100..<140)
        try press("Remove 3")
        try press("Add 3")
        try scroll(to: 0..<40)
        #expect(shows("tap 3: 0") && shows("visit 3: 0"))
    }

    @Test("Clamping keeps the number of rows where it can")
    func clamps() {
        #expect(_LazyRows.clamped(10..<50, to: 100) == 10..<50)
        #expect(_LazyRows.clamped(90..<130, to: 100) == 60..<100)
        #expect(_LazyRows.clamped(90..<130, to: 20) == 0..<20)
        #expect(_LazyRows.clamped(5..<9, to: 0) == 0..<0)
    }
}
