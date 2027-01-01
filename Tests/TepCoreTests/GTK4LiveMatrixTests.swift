#if os(Linux) && canImport(CGTK4Adwaita)
import CGTK4Adwaita
import Foundation
import Testing
@testable import TepCore
@testable import TepGTK

@MainActor @Observable
private final class BoxedRows { var rows = ["one"] }

private struct BoxedRowsPage: View {
    let model: BoxedRows
    private func named(_ name: String) -> some View { Text(verbatim: name).accessibilityIdentifier(name) }

    var body: some View {
        VStack {
            DisclosureGroup(isExpanded: .constant(true)) { ForEach(model.rows, id: \.self) { named($0) } } label: { named("x"); named("y") }
            GroupBox { named("a"); named("b") } label: { named("name") }
            GroupBox { named("c"); named("d") }
        }
    }
}

// For the compatibility matrix: that a view or modifier does its main thing on Linux, read from places and pixels.
extension GTK4LiveBackendTests {
    /// Shows a view in a window of 300 x 300, for `look` to read it.
    private func showing(_ view: some View, look: @MainActor (_ on: MatrixWindow) async -> Void) async throws {
        let backend = GTK4AdwaitaBackend()
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        defer { reconciler.unmount() }
        reconciler.mount(view)
        let shown = MatrixWindow(backend: backend, reconciler: reconciler)
        await backend.withLiveTestWindow(width: 300, height: 300) {
            await shown.rest()
            await look(shown)
        }
    }

    @MainActor
    struct MatrixWindow {
        let backend: GTK4AdwaitaBackend, reconciler: Reconciler

        func rest(_ frames: Int = 15) async {
            for _ in 0..<frames {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
        }

        func handle(_ name: String) -> WidgetHandle? {
            backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }?.key
        }

        func place(_ name: String) -> CGRect { handle(name).map { backend.livePlace(of: $0) } ?? .null }

        /// Red, green and blue from 0 to 255 at a part of the width and height.
        func color(_ name: String, _ x: Double = 0.5, _ y: Double = 0.5) -> [Int] {
            guard let color = handle(name).flatMap({ backend.liveColor(of: $0, x: x, y: y) }) else { return [] }
            return [color >> 16 & 255, color >> 8 & 255, color & 255]
        }
    }

    private var red: Color { Color(red: 1, green: 0, blue: 0) }
    private var blue: Color { Color(red: 0, green: 0, blue: 1) }

    @Test("Matrix: stacks, grids and layouts put their views where SwiftUI does")
    func matrixPlaces() async throws {
        struct Changing: View {
            let isColumn: Bool, name: String
            var body: some View {
                let layout = isColumn ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
                layout {
                    Color.red.frame(width: 20, height: 10)
                    Color.blue.frame(width: 20, height: 10).accessibilityIdentifier(name)
                }
            }
        }
        func box(_ name: String, _ width: CGFloat = 20, _ height: CGFloat = 10) -> some View {
            red.frame(width: width, height: height).accessibilityIdentifier(name)
        }
        try await showing(VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) { box("over"); Divider().accessibilityIdentifier("line"); box("under") }.frame(width: 100)
            ScrollView { ForEach(0..<2) { box("bare \($0)") } }.frame(width: 100, height: 40)
            ScrollView(.horizontal) { LazyHStack(spacing: 5) { box("lazy 0"); box("lazy 1") } }.frame(width: 100, height: 20)
            ScrollView { LazyVStack(spacing: 5) { box("row 0"); box("row 1") } }.frame(width: 100, height: 40)
            ScrollView(.horizontal) {
                LazyHGrid(rows: [GridItem(.fixed(10), spacing: 4), GridItem(.fixed(10))], spacing: 6) {
                    ForEach(0..<4) { box("cell \($0)") }
                }
            }.frame(width: 100, height: 30)
            HStack(spacing: 0) { Changing(isColumn: false, name: "in row"); Changing(isColumn: true, name: "in column") }
            Group { box("group 0"); box("group 1") }
            Label { Text("Title").accessibilityIdentifier("title") } icon: { box("icon") }
        }) { shown in
            let place = shown.place
            #expect(place("line").width == 100 && (1...3).contains(place("line").height), "\(place("line"))")
            #expect(place("under").minY == place("over").maxY + place("line").height)
            #expect(place("lazy 1").minX == place("lazy 0").maxX + 5 && place("lazy 1").minY == place("lazy 0").minY)
            #expect(place("row 1").minY == place("row 0").maxY + 5 && place("row 1").midX == place("row 0").midX)
            #expect(place("bare 1").minY == place("bare 0").maxY + 8 && place("bare 1").midX == place("bare 0").midX)
            // A grid of rows fills a column first.
            #expect(place("cell 1").minY == place("cell 0").maxY + 4 && place("cell 1").minX == place("cell 0").minX)
            #expect(place("cell 2").minX == place("cell 0").maxX + 6 && place("cell 2").minY == place("cell 0").minY)
            #expect(place("in row").minX == 20 && place("in column").minX == 40)
            #expect(place("in column").minY == place("in row").minY + 5, "\(place("in column")) \(place("in row"))")
            #expect(place("group 1").minY == place("group 0").maxY)
            #expect(place("title").minX > place("icon").maxX && abs(place("title").midY - place("icon").midY) <= 1, "\(place("title")) \(place("icon"))")
        }
    }

    @Test("Matrix: room goes to a priority, split panes and a titled box")
    func matrixRoom() async throws {
        try await showing(VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("A text that needs more room than there is").lineLimit(1).accessibilityIdentifier("first")
                Text("A text that needs more room than there is").lineLimit(1).layoutPriority(1).accessibilityIdentifier("prior")
            }
            .frame(width: 280)
            HSplitView { red.accessibilityIdentifier("left"); blue.accessibilityIdentifier("right") }.frame(width: 300, height: 40)
            ScrollView(.horizontal) {
                red.frame(height: 10).containerRelativeFrame(.horizontal, count: 3, spacing: 0).accessibilityIdentifier("third")
            }
            GroupBox("Title") { red.frame(width: 50, height: 10).accessibilityIdentifier("inside") }.accessibilityIdentifier("box")
        }) { shown in
            let place = shown.place
            #expect(place("prior").width > place("first").width + 100, "\(place("prior")) \(place("first"))")
            #expect(place("third").width == 100, "\(place("third"))")
            #expect(place("left").maxX <= place("right").minX && place("right").maxX == 300 && place("left").width > 50)
            #expect(place("box").insetBy(dx: 2, dy: 2).contains(place("inside")) && place("inside").minY > place("box").minY + 15)
        }
    }

    @Test("Every view in a box or a group is shown under its label, also when views come and go")
    func severalViewsInBoxes() async throws {
        let model = BoxedRows()
        try await showing(BoxedRowsPage(model: model)) { shown in
            let place = shown.place
            @MainActor func areBelowEachOther(_ names: String...) -> Bool { zip(names, names.dropFirst()).allSatisfy { place($0).height > 0 && place($1).minY >= place($0).maxY } }
            #expect(areBelowEachOther("x", "one") && place("y").minX >= place("x").maxX)
            #expect(areBelowEachOther("name", "a", "b", "c", "d"))
            model.rows = ["one", "two", "three"]
            await shown.rest()
            #expect(areBelowEachOther("x", "one", "two", "three", "name"))
            model.rows = ["three"]
            await shown.rest()
            #expect(areBelowEachOther("x", "three", "name"))
        }
    }

    @Test("Matrix: a calendar goes back to the app's date if that stays as it is")
    func matrixDates() async throws {
        let march = { (day: Int) in Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: day, hour: 12))! }
        try await showing(DatePicker("Day", selection: .constant(march(14)), in: march(12)..., displayedComponents: .date)) { shown in
            guard let picker = shown.backend.liveWidgets.first(where: { $0.value.kind == .datePicker })?.key,
                  let root = shown.backend.nativePointers[picker],
                  let calendar = g_object_get_data(UnsafeMutableRawPointer(root).assumingMemoryBound(to: GObject.self), "tepui-dp-calendar")
            else { Issue.record("no calendar"); return }
            let before = shown.backend.liveDatePickerButtonLabel(for: picker), other = g_date_time_new_local(2026, 2, 3, 12, 0, 0)
            #expect(before?.contains("14") == true)
            gtk_calendar_select_day(OpaquePointer(calendar), other)
            g_date_time_unref(other)
            #expect(shown.backend.liveDatePickerButtonLabel(for: picker) != before)
            await shown.rest()
            #expect(shown.backend.liveDatePickerButtonLabel(for: picker) == before)
        }
    }

    @Test("A graphical date picker has its calendar in place")
    func calendarInPlace() async throws {
        let picker = DatePicker("Day", selection: .constant(Date(timeIntervalSince1970: 1_735_732_800)), displayedComponents: .date)
        var heights: [CGFloat] = []
        for isGraphical in [false, true] {
            try await showing(VStack { isGraphical ? AnyView(picker.datePickerStyle(.graphical)) : AnyView(picker) }) { shown in
                guard let handle = shown.backend.liveWidgets.first(where: { $0.value.kind == .datePicker })?.key,
                      let root = shown.backend.nativePointers[handle], let button = tepui_date_picker_button(root),
                      let calendar = g_object_get_data(UnsafeMutableRawPointer(root).assumingMemoryBound(to: GObject.self), "tepui-dp-calendar")
                else { Issue.record("no picker"); return }
                #expect((gtk_widget_get_mapped(calendar.assumingMemoryBound(to: GtkWidget.self)) != 0) == isGraphical)
                #expect((gtk_widget_get_mapped(button) != 0) == !isGraphical)
                heights.append(shown.backend.liveSize(of: handle).height)
            }
        }
        #expect(heights.isEmpty || heights[1] > heights[0] + 100, "\(heights)")
    }

    @Test("Matrix: a picture from an address and a view without a safe area")
    func matrixPictures() async throws {
        let file = FileManager.default.temporaryDirectory.appending(path: "matrix-\(UUID().uuidString).png")
        let picture = try #require(ImageRenderer(content: blue.frame(width: 8, height: 8)).pngData)
        try picture.write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        try await showing(ZStack {
            red.ignoresSafeArea().accessibilityIdentifier("all")
            AsyncImage(url: file) { $0.resizable() } placeholder: { Color.white }.frame(width: 40, height: 40).accessibilityIdentifier("loaded")
        }) { shown in
            for _ in 0..<20 where shown.color("loaded")[2] < 250 || shown.color("loaded")[0] > 5 { await shown.rest(5) }
            #expect(shown.color("loaded") == [0, 0, 255])
            #expect(shown.place("all") == CGRect(x: 0, y: 0, width: 300, height: 300))
        }
    }

    @Test("Matrix: a view of the same matched geometry comes from the place of the one that goes")
    func matrixMatched() async throws {
        struct Tabs: View {
            @Namespace private var space
            @State private var isFirst = true
            let red = Color(red: 1, green: 0, blue: 0)
            var body: some View {
                HStack(spacing: 0) {
                    ZStack { Color.white; if isFirst { red.frame(width: 20, height: 20).matchedGeometryEffect(id: "it", in: space) } }.frame(width: 100, height: 40)
                    ZStack { Color.white; if !isFirst { red.frame(width: 40, height: 40).matchedGeometryEffect(id: "it", in: space) } }.frame(width: 100, height: 40)
                }
                .accessibilityIdentifier("tabs")
                Button("Other") { withAnimation(.linear(duration: 0.6)) { isFirst = false } }
            }
        }
        try await showing(Tabs()) { shown in
            guard let button = shown.backend.liveWidgets.first(where: { $0.value.kind == .button })?.key else { return }
            @MainActor func red(_ x: Double) -> Bool { shown.color("tabs", x / 200, 0.5) == [255, 0, 0] }
            #expect(red(50) && !red(150))
            shown.backend.emitNativeClick(for: button)
            // Seen on the way, between both.
            var passed = false
            for _ in 0..<80 where !red(150) {
                await shown.rest(1)
                if red(100) { passed = true }
            }
            await shown.rest(40)
            #expect(passed && red(150) && red(132) && !red(50))
        }
    }

    @Test("Matrix: a page with a zoom grows out of its source")
    func matrixZoom() async throws {
        struct Pages: View {
            @Namespace private var space
            @State private var path: [Int] = []
            var body: some View {
                NavigationStack(path: $path) {
                    VStack(spacing: 0) {
                        Button("Open") { withAnimation(.linear(duration: 0.6)) { path = [1] } }
                        Color.white.frame(width: 40, height: 40).matchedTransitionSource(id: "it", in: space)
                    }
                    .navigationDestination(for: Int.self) { _ in
                        Color(red: 1, green: 0, blue: 0).accessibilityIdentifier("page").navigationTransition(.zoom(sourceID: "it", in: space))
                    }
                }
                .frame(width: 200, height: 300).accessibilityIdentifier("stack")
            }
        }
        try await showing(VStack { Pages() }) { shown in
            guard let button = shown.backend.liveWidgets.first(where: { $0.value.kind == .button })?.key else { return }
            // How much of the stack is red, over its height.
            @MainActor func share() -> Int { (0..<30).filter { shown.color("stack", 0.5, (Double($0) + 0.5) / 30) == [255, 0, 0] }.count }
            shown.backend.emitNativeClick(for: button)
            var seen: [Int] = []
            for _ in 0..<100 { await shown.rest(1); seen.append(share()) }
            let whole = seen.last ?? 0
            #expect(whole >= 22, "\(seen)")
            #expect(seen.contains { $0 > 2 && $0 < whole / 2 } && seen.contains { $0 > whole / 2 && $0 < whole - 1 }, "\(seen)")
        }
    }

    @Test("Matrix: a paragraph starts at the side where its own writing does")
    func matrixWritingDirection() async throws {
        @MainActor func lines(_ id: String, _ long: String, _ short: String) -> some View {
            Text(verbatim: long + "\n" + short).font(.system(size: 20)).foregroundStyle(.black).multilineTextAlignment(strategy: .writingDirectionBased)
                .background(Color.white).accessibilityIdentifier(id)
        }
        try await showing(VStack(spacing: 10) {
            lines("arabic", "\u{627}\u{628}\u{62C}\u{62F} \u{647}\u{648}\u{632} \u{62D}\u{637}\u{64A} \u{643}\u{644}\u{645}\u{646}", "\u{628}\u{628}")
            lines("latin", "A longer line of text", "mm")
        }) { shown in
            await shown.rest(10)
            // The ink of the second line in the left and in the right third.
            @MainActor func ink(_ id: String) -> [Bool] {
                [0.0, 0.67].map { side in
                    (0..<40).contains { x in (0..<16).contains { y in
                        shown.color(id, side + Double(x) / 122, 0.52 + Double(y) / 34).first.map { $0 < 128 } == true
                    } }
                }
            }
            #expect(ink("arabic") == [false, true], "\(ink("arabic"))")
            #expect(ink("latin") == [true, false], "\(ink("latin"))")
        }
    }

    @Test("Matrix: a swipe keeps to the direction it starts in, if the app asks for that")
    func matrixAxisLock() async throws {
        for locks in [true, false] {
            try await showing(ScrollView([.horizontal, .vertical]) { red.frame(width: 3000, height: 3000) }.scrollGestureAxisLock(locks ? .directional : .disabled)) { shown in
                await shown.rest()
                guard let scroll = shown.backend.liveWidgets.first(where: { $0.value.kind == .scrollView })?.key,
                      let view = shown.backend.nativePointers[scroll] else { Issue.record("no scroll view"); return }
                @MainActor func place() -> [Double] { [0, 1].map { gtk_adjustment_get_value(tepui_scrolled_adjustment(view, $0)) } }
                tepui_axis_lock_test_swipe(view, 1, 3, 20)
                tepui_axis_lock_test_swipe(view, 0, 30, 10)
                #expect(place() == (locks ? [0, 30] : [33, 30]), "down")
                tepui_axis_lock_test_swipe(view, 1, 20, 3)
                tepui_axis_lock_test_swipe(view, 0, 10, 30)
                #expect(place() == (locks ? [30, 30] : [63, 63]), "across")
                // The app itself scrolls where it likes once the swipe is over.
                try? await Task.sleep(for: .milliseconds(250))
                gtk_adjustment_set_value(tepui_scrolled_adjustment(view, 1), 500)
                #expect(place()[1] == 500)
            }
        }
    }

    /// As wide as its views beside each other; `.infinity` for one that takes all there is.
    private struct Beside: Layout {
        var isGreedy = false
        /// Gives its views the sizes that they said they want.
        var isExact = false
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
            let own = sizes.map(\.width).reduce(0, +)
            return CGSize(width: isGreedy ? proposal.width ?? own : own, height: sizes.map(\.height).max() ?? 0)
        }
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            var x = bounds.minX
            for view in subviews {
                view.place(at: CGPoint(x: x, y: bounds.minY), proposal: isExact ? ProposedViewSize(view.sizeThatFits(.unspecified)) : .unspecified)
                x += view.sizeThatFits(.unspecified).width
            }
        }
    }

    @Test("Matrix: a layout of the app takes the width of its answer in a row")
    func matrixLayoutInRow() async throws {
        final class Model: TepCore.ObservableObject { @TepCore.Published var text = "one" }
        struct Screen: View {
            @TepCore.ObservedObject var model: Model
            var body: some View {
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        Beside { Color.red.frame(width: 30, height: 20); Color.green.frame(width: 40, height: 20) }
                        Color.blue.frame(height: 20).accessibilityIdentifier("rest")
                    }
                    HStack(spacing: 0) {
                        Beside { Text(verbatim: model.text); Color.green.frame(width: 40, height: 20) }
                        Color.blue.frame(height: 20).accessibilityIdentifier("after text")
                    }
                    HStack(spacing: 0) {
                        Beside(isExact: true) { Text(verbatim: model.text); Color.green.frame(width: 40, height: 20) }
                        Color.blue.frame(height: 20).accessibilityIdentifier("after exact")
                    }
                    HStack(spacing: 0) {
                        Text(verbatim: model.text).fixedSize()
                        Color.green.frame(width: 40, height: 20)
                        Color.blue.frame(height: 20).accessibilityIdentifier("wanted")
                    }
                    HStack(spacing: 0) {
                        Beside(isGreedy: true) { Color.red.frame(width: 30, height: 20) }
                        Color.blue.frame(height: 20).accessibilityIdentifier("half")
                    }
                }
            }
        }
        let model = Model()
        try await showing(Screen(model: model)) { shown in
            @MainActor func start(_ id: String) -> Double {
                guard let view = shown.backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == id }) else { return -1 }
                return Double(shown.backend.livePlace(of: view.key).minX)
            }
            await shown.rest(30)
            #expect(abs(start("rest") - 70) <= 1, "\(start("rest"))")
            for text in ["one", "a much longer text", "short", "two words"] {
                model.text = text
                await shown.rest(30)
                for id in ["after text", "after exact"] {
                    #expect(abs(start(id) - start("wanted")) <= 1, "\(id), \(text): \(start(id)) \(start("wanted"))")
                }
            }
            #expect(start("half") > 100, "\(start("half"))")
        }
    }

    @Test("Matrix: a long LazyHStack builds more of its views as it is scrolled, and has room for all")
    func matrixLazyRow() async throws {
        final class Log { var built: Set<Int> = [] }
        let log = Log()
        try await showing(ScrollView(.horizontal) {
            LazyHStack(spacing: 8) { ForEach(0..<500) { i in red.frame(width: 30, height: 20).onAppear { log.built.insert(i) } } }
        }.accessibilityIdentifier("scroll")) { shown in
            await shown.rest()
            #expect(log.built == Set(0..<40))
            guard let scroll = shown.backend.liveWidgets.first(where: { $0.value.kind == .scrollView })?.key,
                  let view = shown.backend.nativePointers[scroll] else { Issue.record("no scroll view"); return }
            let across = gtk_scrolled_window_get_hadjustment(OpaquePointer(view))
            #expect(gtk_adjustment_get_upper(across) == 500 * 38 - 8, "\(gtk_adjustment_get_upper(across))")
            gtk_adjustment_set_value(across, 1400)
            await shown.rest()
            #expect((50..<100).contains(log.built.count), "\(log.built.count)")
            // Also where nothing was built yet.
            gtk_adjustment_set_value(across, 9000)
            await shown.rest()
            #expect(log.built.contains(9300 / 38) && log.built.count < 400, "\(log.built.count)")
            #expect(gtk_adjustment_get_value(across) == 9000 && gtk_adjustment_get_upper(across) == 500 * 38 - 8)
        }
    }

    @Test("Matrix: colors, shadows, effects and moves are drawn")
    func matrixPixels() async throws {
        func swatch(_ view: some View, _ name: String) -> some View {
            // In a stack, as the name would be of a widget inside.
            ZStack { view.frame(width: 60, height: 40).background(Color.white) }.accessibilityIdentifier(name)
        }
        let small = red.frame(width: 20, height: 20)
        try await showing(VStack(spacing: 0) {
            HStack(spacing: 0) {
                swatch(red.opacity(0.5), "half")
                swatch(red.border(blue, width: 5), "border")
                swatch(RadialGradient(colors: [red, blue], center: .center, startRadius: 0, endRadius: 20), "radial")
                swatch(small.shadow(color: .black, radius: 2, x: 0, y: 14), "shadow")
            }
            HStack(spacing: 0) {
                swatch(small.offset(x: 20), "offset")
                swatch(small.scaleEffect(1.8), "scale")
                swatch(red.frame(width: 40, height: 10).rotationEffect(.degrees(90)), "turned")
                swatch(HStack(spacing: 0) { red; blue }.blur(radius: 6), "blur")
            }
            HStack(spacing: 0) {
                swatch(ZStack { Color(red: 0, green: 1, blue: 1); Color(red: 1, green: 0, blue: 1).blendMode(.multiply) }, "blend")
                swatch(red.mask(Circle()), "mask")
                swatch(Rectangle().fill(.tint).tint(blue), "tint")
                swatch(ZStack { HStack(spacing: 0) { red; blue }; Rectangle().fill(.ultraThinMaterial) }, "material")
            }
            HStack(spacing: 0) {
                swatch(Circle().fill(red).background(blue), "behind")
                swatch(small.opacity(0.5).background(blue), "clear")
                swatch(Button("") {}.buttonStyle(.borderedProminent).tint(blue), "prominent")
                swatch(ZStack { red; Color.clear.glassEffect() }, "glass")
            }
        }) { shown in
            @MainActor func color(_ name: String, _ x: Double = 0.5, _ y: Double = 0.5) -> [Int] { shown.color(name, x, y) }
            func near(_ color: [Int], _ other: [Int], by: Int = 12) -> Bool { color.count == 3 && zip(color, other).allSatisfy { abs($0 - $1) <= by } }
            #expect(near(color("half"), [255, 128, 128]), "\(color("half"))")
            #expect(near(color("border", 0.04), [0, 0, 255]) && near(color("border"), [255, 0, 0]))
            // Blue comes in fast: a twentieth of the way from red it is at 45.
            #expect(near(color("radial"), [255, 0, 0], by: 50) && near(color("radial", 0.03, 0.05), [0, 0, 255]))
            #expect(color("shadow", 0.5, 0.9)[0] < 150 && near(color("shadow", 0.05, 0.9), [255, 255, 255]), "\(color("shadow", 0.5, 0.9))")
            #expect(near(color("offset", 0.8), [255, 0, 0]) && near(color("offset", 0.4), [255, 255, 255]))
            #expect(near(color("scale", 0.25), [255, 0, 0]) && near(color("scale", 0.1), [255, 255, 255]))
            #expect(near(color("turned", 0.5, 0.1), [255, 0, 0]) && near(color("turned", 0.25), [255, 255, 255]))
            #expect(color("blur").count == 3 && (60...200).contains(color("blur")[0]) && (60...200).contains(color("blur")[2]), "\(color("blur"))")
            #expect(near(color("blend"), [0, 0, 255]), "\(color("blend"))")
            #expect(near(color("mask"), [255, 0, 0]) && near(color("mask", 0.1), [255, 255, 255]))
            #expect(near(color("tint"), [0, 0, 255]), "\(color("tint"))")
            // A circle 40 wide, in the middle of 60.
            #expect(near(color("behind", 0.5), [255, 0, 0]) && near(color("behind", 0.1), [0, 0, 255]), "\(color("behind", 0.1))")
            // What is behind a view with an opacity keeps its own.
            #expect(near(color("clear"), [128, 0, 128]), "\(color("clear"))")
            #expect(near(color("prominent"), [0, 0, 255]), "\(color("prominent"))")
            #expect(color("glass")[1] > 40 && near(color("glass", 0.02, 0.03), [255, 0, 0]), "\(color("glass")) \(color("glass", 0.02, 0.03))")
            // A material lets something of what is behind it through, but not its colors as they are.
            let (left, right) = (color("material", 0.1), color("material", 0.9))
            #expect(left != right && !near(left, [255, 0, 0], by: 60) && !near(right, [0, 0, 255], by: 60), "\(left) \(right)")
        }
    }

    @Test("The line of stroke is half outside of the shape, and that of strokeBorder inside")
    func liveStrokePlaces() async throws {
        let red = Color(red: 1, green: 0, blue: 0), white = Color(red: 1, green: 1, blue: 1), gray = Color(red: 0.5, green: 0.5, blue: 0.5)
        try await showing(VStack(spacing: 0) {
            VStack { Rectangle().stroke(red, lineWidth: 10).frame(width: 40, height: 40) }.padding(20).background(white).accessibilityIdentifier("stroke")
            VStack { Circle().stroke(red, lineWidth: 10).frame(width: 40, height: 40) }.padding(20).background(white).accessibilityIdentifier("ring")
            VStack { Rectangle().strokeBorder(red, lineWidth: 10).frame(width: 40, height: 40) }.padding(20).background(gray).accessibilityIdentifier("border")
        }) { shown in
            // Just outside of the shape, just inside, and past the line, of a view 80 wide with the shape's edge at 20.
            @MainActor func colors(_ name: String) -> [[Int]] { [17, 23, 27].map { shown.color(name, $0 / 80, 0.5) } }
            #expect(colors("stroke") == [[255, 0, 0], [255, 0, 0], [255, 255, 255]], "\(colors("stroke"))")
            #expect(colors("ring") == [[255, 0, 0], [255, 0, 0], [255, 255, 255]], "\(colors("ring"))")
            let border = colors("border")
            #expect(border[1] == [255, 0, 0] && border[2] == [255, 0, 0] && border[0] != [255, 0, 0], "\(border)")
        }
    }
}
#endif
