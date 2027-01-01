#if os(Linux) && canImport(CGTK4Adwaita)
import CGTK4Adwaita
import Foundation
import Testing
@testable import TepCore
@testable import TepGTK

private enum Mark: AlignmentID { static func defaultValue(in context: ViewDimensions) -> CGFloat { context.width * 0.75 } }
private enum Middle: AlignmentID { static func defaultValue(in context: ViewDimensions) -> CGFloat { context.height * 0.5 } }
private extension HorizontalAlignment { static let mark = HorizontalAlignment(Mark.self) }
private extension Alignment { static let marks = Alignment(horizontal: .mark, vertical: VerticalAlignment(Middle.self)) }

private struct AlignmentCases: View {
    private let red = Color(red: 1, green: 0, blue: 0), green = Color(red: 0, green: 1, blue: 0), blue = Color(red: 0, green: 0, blue: 1)
    var body: some View {
        VStack(spacing: 40) {
            red.frame(width: 40, height: 40).frame(width: 200, height: 60, alignment: .marks).background(blue).named("frame")
            red.frame(width: 100, height: 60).overlay(alignment: .marks) { green.frame(width: 20, height: 20) }.named("overlay")
            red.frame(width: 40, height: 40).background(alignment: .marks) { green.frame(width: 80, height: 20) }
                .frame(width: 160, height: 60).background(blue).named("behind")
            AnyLayout(VStackLayout(alignment: .mark, spacing: 0)).callAsFunction {
                red.frame(width: 40, height: 30)
                green.frame(width: 80, height: 30)
            }
            .background(blue).named("layout")
        }
    }
}

private struct LayoutCases: View {
    private let red = Color(red: 1, green: 0, blue: 0), green = Color(red: 0, green: 1, blue: 0), blue = Color(red: 0, green: 0, blue: 1)

    var body: some View {
        VStack(spacing: 4) {
            VStack(spacing: 0) { red }.padding(.leading, 30).frame(width: 150, height: 40).background(blue).named("padding")
            VStack(alignment: .leading, spacing: 0) { red.frame(width: 40, height: 20); green.frame(width: 80, height: 20) }
                .frame(width: 200, height: 40).background(blue).named("stack")
            HStack(spacing: 0) {
                Text("Several long words that give way").background(red)
                Text("These stay whole").fixedSize(horizontal: true, vertical: false).background(green)
            }
            .frame(width: 180).background(blue).named("fixed")
            red.aspectRatio(1, contentMode: .fit).overlay(alignment: .leading) { GeometryReader { _ in green }.frame(width: 10) }
                .frame(width: 80, height: 160).background(blue).named("meter")
            red.frame(width: 40, height: 20).overlay { green.frame(width: 60, height: 60) }
                .frame(width: 100, height: 100).background(blue).named("larger")
            red.frame(width: 80, height: 60).overlay { Text("Several words here") }.named("words")
        }
    }
}

/// The page `layoutheights` of the demo (`layout.heights`).
private struct HeightCases: View {
    var isLow: Bool

    private func square(_ number: Int) -> some View {
        SquareOverRow {
            VStack(spacing: 0) {
                Text(verbatim: "Name").accessibilityIdentifier("name\(number)")
                Color.purple.aspectRatio(1, contentMode: .fit).named("square\(number)")
            }
            Text(verbatim: "Buttons").accessibilityIdentifier("buttons\(number)")
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(spacing: 0) {
                Text(verbatim: "Above").accessibilityIdentifier("above")
                FillOverRow { Color.orange.named("fill"); Text(verbatim: "Row").accessibilityIdentifier("row") }
            }
            .frame(width: 100, height: isLow ? 200 : 300)
            ScrollView {
                FillOverRow { Color.orange.named("scrolled"); Text(verbatim: "Row") }
            }
            .frame(width: 100, height: 200)
            VStack(spacing: 0) {
                Text(verbatim: "Over").accessibilityIdentifier("over")
                AtMost(share: 0.75) {
                    ScrollView { VStack(spacing: 0) { ForEach(0..<8, id: \.self) { Text(verbatim: "Line \($0)") } } }.named("lines")
                }
                Text(verbatim: "Under").accessibilityIdentifier("under")
            }
            .frame(width: 100, height: isLow ? 120 : 300, alignment: .top)
            square(1).frame(width: 130, height: isLow ? 120 : 300)
            VStack(spacing: 0) { Text(verbatim: "Title"); square(2) }.frame(width: 130, height: isLow ? 120 : 300)
        }
    }
}

private extension View {
    func named(_ name: String) -> some View { VStack(spacing: 0) { self }.accessibilityIdentifier(name) }
}

/// The page `fitsheight` of the demo (`layout.fits-height`), and a stack and a page that scrolls.
private struct FitsCases: View {
    var isLow: Bool

    private func fits(_ name: String) -> some View {
        ViewThatFits(in: .vertical) {
            Text(verbatim: "\(name) tall").frame(width: 100, height: 300)
            Text(verbatim: "\(name) low").frame(width: 100, height: 100).accessibilityIdentifier("\(name) low")
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Color.gray.frame(width: 120, height: isLow ? 200 : 400).overlay { fits("over") }
            Color.gray.frame(width: 120, height: 60).overlay { fits("small") }.named("small box")
            VStack(spacing: 0) { Text(verbatim: "row"); fits("stack") }.frame(width: 120, height: isLow ? 305 : 330)
            ScrollView { fits("page") }.frame(width: 120, height: 150)
        }
    }
}

extension GTK4LiveBackendTests {
    @Test("Segments that are only a picture show it, and are called by its accessibility label")
    func livePictureSegments() throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Picker("Layout", selection: .constant(0)) {
            Image(systemName: "star").tag(0).accessibilityLabel("Best")
            Text("All").tag(1)
        }
        .pickerStyle(.segmented))
        defer { reconciler.unmount() }
        let picker = try #require(backend.currentRoot.flatMap { backend.liveNativePointer(for: $0) })
        var buttons: [UnsafeMutablePointer<GtkWidget>] = []
        @MainActor func collect(_ widget: UnsafeMutablePointer<GtkWidget>) {
            if g_type_check_instance_is_a(UnsafeMutableRawPointer(widget).assumingMemoryBound(to: GTypeInstance.self), gtk_toggle_button_get_type()) != 0 {
                buttons.append(widget)
            }
            var child = gtk_widget_get_first_child(widget)
            while let next = child {
                collect(next)
                child = gtk_widget_get_next_sibling(next)
            }
        }
        collect(picker)
        let shown = buttons.map { button in
            button.withMemoryRebound(to: GtkButton.self, capacity: 1) { button in
                [gtk_button_get_icon_name(button), gtk_button_get_label(button)].map { $0.map { String(cString: $0) } }
            }
        }
        #expect(shown.count == 2 && shown.first?[0] == GTK4AdwaitaBackend.freedesktopIconName(for: "star") && shown.first?[1] == nil)
        #expect(shown.last == [nil, "All"])
        #expect(buttons.first.flatMap { gtk_widget_get_tooltip_text($0) }.map { String(cString: $0) } == "Best")
    }

    @Test("Frames, padding, fixed sizes and overlays: the layout cases of docs/conformance/layout.md")
    func liveLayoutCases() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(LayoutCases())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 300, height: 600) {
            for _ in 0..<15 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            @MainActor func colors(_ name: String, _ places: (Double, Double)...) -> String {
                guard let handle = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == name })?.key else { return "none" }
                return places.map { place in
                    switch backend.liveColor(of: handle, x: place.0, y: place.1) {
                    case 0xFF0000: "red"
                    case 0x00FF00: "green"
                    case 0x0000FF: "blue"
                    case let other: String(other ?? -1, radix: 16)
                    }
                }.joined(separator: " ")
            }
            @MainActor func size(_ text: String) -> CGSize {
                backend.liveWidgets.first { $0.value.properties.text == text }.flatMap { backend.liveSize(of: $0.key) } ?? .zero
            }
            for (name, width, height) in [("padding", 150.0, 40.0), ("stack", 200, 40), ("meter", 80, 160), ("larger", 100, 100), ("words", 80, 60)] {
                let handle = try? #require(backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }).key
                #expect(handle.flatMap { backend.liveSize(of: $0) } == CGSize(width: width, height: height), "\(name)")
            }
            #expect(colors("padding", (0.1, 0.5), (0.25, 0.5), (0.97, 0.5)) == "blue red red")
            #expect(colors("stack", (0.2, 0.25), (0.4, 0.25), (0.6, 0.25), (0.6, 0.75), (0.8, 0.75)) == "blue red blue green blue")
            #expect(size("These stay whole").height < size("Several long words that give way").height)
            #expect(colors("fixed", (0.99, 0.42), (0.99, 0.1), (0.35, 0.97)) == "green blue red")
            #expect(colors("meter", (0.05, 0.2), (0.05, 0.3), (0.05, 0.7), (0.05, 0.8), (0.5, 0.5)) == "blue green green blue red")
            #expect(colors("larger", (0.1, 0.5), (0.25, 0.25), (0.75, 0.75), (0.9, 0.5)) == "blue green green blue")
            #expect(size("Several words here").width <= 80 && size("Several words here").height > 25)
        }
    }

    @Test("A layout hears the height it is offered, and its views have the heights it gives them")
    func layoutHeights() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(HeightCases(isLow: false))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 640, height: 500) {
            @MainActor func place(_ name: String) -> CGRect {
                backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }.map { backend.livePlace(of: $0.key) } ?? .null
            }
            @MainActor func settle() async {
                for _ in 0..<40 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(17))
                }
            }
            for isLow in [false, true, false] {
                reconciler.update(HeightCases(isLow: isLow))
                await settle()
                let (above, fill, row) = (place("above"), place("fill"), place("row"))
                #expect(abs(row.maxY - above.minY - (isLow ? 200 : 300)) < 2, "\(isLow) \(above) \(fill) \(row)")
                #expect(abs(fill.minY - above.maxY) < 2 && abs(fill.maxY - row.minY) < 2, "\(isLow) \(above) \(fill) \(row)")
                #expect(abs(place("scrolled").height - 40) < 2, "\(place("scrolled"))")
                let (over, lines, under) = (place("over"), place("lines"), place("under"))
                let texts = over.height + under.height
                let high = isLow ? (120 - texts) * 0.75 : min(8 * over.height, (300 - texts) * 0.75)
                #expect(abs(lines.height - high) < 2 && abs(under.minY - lines.maxY) < 2, "\(isLow) \(high) \(over) \(lines) \(under)")
                for number in [1, 2] {
                    let (name, square, buttons) = (place("name\(number)"), place("square\(number)"), place("buttons\(number)"))
                    let side = min(130, (isLow ? 120 : 300) - name.height - buttons.height - (number == 2 ? name.height : 0))
                    #expect(abs(square.height - side) < 2.5 && abs(square.minY - name.maxY) < 2, "\(isLow) \(number) \(side) \(name) \(square) \(buttons)")
                    #expect(abs(buttons.minY - square.maxY) < 2.5, "\(isLow) \(number) \(name) \(square) \(buttons)")
                }
            }
            // Nothing goes on moving.
            let evaluations = reconciler.evaluationCount
            await settle()
            #expect(reconciler.evaluationCount == evaluations)
        }
    }

    @Test("ViewThatFits compares heights with the room it has")
    func fitsHeight() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(FitsCases(isLow: false))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 640, height: 700) {
            for isLow in [false, true, false] {
                reconciler.update(FitsCases(isLow: isLow))
                for _ in 0..<30 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(17))
                }
                let shown = backend.liveWidgets.values.compactMap { $0.properties.text }.sorted()
                #expect(shown == (isLow ? ["over low", "page tall", "row", "small low", "stack low"] : ["over tall", "page tall", "row", "small low", "stack tall"]))
                @MainActor func place(_ name: String) -> CGRect {
                    backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }.map { backend.livePlace(of: $0.key) } ?? .null
                }
                // One that fits nowhere reaches past its box evenly.
                let (box, view) = (place("small box"), place("small low"))
                #expect(abs(view.height - 100) < 1 && abs(view.midY - box.midY) < 1, "\(box) \(view)")
            }
        }
    }

    @Test("Alignments of an app place views in frames, overlays, backgrounds and layouts")
    func liveAlignmentCases() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(AlignmentCases())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 300, height: 600) {
            for _ in 0..<15 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            @MainActor func colors(_ name: String, _ places: (Double, Double)...) -> String {
                guard let handle = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == name })?.key else { return "none" }
                return places.map { place in
                    switch backend.liveColor(of: handle, x: place.0, y: place.1) {
                    case 0xFF0000: "red"
                    case 0x00FF00: "green"
                    case 0x0000FF: "blue"
                    case let other: String(other ?? -1, radix: 16)
                    }
                }.joined(separator: " ")
            }
            #expect(colors("frame", (0.55, 0.5), (0.65, 0.5), (0.75, 0.5), (0.85, 0.5)) == "blue red red blue")
            #expect(colors("overlay", (0.5, 0.5), (0.7, 0.5), (0.9, 0.5), (0.7, 0.2)) == "red green red red")
            #expect(colors("behind", (0.1, 0.5), (0.25, 0.5), (0.5, 0.5), (0.66, 0.5), (0.75, 0.5)) == "blue green red green blue")
            #expect(colors("layout", (0.2, 0.25), (0.5, 0.25), (0.95, 0.25), (0.1, 0.75)) == "blue red blue green")
        }
    }

    @Test("A canvas measures texts as it draws them, and a renderer's characters are where the text is")
    func liveTextRenderer() async throws {
        struct EachCharacter: TextRenderer {
            struct Faint: TextAttribute {}
            func draw(layout: Text.Layout, in ctx: inout GraphicsContext) {
                for line in layout {
                    for run in line {
                        for slice in run {
                            var one = ctx
                            if run[Faint.self] != nil { one.opacity = 0.5 }
                            one.draw(slice)
                        }
                    }
                }
            }
        }
        struct Shown: View {
            private let red = Color(red: 1, green: 0, blue: 0), green = Color(red: 0, green: 1, blue: 0), blue = Color(red: 0, green: 0, blue: 1)
            var body: some View {
                VStack(spacing: 20) {
                    (Text(verbatim: "██").foregroundColor(red) + Text(verbatim: "██").foregroundColor(green)).font(.system(size: 40))
                        .textRenderer(EachCharacter()).background(blue).named("characters")
                    (Text(verbatim: "██").foregroundColor(red) + Text(verbatim: "██").foregroundColor(red).customAttribute(EachCharacter.Faint()))
                        .font(.system(size: 40)).textRenderer(EachCharacter()).background(Color.white).named("faint")
                    Canvas { context, size in
                        let text = context.resolve(Text(verbatim: "███").font(.system(size: 30)).foregroundColor(red))
                        let measured = text.measure(in: size)
                        context.fill(Path(CGRect(x: 0, y: 0, width: measured.width, height: size.height)), with: .color(green))
                        context.draw(text, at: CGPoint(x: 0, y: size.height / 2), anchor: .leading)
                    }
                    .frame(width: 200, height: 100).background(blue).named("measured")
                }
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let long = CanvasText(runs: [.init(text: "one twö three", size: 20), .init(text: " 👋🏽 four", size: 30)])
        let wide = try #require(backend.layout(long))
        #expect(wide.lines.count == 1)
        #expect(wide.lines[0].characters == 0..<20)
        #expect(zip(wide.lines[0].edges, wide.lines[0].edges.dropFirst()).allSatisfy { $0 < $1 })
        #expect(abs((wide.lines[0].edges.last ?? 0) - wide.width) < 0.5)
        var narrow = long
        narrow.width = wide.width / 2
        let broken = try #require(backend.layout(narrow))
        #expect(broken.lines.count >= 2)
        #expect(broken.lines.allSatisfy { $0.width <= wide.width / 2 + 0.5 })
        #expect(broken.lines.last?.characters.upperBound == 20)
        narrow.lineLimit = 1
        #expect(backend.layout(narrow)?.isTruncated == true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Shown())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 400, height: 400) {
            for _ in 0..<15 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            @MainActor func colors(_ name: String, _ places: (Double, Double)...) -> [Int] {
                guard let handle = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == name })?.key else { return [] }
                return places.map { backend.liveColor(of: handle, x: $0.0, y: $0.1) ?? -1 }
            }
            #expect(colors("characters", (0.1, 0.5), (0.45, 0.5), (0.55, 0.5), (0.95, 0.5)) == [0xFF0000, 0xFF0000, 0x00FF00, 0x00FF00])
            let faint = colors("faint", (0.2, 0.5), (0.8, 0.5))
            #expect(faint.first == 0xFF0000)
            #expect(faint.last.map { $0 >> 16 == 0xFF && (0x70...0x90).contains($0 & 0xFF) } == true, "\(faint)")
            // The text covers all of the width that was measured.
            let row = (0..<200).map { colors("measured", ((Double($0) + 0.5) / 200, 0.5))[0] }, above = (0..<200).map { colors("measured", ((Double($0) + 0.5) / 200, 0.02))[0] }
            let drawn = row.lastIndex(of: 0xFF0000) ?? 0, measured = above.lastIndex(of: 0x00FF00) ?? -9
            #expect(abs(drawn - measured) <= 1, "\(drawn) \(measured)")
        }
    }

    @Test("A canvas blurs, casts shadows, mixes colors and cuts out as Apple's does")
    func liveCanvasLayers() async throws {
        typealias Draw = @MainActor (inout GraphicsContext) -> Void
        let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1)
        let half = Path(CGRect(x: 0, y: 0, width: 50, height: 100)), box = Path(CGRect(x: 30, y: 30, width: 40, height: 40))
        // The numbers were read from Apple's canvas, in front of white.
        let cases: [(name: String, draw: Draw, expected: [(Double, Double, Int)])] = [
            ("blur", { $0.addFilter(.blur(radius: 10)); $0.fill(half, with: .color(blue)) },
             [(40.5, 50, 0x2929FF), (45.5, 50, 0x5252FF), (60.5, 50, 0xDEDEFF), (90, 50, 0xFFFFFF)]),
            ("shadow", { $0.addFilter(.shadow(color: red, radius: 0, x: 10, y: 10)); $0.fill(box, with: .color(blue)) },
             [(50, 50, 0x0000FF), (75, 75, 0xFF0000), (25, 25, 0xFFFFFF)]),
            ("above", { $0.addFilter(.shadow(color: red, radius: 0, x: 10, y: 10, options: .shadowAbove)); $0.fill(box, with: .color(blue)) },
             [(50, 50, 0xFF0000), (35, 35, 0x0000FF)]),
            ("around", { $0.addFilter(.shadow(color: red, radius: 0, x: 10, y: 10, options: .invertsAlpha)); $0.fill(box, with: .color(blue)) },
             [(25, 25, 0xFF0000), (50, 50, 0x0000FF), (75, 75, 0xFFFFFF)]),
            ("threshold", {
                $0.addFilter(.alphaThreshold(min: 0.5, color: red))
                $0.addFilter(.blur(radius: 10))
                $0.fill(half, with: .color(blue))
            }, [(45, 50, 0xFF0000), (55, 50, 0xFFFFFF)]),
            ("contrast", {
                $0.addFilter(.contrast(3))
                $0.addFilter(.brightness(0.3))
                $0.fill(box, with: .color(Color(red: 0.2, green: 0.4, blue: 0.6)))
            }, [(50, 50, 0x80FFFF)]),
            ("multiply", {
                $0.fill(half, with: .color(Color(red: 1, green: 1, blue: 0)))
                $0.blendMode = .multiply
                $0.fill(box, with: .color(Color(red: 0.5, green: 0.5, blue: 1)))
            }, [(40, 50, 0x808000), (60, 50, 0x8080FF), (10, 50, 0xFFFF00)]),
            ("layer", {
                $0.opacity = 0.5
                $0.drawLayer { layer in
                    layer.fill(half, with: .color(blue))
                    layer.fill(box, with: .color(red))
                }
            }, [(40, 50, 0xFF8080), (10, 50, 0x8080FF)]),
            ("mask", {
                $0.clipToLayer(opacity: 0.5) { $0.fill(box, with: .color(red)) }
                $0.fill(half, with: .color(blue))
            }, [(40, 50, 0x8080FF), (10, 50, 0xFFFFFF), (60, 50, 0xFFFFFF)]),
            ("inverse", {
                $0.clip(to: Path(ellipseIn: CGRect(x: 30, y: 30, width: 40, height: 40)), options: .inverse)
                $0.fill(Path(CGRect(x: 0, y: 0, width: 100, height: 100)), with: .color(blue))
            }, [(50, 50, 0xFFFFFF), (32, 32, 0x0000FF)]),
            ("turned", {
                $0.translateBy(x: 50, y: 50)
                $0.rotate(by: .degrees(90))
                $0.addFilter(.shadow(color: red, radius: 0, x: 20, y: 0))
                $0.fill(Path(CGRect(x: -10, y: -10, width: 20, height: 20)), with: .color(blue))
            }, [(50, 50, 0x0000FF), (50, 75, 0xFF0000), (75, 50, 0xFFFFFF)]),
        ]
        struct Shown: View {
            let cases: [(name: String, draw: Draw)]
            var body: some View {
                VStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(cases.indices.filter { $0 / 3 == row }, id: \.self) { index in
                                Canvas { context, _ in cases[index].draw(&context) }
                                    .frame(width: 100, height: 100).background(Color(red: 1, green: 1, blue: 1)).named(cases[index].name)
                            }
                        }
                    }
                }
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Shown(cases: cases.map { ($0.name, $0.draw) }))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 400, height: 460) {
            for _ in 0..<15 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            for (name, _, expected) in cases {
                guard let handle = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == name })?.key else {
                    Issue.record("no \(name)")
                    continue
                }
                for (x, y, color) in expected {
                    let found = backend.liveColor(of: handle, x: x / 100, y: y / 100) ?? 0
                    let isNear = [16, 8, 0].allSatisfy { shift in abs((found >> shift) & 255 - (color >> shift) & 255) <= 8 }
                    #expect(isNear, "\(name) at \(x), \(y): \(String(found, radix: 16)), not \(String(color, radix: 16))")
                }
            }
        }
    }

    @Test("A style has shadows around it and inside, and a color a soft gradient")
    func liveStyleEffects() async throws {
        let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1), black = Color(red: 0, green: 0, blue: 0)
        let cases: [(name: String, style: AnyShapeStyle, side: CGFloat, expected: [(Double, Double, Int)])] = [
            ("drop", blue.shadow(.drop(color: red, radius: 0, x: 10, y: 10)), 40, [(50, 50, 0x0000FF), (75, 75, 0xFF0000), (25, 25, 0xFFFFFF)]),
            ("clear", blue.opacity(0.5).shadow(.drop(color: red, radius: 0, x: 10, y: 10)), 40, [(50, 50, 0x8080FF), (75, 75, 0xFF8080)]),
            ("soft", blue.shadow(.drop(color: black, radius: 10)), 40, [(50, 50, 0x0000FF), (72.5, 50, 0x9F9F9F), (80.5, 50, 0xDCDCDC)]),
            ("inner", blue.shadow(.inner(color: red, radius: 0, x: 10, y: 10)), 40,
             [(35, 50, 0xFF0000), (50, 35, 0xFF0000), (60, 60, 0x0000FF), (75, 75, 0xFFFFFF)]),
            ("two", AnyShapeStyle(blue.shadow(.drop(color: red, radius: 0, x: 10)).shadow(.drop(color: black, radius: 0, y: 10))), 40,
             [(50, 50, 0x0000FF), (75, 50, 0xFF0000), (50, 75, 0x000000), (75, 75, 0xFFFFFF)]),
            ("gradient", AnyShapeStyle(black.gradient), 100, [(50, 0.5, 0x333333), (50, 40, 0x161616), (50, 80, 0x000000)]),
            ("light", AnyShapeStyle(Color(red: 0.8, green: 0.8, blue: 0.8).gradient), 100, [(50, 10, 0xCCCCCC), (50, 98, 0xB7B7B7)]),
        ]
        struct Shown: View {
            let cases: [(name: String, style: AnyShapeStyle, side: CGFloat)]
            var body: some View {
                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(cases.indices.filter { $0 / 3 == row }, id: \.self) { index in
                                ZStack {
                                    Color(red: 1, green: 1, blue: 1)
                                    Rectangle().fill(cases[index].style).frame(width: cases[index].side, height: cases[index].side)
                                }
                                .frame(width: 100, height: 100).named(cases[index].name)
                            }
                        }
                    }
                }
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Shown(cases: cases.map { ($0.name, $0.style, $0.side) }))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 400, height: 360) {
            for _ in 0..<15 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            for (name, _, _, expected) in cases {
                guard let handle = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == name })?.key else {
                    Issue.record("no \(name)")
                    continue
                }
                for (x, y, color) in expected {
                    let found = backend.liveColor(of: handle, x: x / 100, y: y / 100) ?? 0
                    let isNear = [16, 8, 0].allSatisfy { shift in abs((found >> shift) & 255 - (color >> shift) & 255) <= 8 }
                    #expect(isNear, "\(name) at \(x), \(y): \(String(found, radix: 16)), not \(String(color, radix: 16))")
                }
            }
        }
    }

    @Test("An editor shows the attributes of its text, also of what is typed")
    func liveRichText() async throws {
        final class Page: ObservableObject {
            @Published var text = AttributedString("██")
            @Published var selection = AttributedTextSelection()
        }
        struct Editor: View {
            @ObservedObject var page: Page
            var body: some View { TextEditor(text: $page.text, selection: $page.selection).frame(width: 400, height: 120).named("editor") }
        }
        let page = Page()
        page.text.foregroundColor = Color(red: 1, green: 0, blue: 0)
        page.text.font = .system(size: 80)
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Editor(page: page))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 420, height: 200) {
            @MainActor func shows(_ expected: [String]) async -> Bool {
                for _ in 0..<200 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    if colors() == expected { return true }
                    try? await Task.sleep(for: .milliseconds(17))
                }
                return false
            }
            /// The colors from left to right, each once.
            @MainActor func colors() -> [String] {
                guard let handle = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == "editor" })?.key else { return [] }
                let row = (0..<200).compactMap { backend.liveColor(of: handle, x: (Double($0) + 0.5) / 200, y: 0.45) }
                return row.reduce(into: [String]()) { names, color in
                    // In a window that isn't in front, the desktop dims text.
                    let name = [0xFF0000, 0xFF7F7F].contains(color) ? "red" : [0x00FF00, 0x7FFF7F].contains(color) ? "green" : nil
                    if let name, names.last != name { names.append(name) }
                }
            }
            #expect(await shows(["red"]), "\(colors())")
            guard let editor = backend.liveWidgets.first(where: { $0.value.kind == .textEditor })?.key else { Issue.record("no editor"); return }
            page.selection = AttributedTextSelection(insertionPoint: page.text.endIndex)
            page.text.transformAttributes(in: &page.selection) { $0.foregroundColor = Color(red: 0, green: 1, blue: 0) }
            backend.liveTypeText("█", into: editor)
            #expect(await shows(["red", "green"]), "\(colors())")
            #expect(String(page.text.characters) == "███")
            #expect(page.text.runs.count == 2)
        }
    }

    @Test("The find bar brings a match into view and marks the others")
    func liveFinding() async throws {
        final class Page: ObservableObject {
            @Published var text = "needle" + String(repeating: "\nhay", count: 60) + "\nneedle needle"
            @Published var isFinding = false
        }
        struct Root: View {
            @ObservedObject var page: Page
            var body: some View { TextEditor(text: $page.text).named("editor").findNavigator(isPresented: $page.isFinding).frame(width: 500, height: 220) }
        }
        let page = Page()
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Root(page: page))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 520, height: 260) {
            @MainActor func becomes(_ isSo: () -> Bool) async -> Bool {
                for _ in 0..<200 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    if isSo() { return true }
                    try? await Task.sleep(for: .milliseconds(17))
                }
                return false
            }
            @MainActor func handle(_ isIt: (WidgetDescriptor) -> Bool) -> WidgetHandle? { backend.liveWidgets.first { isIt($0.value) }?.key }
            /// How many yellow places a grid over the editor finds.
            @MainActor func yellow() -> Int {
                guard let editor = handle({ $0.properties.accessibilityIdentifier == "editor" }) else { return 0 }
                return (0..<40).reduce(0) { count, y in
                    count + (0..<50).filter { x in
                        // A window that isn't in front blends the marks with its background, light or dark. That keeps the
                        // proportions: from red to green is a fifth of from green to blue, and much more in the current one's orange.
                        let color = backend.liveColor(of: editor, x: (Double(x) + 0.5) / 200, y: (Double(y) + 0.5) / 40) ?? 0
                        let (red, green, blue) = (color >> 16 & 0xFF, color >> 8 & 0xFF, color & 0xFF)
                        return red >= green && green - blue >= 0x20 && green - blue > 3 * (red - green)
                    }.count
                }
            }
            /// The colors there are, for the message.
            @MainActor func seen() -> [String] {
                guard let editor = handle({ $0.kind == .textEditor }) else { return [] }
                let colors = (0..<2000).map { backend.liveColor(of: editor, x: (Double($0 % 50) + 0.5) / 200, y: (Double($0 / 50) + 0.5) / 40) ?? -1 }
                return Dictionary(grouping: colors) { $0 }.sorted { $0.value.count > $1.value.count }.prefix(6).map { "\(String($0.key, radix: 16)): \($0.value.count)" }
            }
            page.isFinding = true
            #expect(await becomes { handle { $0.properties.placeholder == "Find" } != nil })
            guard let field = handle({ $0.properties.placeholder == "Find" }), let editor = handle({ $0.kind == .textEditor }) else { Issue.record("no bar"); return }
            #expect(await becomes { backend.liveHasFocus(field) }, "the field should have the focus")
            backend.emitNativeTextEdit(for: field, text: "needle")
            #expect(await becomes { backend.liveTextSelection(of: editor) == 0..<6 })
            // The others are far down.
            #expect(yellow() == 0)
            guard let next = handle({ $0.properties.accessibilityLabel == "Next" }) else { Issue.record("no button"); return }
            backend.emitNativeClick(for: next)
            let last = 6 + 60 * 4 + 1
            #expect(await becomes { backend.liveTextSelection(of: editor) == last..<(last + 6) })
            #expect(await becomes { yellow() > 0 }, "the last line should be in view, with a mark: \(backend.liveTextScroll(of: editor)), \(seen())")
        }
    }

    @Test("A selection that was scrolled to stays in view as the editor gets smaller right after, as when a bar opens over it")
    func liveSelectionInSmallerEditor() async throws {
        final class Page: ObservableObject { @Published var height = 210.0 }
        struct Root: View {
            @ObservedObject var page: Page
            var body: some View {
                TextEditor(text: .constant(String(repeating: "hay\n", count: 61) + "needle")).frame(width: 300, height: page.height)
            }
        }
        let page = Page(), backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Root(page: page))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 320, height: 260) {
            @MainActor func turn(_ count: Int) async {
                for _ in 0..<count {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(17))
                }
            }
            await turn(15)
            guard let editor = backend.liveWidgets.first(where: { $0.value.kind == .textEditor })?.key,
                  let view = tepui_text_editor_get_view(backend.nativePointers[editor]) else { Issue.record("no editor"); return }
            tepui_set_text_selection(view, 200, 200)
            await turn(4)
            page.height = 118
            await turn(40)
            let scroll = backend.liveTextScroll(of: editor)
            #expect(scroll.most > 0 && scroll.cursor > 0)
            // The line is above the lower edge.
            var top = 0.0, bottom = 0.0
            tepui_harness_text_visible(view, &top, &bottom)
            #expect(scroll.cursor >= top && scroll.cursor + 10 <= bottom, "\(scroll) in \(top) to \(bottom)")
        }
    }

    @Test("A gradient goes over the parts of a text that have it, and the others keep their colors")
    func liveGradientParts() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let gradient = LinearGradient(colors: [Color(red: 1, green: 0, blue: 0), Color(red: 0, green: 0, blue: 1)], startPoint: .leading, endPoint: .trailing)
        let green = Text("███").foregroundStyle(Color(red: 0, green: 1, blue: 0))
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack(spacing: 20) {
            Text("\(green)\(Text("██████").foregroundStyle(gradient))").accessibilityIdentifier("part")
            Text("███\(green)███").foregroundStyle(gradient).accessibilityIdentifier("around")
        }.font(.system(size: 20)))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 400, height: 200) {
            for _ in 0..<30 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            /// What is most of the color at these parts of the text's width: r, g, b, or m for red and blue alike.
            @MainActor func colors(_ name: String, _ places: [Double]) -> String {
                guard let text = backend.liveWidgets.first(where: { $0.value.properties.accessibilityIdentifier == name })?.key else { return "" }
                return places.map { place in
                    guard let color = backend.liveColor(of: text, x: place, y: 0.5) else { return "-" }
                    let (r, g, b) = (color >> 16 & 255, color >> 8 & 255, color & 255)
                    return g > 128 ? "g" : abs(r - b) < 60 ? "m" : r > b ? "r" : "b"
                }.joined()
            }
            #expect(colors("part", [0.05, 0.28, 0.38, 0.67, 0.95]) == "ggrmb")
            #expect(colors("around", [0.05, 0.38, 0.6, 0.95]) == "rggb")
        }
    }

    @Test("Parts of an editor's text have the width and design of their fonts")
    func liveEditorFonts() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        typealias FontAttribute = AttributeScopes.SwiftUIAttributes.FontAttribute
        var narrow = AttributedString("narrow"), serif = AttributedString("serif")
        narrow[FontAttribute.self] = .body.width(.condensed)
        serif[FontAttribute.self] = .system(size: 20, design: .serif)
        let text = AttributedString("a ") + narrow + serif
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(TextEditor(text: .constant(text), selection: .constant(AttributedTextSelection())).frame(width: 300, height: 100))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 320, height: 200) {
            for _ in 0..<15 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            guard let editor = backend.liveWidgets.first(where: { $0.value.kind == .textEditor })?.key,
                  let view = tepui_text_editor_get_view(backend.nativePointers[editor]) else { Issue.record("no editor"); return }
            func fonts(at place: Int32) -> String {
                guard let dup = tepui_harness_text_font(view, place) else { return "" }
                defer { g_free(dup) }
                return String(cString: dup)
            }
            #expect([fonts(at: 0), fonts(at: 3), fonts(at: 9)] == ["- 4", "- 2", "serif 4"])
        }
    }

    @Test("Text fields are round, plain, or capsules")
    func liveFieldShapes() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack {
            TextField("round", text: .constant(""))
            TextField("capsule", text: .constant("")).textInputBorderShape(.capsule)
            SecureField("plain", text: .constant("")).textFieldStyle(.plain)
        }.frame(width: 300).padding(20))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 360, height: 200) {
            /// Whether the field is drawn differently in its middle, a few points in from the corner, and at the very corner.
            @MainActor func filled(_ name: String) -> [Bool] {
                guard let field = backend.liveWidgets.first(where: { $0.value.properties.placeholder == name })?.key else { return [] }
                let size = backend.liveSize(of: field)
                guard size.height > 0 else { return [] }
                func color(_ x: Double, _ y: Double) -> Int? { backend.liveColor(of: field, x: x / size.width, y: y / size.height) }
                let corner = color(0, 0)
                return [color(size.width - 60, size.height / 2) != corner, color(3.2, 3.2) != corner]
            }
            for _ in 0..<200 where filled("round") != [true, true] {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                try? await Task.sleep(for: .milliseconds(17))
            }
            #expect(filled("round") == [true, true])
            #expect(filled("capsule") == [true, false])
            #expect(filled("plain") == [false, false])
        }
    }

    @Test("Keys go down, repeat and come up")
    func liveKeyPhases() async throws {
        @MainActor final class Log { var lines: [String] = [] }
        let log = Log(), backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Text(verbatim: "keys").onKeyPress(phases: .all) { press in
            log.lines.append("\(press.key == .home ? "home" : press.characters) \(press.phase == .down ? "down" : press.phase == .up ? "up" : "repeats")")
            return .handled
        })
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 200, height: 100) {
            guard let view = backend.liveWidgets.first(where: { $0.value.properties.gestureKind == "keyPress" })?.key else { Issue.record("no view"); return }
            for isDown in [true, true, false] { backend.emitWindowKey(0x61, isDown: isDown, in: view) }
            // Shift types nothing.
            for isDown in [true, false] { backend.emitWindowKey(0xFFE1, isDown: isDown, in: view) }
            for isDown in [true, false] { backend.emitWindowKey(0xFF50, isDown: isDown, in: view) }
            #expect(log.lines == ["a down", "a repeats", "a up", "home down", "home up"])
        }
    }

    @Test("A font of 40 units is as high in a text, a part of one, an editor and a canvas")
    func liveFontSizes() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        var part = AttributedString("Size")
        part.font = TepCore.Font.system(size: 40)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack {
            Text(verbatim: "Size").font(.system(size: 40))
            Text(part)
            Text(verbatim: "Size").font(.system(size: 20))
        })
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 300, height: 300) {
            let heights = backend.liveWidgets.filter { $0.value.kind == .text }.keys.sorted { $0.rawValue < $1.rawValue }.map { backend.liveSize(of: $0).height }
            guard heights.count == 3 else { Issue.record("\(heights)"); return }
            let canvas = backend.layout(CanvasText(runs: [.init(text: "Size", size: 40, weight: 400, color: Color.primary.value)]))?.height ?? 0
            #expect(abs(heights[0] - canvas) <= 2 && abs(heights[1] - canvas) <= 2, "\(heights), \(canvas)")
            #expect(abs(heights[2] - canvas / 2) <= 2, "\(heights), \(canvas)")
            #expect(backend.shownSize(of: .system(size: 40)) == 40)
        }
    }

    @Test("A view centered on a point stays there as it grows")
    func livePlacedViewGrows() async throws {
        final class Size: TepCore.ObservableObject { @TepCore.Published var isLarge = false }
        struct Placed: View {
            @TepCore.ObservedObject var size: Size
            var body: some View { Color.green.frame(width: size.isLarge ? 80 : 20, height: size.isLarge ? 40 : 10) }
        }
        struct Words: View {
            @TepCore.ObservedObject var size: Size
            var body: some View { Text(size.isLarge ? "a longer text" : "text").padding(6) }
        }
        let backend = GTK4AdwaitaBackend()
        guard backend.isLiveDisplayActive else { return }
        let size = Size()
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(ZStack {
            Placed(size: size).position(x: 60, y: 100)
            Words(size: size).position(x: 200, y: 50)
            Color.blue.frame(width: 30, height: 10).position(x: 60, y: 20).environment(\.layoutDirection, .rightToLeft)
        }.frame(width: 300, height: 160))
        await backend.withLiveTestWindow(width: 300, height: 160) {
            @MainActor func place() async -> CGRect {
                for _ in 0..<12 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(17))
                }
                return backend.liveWidgets.filter { $0.value.kind == .color }.map { backend.livePlace(of: $0.key) }.first { $0.width != 30 } ?? .null
            }
            @MainActor func words() -> CGRect { backend.liveWidgets.first { $0.value.kind == .text }.map { backend.livePlace(of: $0.key) } ?? .null }
            let small = await place(), short = words()
            size.isLarge = true
            let large = await place(), long = words()
            // From the leading edge, which is on the right there.
            let mirrored = backend.liveWidgets.filter { $0.value.kind == .color }.map { backend.livePlace(of: $0.key) }.first { $0.width == 30 }
            #expect(mirrored == CGRect(x: 225, y: 15, width: 30, height: 10), "\(mirrored as Any)")
            // Its size is only known to GTK.
            #expect(long.width > short.width + 20, "\(short), \(long)")
            for place in [short, long] { #expect(abs(place.midX - 200) <= 1 && abs(place.midY - 50) <= 1, "\(place)") }
            #expect(small == CGRect(x: 50, y: 95, width: 20, height: 10) && large == CGRect(x: 20, y: 80, width: 80, height: 40), "\(small), \(large)")
        }
    }

    @Test("In a stack that is too low, a text of several lines gives up lines, and gets them back")
    func liveTextGivesLines() async throws {
        final class Room: TepCore.ObservableObject { @TepCore.Published var height = 70.0 }
        struct Tight: View {
            @TepCore.ObservedObject var room: Room
            var body: some View {
                VStack(spacing: 4) {
                    Text("Many lines that give way first, since a text of several lines can do with fewer of them and still be read")
                    Text("Last line")
                }.frame(width: 150, height: room.height)
            }
        }
        let backend = GTK4AdwaitaBackend()
        guard backend.isLiveDisplayActive else { return }
        let room = Room()
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Tight(room: room))
        await backend.withLiveTestWindow(width: 300, height: 260) {
            @MainActor func heights(in height: Double) async -> (many: Double, last: Double, isCut: Bool) {
                room.height = height
                for _ in 0..<12 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(17))
                }
                func text(_ start: String) -> WidgetHandle { backend.liveWidgets.first { $0.value.properties.text?.hasPrefix(start) == true }!.key }
                let many = backend.livePlace(of: text("Many")), last = backend.livePlace(of: text("Last"))
                #expect(last.minY >= many.maxY)
                return (many.height, last.height, tepui_label_is_cut(backend.liveNativePointer(for: text("Many"))) != 0)
            }
            let tight = await heights(in: 70), least = await heights(in: 20), roomy = await heights(in: 200)
            #expect(tight.isCut && tight.many + 4 + tight.last <= 70 && tight.many >= 2 * tight.last, "\(tight)")
            #expect(least.isCut && least.many == least.last && least.last == tight.last, "\(least)")
            #expect(!roomy.isCut && roomy.many >= 4 * roomy.last, "\(roomy)")
            #expect(await heights(in: 70) == tight)
        }
    }

    @Test("A font of a fixed size stays when the text gets larger")
    func liveFixedFonts() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack {
            Text(verbatim: "Size").font(.system(size: 40))
            Text("\(Text(verbatim: "Size").font(.system(size: 40)))")
            Text(verbatim: "Size").font(.custom("Sans", size: 40))
            Image(systemName: "star").font(.system(size: 40))
            Image(systemName: "star").font(.system(size: 12))
            Image(systemName: "star").font(.custom("Sans", size: 40))
            Image(systemName: "star").font(.body)
            Image(systemName: "star").imageScale(.large)
        })
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 400, height: 500) {
            @MainActor func heights(_ kind: WidgetKind = .text) -> [Double] {
                backend.liveWidgets.filter { $0.value.kind == kind }.keys.sorted { $0.rawValue < $1.rawValue }.map { backend.liveSize(of: $0).height }
            }
            let before = heights(), symbols = heights(.image)
            backend.setTextZoomScale(2)
            for _ in 0..<100 where heights()[2] < before[2] * 1.8 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                try? await Task.sleep(for: .milliseconds(17))
            }
            let after = heights()
            guard before.count == 3, after.count == 3 else { Issue.record("\(before) \(after)"); return }
            #expect(abs(after[0] - before[0]) <= 1 && abs(after[1] - before[1]) <= 1 && after[2] > before[2] * 1.8, "\(before), \(after)")
            let grown = zip(heights(.image), symbols).map { ($0 / $1).rounded() }
            #expect(grown == [1, 1, 2, 2, 2], "\(symbols), \(grown)")
        }
    }

    @Test("Suggestions are over the page, and the field keeps the focus")
    func liveTextSuggestions() async throws {
        struct Page: View {
            @State private var text = ""
            @FocusState private var isUsed: Bool
            var body: some View {
                VStack {
                    Button("Use") { isUsed = true } // the first one gets the focus of a new window
                    TextField("fruit", text: $text).focused($isUsed)
                        .textInputSuggestions(["apple", "pear"], id: \.self) { Text(verbatim: "try " + $0).textInputCompletion($0) }
                    Text(verbatim: "below").named("below")
                }
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Page())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 300, height: 300) {
            @MainActor func one(_ matches: (WidgetDescriptor) -> Bool) -> WidgetHandle? { backend.liveWidgets.first { matches($0.value) }?.key }
            guard let field = one({ $0.kind == .textField }), let below = one({ $0.properties.text == "below" }), let popover = one({ $0.kind == .popover }),
                  let use = one({ $0.properties.title == "Use" }) else { Issue.record("incomplete"); return }
            let place = backend.livePlace(of: below)
            #expect(!(backend.livePopoverIsVisible(for: popover) == true))
            backend.emitNativeClick(for: use)
            for _ in 0..<200 where !(backend.livePopoverIsVisible(for: popover) == true) {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            #expect((backend.livePopoverIsVisible(for: popover) == true))
            #expect(one { $0.properties.text == "try pear" } != nil)
            GTK4MainQueueBridge.iteratePendingMainLoopEvents()
            #expect(backend.liveHasFocus(field))
            #expect(backend.livePlace(of: below) == place)
        }
    }

    @Test("Arrow keys go from a field into its suggestions and back")
    func liveSuggestionKeys() async throws {
        @MainActor final class Told { var focus: [Bool] = [] }
        struct Page: View {
            let told: Told
            @State private var text = ""
            @FocusState private var isUsed: Bool
            var body: some View {
                VStack {
                    Button("Use") { isUsed = true }
                    TextField("fruit", text: $text).focused($isUsed).onChange(of: isUsed) { told.focus.append(isUsed) }
                        .textInputSuggestions(["apple", "apricot", "pear"].filter { text.isEmpty || $0.hasPrefix(text) && $0 != text }, id: \.self) {
                            Text(verbatim: "try " + $0).textInputCompletion($0)
                        }
                    Text(verbatim: "fruit \(text)")
                }
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true), told = Told()
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Page(told: told))
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 300, height: 300) {
            @MainActor func one(_ matches: (WidgetDescriptor) -> Bool) -> WidgetHandle? { backend.liveWidgets.first { matches($0.value) }?.key }
            guard let field = one({ $0.kind == .textField }), let popover = one({ $0.kind == .popover }), let use = one({ $0.properties.title == "Use" })
            else { Issue.record("incomplete"); return }
            @MainActor func wait(_ milliseconds: Int, until isSo: () -> Bool = { false }) async {
                for _ in 0..<(milliseconds / 10) where !isSo() {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(10))
                }
            }
            /// The suggestion with the focus, or "field".
            @MainActor func focused() -> String {
                if backend.liveHasFocus(field) { return "field" }
                let buttons = backend.liveWidgets.filter { $0.value.kind == .button && backend.liveHasFocus($0.key) }
                return buttons.first.map { button in
                    ["apple", "apricot", "pear"].first { name in one { $0.properties.text == "try " + name }.map { backend.isLive($0, in: button.key) } == true } ?? "a button"
                } ?? "nothing"
            }
            @MainActor func isOpen() -> Bool { backend.livePopoverIsVisible(for: popover) == true }
            @MainActor func press(_ key: Int32, _ expected: String, line: Int = #line) async {
                #expect(backend.pressLiveSuggestionKey(key, for: popover), "line \(line)")
                await wait(500) // longer than they stay without the focus
                #expect(focused() == expected, "line \(line)")
            }
            backend.emitNativeClick(for: use)
            await wait(3000, until: isOpen)
            await wait(100)
            await press(GDK_KEY_Down, "apple")
            await press(GDK_KEY_Down, "apricot")
            #expect(isOpen())
            await press(GDK_KEY_Up, "apple")
            await press(GDK_KEY_Up, "field")
            await press(GDK_KEY_Down, "apple")
            #expect(told.focus == [true], "for the app the field has it all the time")
            // Choosing one leaves the person in the field, without suggestions.
            if let button = backend.liveWidgets.first(where: { $0.value.kind == .button && backend.liveHasFocus($0.key) })?.key { backend.emitNativeClick(for: button) }
            await wait(600)
            let filled = one { $0.properties.text == "fruit apple" } != nil
            #expect(filled && focused() == "field" && !isOpen(), "\(filled) \(focused()) \(isOpen()) \(told.focus)")
            #expect(backend.liveTextSelection(of: field) == 5..<5, "the person types on after it")
            backend.emitNativeTextEdit(for: field, text: "ap")
            await wait(3000, until: isOpen)
            await press(GDK_KEY_Down, "apple")
            await press(GDK_KEY_Escape, "field")
            #expect(!isOpen())
            backend.emitNativeTextEdit(for: field, text: "a")
            await wait(3000, until: isOpen)
            await press(GDK_KEY_Escape, "field")
            #expect(!isOpen())
            #expect(told.focus == [true])
            // From the suggestions to something else: then the field has lost it.
            backend.emitNativeTextEdit(for: field, text: "ap")
            await wait(3000, until: isOpen)
            await press(GDK_KEY_Down, "apple")
            backend.focusLive(use)
            await wait(700)
            #expect(told.focus == [true, false] && !isOpen())
        }
    }

    @Test("A button in a popover does its work and leaves it open")
    func liveButtonsInPopovers() async throws {
        struct Page: View {
            @State private var isShown = true
            @State private var count = 0
            var body: some View {
                Text(verbatim: "count \(count)").popover(isPresented: $isShown) {
                    VStack {
                        Button("More") { count += 1 }
                        Button("Done") { isShown = false }
                    }
                }
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Page())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 300, height: 300) {
            @MainActor func one(_ matches: (WidgetDescriptor) -> Bool) -> WidgetHandle? { backend.liveWidgets.first { matches($0.value) }?.key }
            @MainActor func click(_ title: String) async {
                guard let button = one({ $0.properties.title == title }) else { Issue.record("no \(title)"); return }
                backend.emitNativeClick(for: button)
                for _ in 0..<20 {
                    GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                    reconciler.flushIfNeeded()
                    try? await Task.sleep(for: .milliseconds(10))
                }
            }
            guard let popover = one({ $0.kind == .popover }) else { Issue.record("no popover"); return }
            await click("More")
            await click("More")
            #expect(one { $0.properties.text == "count 2" } != nil && backend.livePopoverIsVisible(for: popover) == true)
            await click("Done")
            #expect(backend.livePopoverIsVisible(for: popover) != true)
        }
    }

    @Test("Images are copied to other programs and pasted from them")
    func liveClipboardImages() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let clipboard = GTK4Clipboard(), png = FocusAndCommandsTests.png
        clipboard.setImage(png, text: "ours")
        #expect(clipboard.getImage() == png && clipboard.getString() == "ours")
        // Clipboard managers are told of a secret.
        for isSecret in [true, false] {
            clipboard.set("pin", isSecret: isSecret)
            let formats = gdk_clipboard_get_formats(gdk_display_get_clipboard(gdk_display_get_default()))
            #expect((gdk_content_formats_contain_mime_type(formats, "x-kde-passwordManagerHint") != 0) == isSecret)
        }
        // The same as another program offers it: GTK reads it through a pipe.
        for text in ["theirs", nil] {
            clipboard.setString("before")
            #expect(clipboard.getImage() == nil)
            GTK4Clipboard.offer(png, text: text, isOurs: false)
            for _ in 0..<200 where clipboard.getImage() == nil {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                try await Task.sleep(for: .milliseconds(17))
            }
            #expect(clipboard.getImage() == png)
            #expect(clipboard.getString() == text)
        }
    }

    @Test("The HTML of a copied image and copied files come from other programs")
    func liveClipboardHTMLAndFiles() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let clipboard = GTK4Clipboard(), png = FocusAndCommandsTests.png, image = "<img src=\"https://example.com/ä.gif\">"
        clipboard.connectPasteboards()
        defer {
            UIPasteboard.general.onReadString = nil
            UIPasteboard.general.onWriteString = nil
            UIPasteboard.general.onWriteLocalString = nil
            UIPasteboard.general.onReadImage = nil
            UIPasteboard.general.onWriteImage = nil
            UIPasteboard.general.onReadHTML = nil
            UIPasteboard.general.onCheckFiles = nil
            UIPasteboard.general.onReadFiles = nil
        }
        /// What another program offers, in formats with these names.
        func offer(_ parts: [(String, Data)]) {
            var providers: [UnsafeMutablePointer<GdkContentProvider>?] = parts.map { name, data in
                let bytes = data.withUnsafeBytes { g_bytes_new($0.baseAddress, gsize($0.count)) }
                defer { g_bytes_unref(bytes) }
                return gdk_content_provider_new_for_bytes(name, bytes)
            }
            let all = gdk_content_provider_new_union(&providers, gsize(providers.count))
            gdk_clipboard_set_content(gdk_display_get_clipboard(gdk_display_get_default()), all)
            g_object_unref(all)
        }
        func wait(until isDone: () -> Bool) async throws {
            for _ in 0..<200 where !isDone() {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                try await Task.sleep(for: .milliseconds(17))
            }
        }
        for (type, html) in [("text/html", Data(image.utf8)), ("text/html;charset=utf-8", Data(image.utf8) + [0]), ("text/html", try #require(image.data(using: .utf16)))] {
            clipboard.setString("before")
            #expect(NSPasteboard.general.string(forType: .html) == nil)
            offer([("image/png", png), (type, html)])
            try await wait { clipboard.getImage() != nil }
            #expect(NSPasteboard.general.string(forType: .html) == image)
            #expect(clipboard.getImage() == png && clipboard.getString() == nil && !NSPasteboard.general._hasFiles)
        }

        offer([("text/uri-list", Data("file:///tmp/a%20b.gif\r\nfile:///tmp/c.png\r\n".utf8))])
        #expect(NSPasteboard.general._hasFiles)
        let read = Task { await NSPasteboard.general._files() }
        var files: [URL]?
        Task { files = await read.value }
        try await wait { files != nil }
        #expect(files?.map(\.path) == ["/tmp/a b.gif", "/tmp/c.png"])
        clipboard.setString("after")
        #expect(!NSPasteboard.general._hasFiles)
    }

    @Test("Padding between a frame and a background is around the frame, and not taken from it")
    func livePaddingAroundFrames() throws {
        let session = GTK4HarnessSession(title: "Padding", width: 400, height: 400)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        /// How large the view is: where what is beside it and below it begins.
        func size(_ view: some View) throws -> [Int] {
            #expect(session.mountAndPresent(HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) { view; Color.red.frame(width: 5, height: 5).accessibilityIdentifier("below") }
                Color.red.frame(width: 5, height: 5).accessibilityIdentifier("beside")
                Spacer(minLength: 0)
            }.frame(width: 400, height: 400, alignment: .topLeading).accessibilityIdentifier("all")))
            session.pump(ticks: 10)
            func place(_ name: String) throws -> CGPoint {
                let handle = try #require(backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }?.key)
                return backend.livePlace(of: handle).origin
            }
            let (all, below, beside) = (try place("all"), try place("below"), try place("beside"))
            return [Int(beside.x - all.x), Int(below.y - all.y)]
        }
        let stack = VStack { Text("a") }
        #expect(try size(Color.blue.frame(width: 40, height: 50).padding(20).background(.white)) == [80, 90])
        #expect(try size(Text("a").frame(width: 40, height: 50).padding(20).background(.white)) == [80, 90])
        #expect(try size(stack.frame(width: 40, height: 50).padding(20).background(.white)) == [80, 90])
        #expect(try size(Group { Color.blue }.frame(width: 40, height: 50).padding(20).border(.red)) == [80, 90])
        #expect(try size(Color.blue.frame(width: 40, height: 50).background(.green).padding(20).background(.white)) == [80, 90])
        #expect(try size(Text("a").frame(minWidth: 40, minHeight: 50).padding(20).background(.white)) == [80, 90])
        #expect(try size(stack.frame(minWidth: 40, minHeight: 50).padding(.leading, 20).background(.white)) == [60, 50])
        #expect(try size(Text("a").frame(width: 40, height: 50).padding(20)) == [80, 90])
        // The color itself isn't in the padding.
        #expect(session.mountAndPresent(Color.blue.frame(width: 40, height: 40).padding(20).background(.white).accessibilityIdentifier("square")))
        session.pump(ticks: 10)
        let square = try #require(backend.liveWidgets.first { $0.value.kind == .color }?.key)
        let middle = backend.liveColor(of: square, x: 0.5, y: 0.5), edge = backend.liveColor(of: square, x: -0.3, y: 0.5)
        #expect(middle != edge && edge == 0xFFFFFF)
        #expect(try size(Text("a").padding(10).frame(width: 40, height: 50).background(.white)) == [40, 50])
        #expect(try size(Color.blue.frame(maxWidth: 40, maxHeight: 50).padding(20).background(.white)) == [80, 90])
        #expect(try size(Color.blue.padding(10).frame(maxWidth: 40, maxHeight: 50).background(.white)) == [40, 50])
        // A border takes no room.
        #expect(try size(Text("a").frame(width: 40, height: 50).border(.red, width: 5)) == [40, 50])
        #expect(try size(Color.blue.frame(width: 20, height: 20).border(.red, width: 5).padding(10).background(.white)) == [40, 40])
        #expect(try size(Color.blue.padding(10).frame(width: 40, height: 50).background(.white)) == [40, 50])
    }

    /// As iOS 27 draws the same views.
    @Test("Borders, corners and gradients stay where they are in the chain")
    func liveOrderOfModifiers() throws {
        let session = GTK4HarnessSession(title: "Order", width: 300, height: 300)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        /// The colors at these places of the view, which has sides of this length.
        func expect(_ colors: String, at places: [Double], down: Double? = nil, side: Double, _ view: some View) throws {
            #expect(session.mountAndPresent(ZStack { view.accessibilityIdentifier("view") }.frame(width: 200, height: 200)))
            session.pump(ticks: 10)
            let inner = backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "view" }?.key
            let around = sequence(first: try #require(inner)) { backend.parentMap[$0] }
            let handle = try #require(around.first { backend.livePlace(of: $0).size == CGSize(width: side, height: side) })
            let seen = places.map { x in
                switch backend.liveColor(of: handle, x: x / side, y: (down ?? side / 2) / side) {
                case 0xFF0000: "r"
                case 0x00FF00: "g"
                case 0x0000FF: "b"
                default: "-"
                }
            }.joined()
            #expect(seen == colors)
        }
        let (red, green, blue) = (Color(red: 1, green: 0, blue: 0), Color(red: 0, green: 1, blue: 0), Color(red: 0, green: 0, blue: 1))
        let square = blue.frame(width: 40, height: 40)
        // A border and then a frame: the border is around the square.
        try expect("-rbr-", at: [5, 26, 45, 64, 85], side: 90, square.border(red, width: 4).frame(width: 90, height: 90))
        // It doesn't take its room from what is in it.
        try expect("grgbb", at: [5, 11, 17, 21, 40], side: 80, square.padding(10).border(red, width: 4).padding(10).background(green))
        // Round corners are those of the view, not of the frame or the border around it.
        try expect("--g", at: [5, 16, 45], down: 16, side: 90, square.padding(10).background(green).cornerRadius(20).frame(width: 90, height: 90))
        let bordered = square.padding(10).background(green).cornerRadius(20).padding(6).border(red, width: 4)
        try expect("rrr", at: [2, 7, 36], down: 2, side: 72, bordered)
        try expect("r-g", at: [2, 8, 36], down: 8, side: 72, bordered)
        // The corners of the background aren't those of what is in it.
        try expect("gbb", at: [5, 12, 30], down: 12, side: 60, square.padding(10).background(green).cornerRadius(16))
        let gradient = LinearGradient(colors: [blue, blue], startPoint: .top, endPoint: .bottom).frame(width: 40, height: 40)
        try expect("gbb", at: [5, 12, 30], down: 12, side: 60, gradient.padding(10).background(green).cornerRadius(16))
    }

    @Test("A progress bar is in the middle of its row, and a header has the same room whichever way it is given")
    func liveFormRows() throws {
        let session = GTK4HarnessSession(title: "Form", width: 400, height: 600)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        #expect(session.mountAndPresent(Form {
            Section("A string") { Text("first") }
            Section { Text("second") } header: { Text("A view").accessibilityIdentifier("header") }
            Section { ProgressView(value: 0.5).accessibilityIdentifier("bar") }
            Section("A string") { Text("last") }
        }))
        session.pump(ticks: 10)
        func place(_ isIt: (WidgetProperties) -> Bool) throws -> CGRect {
            backend.livePlace(of: try #require(backend.liveWidgets.first { isIt($0.value.properties) }?.key))
        }
        func text(_ text: String) throws -> CGRect { try place { $0.text == text } }
        let header = try place { $0.accessibilityIdentifier == "header" }
        #expect(header.height == 34)
        // From one section's row to that of the next.
        let bar = try place { $0.accessibilityIdentifier == "bar" }
        let one = try text("second").midY - text("first").midY
        #expect(try abs(text("last").midY - bar.midY - one) <= 1)
    }

    @Test("A spacer in a page of a navigation or a tab takes the height that is left, but none in what scrolls")
    func liveSpacerInPages() throws {
        func places(_ view: some View) throws -> [CGFloat] {
            let session = GTK4HarnessSession(title: "Pages", width: 400, height: 500)
            defer { session.close() }
            let backend = session.backend
            guard backend.isLiveDisplayActive else { return [] }
            #expect(session.mountAndPresent(view))
            session.pump(ticks: 10)
            return try ["Top", "Bottom"].map { text in
                backend.livePlace(of: try #require(backend.liveWidgets.first { $0.value.properties.text == text }?.key)).minY
            }
        }
        let page = VStack { Text("Top"); Spacer(); Text("Bottom") }
        let pushed = NavigationStack(path: .constant([1])) { Text("root").navigationDestination(for: Int.self) { _ in page.navigationTitle("Page") } }
        let pages = [
            try places(NavigationStack { page }), try places(pushed),
            try places(TabView { page.tabItem { Text("A") }; Text("two").tabItem { Text("B") } }),
        ]
        for place in pages where !place.isEmpty { #expect(place[0] < 60 && place[1] > 450, "\(pages)") }
        let scrolled = try places(NavigationStack { ScrollView { page } })
        if !scrolled.isEmpty { #expect(scrolled[0] < 60 && scrolled[1] < 100, "\(scrolled)") }
    }

    @Test("The text below a headline is smaller than the text of the page")
    func liveSubheadline() throws {
        let session = GTK4HarnessSession(title: "Styles", width: 300, height: 200)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        #expect(session.mountAndPresent(VStack {
            Text("Words").font(.body)
            Text("Words").font(.subheadline)
        }))
        session.pump(ticks: 10)
        func width(_ font: Font) throws -> CGFloat {
            backend.livePlace(of: try #require(backend.liveWidgets.first { $0.value.properties.font == font }?.key)).width
        }
        #expect(try width(.subheadline) < width(.body))
    }

    @Test("A text editor is as low as its frame, and a link starts where the text above it does")
    func liveLowTextEditor() throws {
        let session = GTK4HarnessSession(title: "Editor", width: 300, height: 400)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        #expect(session.mountAndPresent(VStack(alignment: .leading) {
            TextEditor(text: .constant("one")).frame(height: 40).accessibilityIdentifier("low")
            TextEditor(text: .constant("two")).frame(height: 70).accessibilityIdentifier("middle")
            TextEditor(text: .constant("three")).frame(maxHeight: 50).accessibilityIdentifier("most")
            TextEditor(text: .constant("four")).border(.gray).padding(5).frame(height: 50).accessibilityIdentifier("bordered")
            Text("text").accessibilityIdentifier("text")
            Link("link", destination: URL(string: "https://example.com")!).accessibilityIdentifier("link")
        }))
        session.pump(ticks: 10)
        func handle(_ name: String) throws -> WidgetHandle {
            try #require(backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }?.key)
        }
        let heights = try ["low", "middle", "most"].map { try backend.livePlace(of: handle($0)).height }
        // A limit is without the editor's own border.
        #expect(heights == [40, 70, 52])
        #expect(try backend.livePlace(of: handle("bordered")).height <= 50)
        #expect(try backend.livePlace(of: handle("link")).minX == backend.livePlace(of: handle("text")).minX)
        #expect(try backend.livePlace(of: handle("link")).width < 40)
    }

    /// As iOS 27 places the same views.
    @Test("Rows stand on their text, lines of a text start together, and a symbol is as large as its frame")
    func liveTextInRowsAndFrames() throws {
        let session = GTK4HarnessSession(title: "Texts", width: 400, height: 400)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        func show(_ view: some View) {
            #expect(session.mountAndPresent(ZStack { view }.frame(width: 300, height: 300)))
            session.pump(ticks: 10)
        }
        func place(_ name: String) throws -> CGRect {
            backend.livePlace(of: try #require(backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == name }?.key))
        }
        func row(_ alignment: VerticalAlignment) -> some View {
            HStack(alignment: alignment) {
                Text("Two\nlines").font(.title).accessibilityIdentifier("large")
                Text("small").accessibilityIdentifier("small")
                Text("small").padding(8).background(.yellow).accessibilityIdentifier("padded")
                VStack { Text("small").accessibilityIdentifier("first"); Text("small").accessibilityIdentifier("last") }
                Color.red.frame(width: 10, height: 10).accessibilityIdentifier("square")
                Divider().accessibilityIdentifier("line")
            }
            .accessibilityIdentifier("row")
        }
        show(row(.firstTextBaseline))
        let small = try place("small"), line = small.height
        #expect(try abs(place("first").minY - small.minY) <= 1)
        #expect(try abs(place("padded").minY + 8 - small.minY) <= 1)
        #expect(try small.minY > place("large").minY + 3 && small.maxY < place("large").midY + 3)
        #expect(try place("square").maxY > small.midY && place("square").maxY < small.maxY)
        #expect(try place("line").height == place("row").height && place("line").width < 3)
        #expect(try place("last").maxY <= place("row").maxY)
        show(row(.lastTextBaseline))
        #expect(try abs(place("last").minY - place("small").minY) <= 1)
        #expect(try abs(place("padded").minY + 8 - place("small").minY) <= 1)
        #expect(try place("small").minY > place("large").midY && place("small").maxY < place("large").maxY)
        show(Grid {
            GridRow(alignment: .firstTextBaseline) {
                Text("Large").font(.largeTitle).accessibilityIdentifier("large")
                Text("small").accessibilityIdentifier("small")
            }
        })
        #expect(try place("small").minY > place("large").minY + 5)

        // In a frame of a fixed height a text loses what doesn't fit.
        show(Text("one two three four").frame(width: 50, height: line).accessibilityIdentifier("cut"))
        #expect(try place("cut").size == CGSize(width: 50, height: line))

        // The symbol fills its frame, and not only the middle of it.
        show(Image(systemName: "star.fill").resizable().foregroundStyle(Color(red: 1, green: 0, blue: 0))
            .frame(width: 100, height: 60).accessibilityIdentifier("symbol"))
        let symbol = try #require(backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "symbol" }?.key)
        #expect(backend.livePlace(of: symbol).size == CGSize(width: 100, height: 60))
        #expect([0.2, 0.5, 0.8].map { backend.liveColor(of: symbol, x: $0, y: 0.42) } == [0xFF0000, 0xFF0000, 0xFF0000])
    }

    @Test("A shadow has the shape of what is drawn, not that of the box around it")
    func liveShadowsOfContent() throws {
        let session = GTK4HarnessSession(title: "Shadows", width: 300, height: 400)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        struct Shadows: View {
            var body: some View {
                VStack(spacing: 0) {
                    Color.blue.frame(width: 40, height: 40).padding(20).shadow(color: .red, radius: 0, x: 15, y: 15)
                    HStack(spacing: 40) { Color.blue.frame(width: 20, height: 40); Color.blue.frame(width: 20, height: 40) }
                        .shadow(color: .red, radius: 1, y: 30).frame(width: 80, height: 80, alignment: .top)
                    Color.blue.frame(width: 40, height: 40).padding(20).background(.white).shadow(color: .red, radius: 0, x: 15, y: 15)
                }
                .frame(width: 80, height: 240).background(.white).accessibilityIdentifier("shadows")
            }
        }
        #expect(session.mountAndPresent(Shadows()))
        session.pump(ticks: 20)
        let all = try #require(backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "shadows" }?.key)
        /// Places in points from the top left corner.
        func color(_ x: Double, _ y: Double) -> String {
            guard let color = backend.liveColor(of: all, x: x / 80, y: y / 240) else { return "none" }
            let (red, green, blue) = (color >> 16 & 0xFF, color >> 8 & 0xFF, color & 0xFF)
            return red > 200 && green > 200 && blue > 200 ? "white" : red > blue ? "red" : "blue"
        }
        // The square is from 20 to 60, and its shadow from 35 to 75.
        #expect([color(40, 40), color(70, 50), color(50, 70), color(70, 25), color(10, 10)] == ["blue", "red", "red", "white", "white"])
        // Each view of a stack has one.
        #expect([color(10, 90), color(10, 140), color(40, 140), color(70, 140)] == ["blue", "red", "white", "red"])
        // With a background it is that of the whole.
        #expect([color(40, 200), color(70, 210), color(10, 170)] == ["blue", "white", "white"])
    }

    // Measured in SwiftUI on macOS 27.
    @Test("A control in a larger frame keeps its size and its look, and the frame's color is around it")
    func liveControlsInLargeFrames() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        struct Page: View {
            @State var number = 1
            var body: some View {
                HStack(spacing: 0) {
                    ForEach([false, true], id: \.self) { isFramed in
                        VStack(spacing: 0) {
                            if isFramed {
                                Group { controls }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.red)
                            } else {
                                controls
                            }
                        }
                    }
                }
            }
            @ViewBuilder var controls: some View {
                Button("Press") {}
                Menu("Menu") { Button("One") {} }
                Picker("Number", selection: $number) { Text("1").tag(1); Text("2").tag(2) }.labelsHidden().pickerStyle(.segmented)
                Stepper("Step", value: $number).labelsHidden()
                ProgressView()
            }
        }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Page())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 600, height: 500) {
            for _ in 0..<20 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(10))
            }
            for kind in [WidgetKind.button, .menu, .picker, .stepper, .progress] {
                let two = backend.liveWidgets.filter { $0.value.kind == kind && $0.value.properties.title != "One" }.keys.sorted { $0.rawValue < $1.rawValue }
                guard two.count == 2 else { Issue.record("\(kind): \(two.count)"); continue }
                let (own, framed) = (backend.livePlace(of: two[0]), backend.livePlace(of: two[1]))
                #expect(abs(own.height - framed.height) <= 1, "\(kind): \(own) \(framed)")
                #expect(abs(framed.midX - 450) < 80, "\(kind): \(framed)")
            }
        }
    }

    @Test("A gauge is as wide as the room it has, also below its label")
    @MainActor
    func liveGaugeWidth() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        struct Page: View {
            var body: some View {
                VStack(spacing: 0) {
                    Gauge(value: 0.4) { Text("Fuel") }
                    Gauge(value: 0.4) { Text("In a large frame") }.frame(maxWidth: .infinity, maxHeight: .infinity)
                    HStack { Text("Beside"); Gauge(value: 0.4) { EmptyView() } }
                    Gauge(value: 0.4) { Text("Narrow") }.frame(width: 200)
                }
            }
        }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Page())
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 600, height: 400) {
            for _ in 0..<20 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(10))
            }
            let widths = backend.liveWidgets.filter { $0.value.kind == .gauge }.keys.sorted { $0.rawValue < $1.rawValue }
                .map { backend.livePlace(of: $0).width }
            guard widths.count == 4 else { Issue.record("\(widths)"); return }
            #expect(widths[0] == 600 && widths[1] == 600 && widths[3] == 200, "\(widths)")
            #expect(widths[2] > 500 && widths[2] < 600, "\(widths)")
            let cut = backend.liveWidgets.filter { $0.value.kind == .text }.keys.filter { backend.livePlace(of: $0).width < 20 }
            #expect(cut.isEmpty)
        }
    }

    @Test("A text has room for its smallest number of lines, in its own font, and stands at the top of it")
    @MainActor
    func reservedLines() throws {
        let session = GTK4HarnessSession(title: "LinesProbe", width: 400, height: 500)
        defer { session.close() }
        guard session.backend.isLiveDisplayActive else { return }
        session.mountAndPresent(VStack {
            Text(verbatim: "one").font(.title).lineLimit(1)
            Text(verbatim: "three").font(.title).lineLimit(3, reservesSpace: true)
            Text(verbatim: "two").font(.title).lineLimit(2...)
            VStack { Text(verbatim: "in") }.font(.title).lineLimit(2...4)
        })
        session.pump(ticks: 10)
        func height(_ text: String) throws -> Double {
            let handle = try #require(session.backend.liveWidgets.first { $0.value.properties.text == text }?.key)
            return session.backend.liveSize(of: handle).height
        }
        let line = try height("one")
        #expect(try abs(height("three") - 3 * line) <= 2 && abs(height("two") - 2 * line) <= 2 && abs(height("in") - 2 * line) <= 2, "\(line)")
    }

    @Test("A field with several lines grows with its text between its limits, and wraps")
    @MainActor
    func growingField() throws {
        let session = GTK4HarnessSession(title: "GrowProbe", width: 300, height: 700)
        defer { session.close() }
        guard session.backend.isLiveDisplayActive else { return }
        let long = String(repeating: "many words ", count: 12)
        session.mountAndPresent(VStack {
            TextField("0", text: .constant("one"))
            TextField("1", text: .constant(""), axis: .vertical)
            TextField("2", text: .constant("a\nb\nc"), axis: .vertical)
            TextField("3", text: .constant("a\nb\nc\nd\ne"), axis: .vertical).lineLimit(2...4)
            TextField("4", text: .constant("a"), axis: .vertical).lineLimit(2...4)
            TextField("5", text: .constant(long), axis: .vertical)
            TextField("6", text: .constant("a\nb"), axis: .vertical).font(.largeTitle)
            ScrollView { TextField("7", text: .constant("a\nb\nc"), axis: .vertical).frame(maxWidth: 200) }
        })
        session.pump(ticks: 20)
        let heights = try (0...7).map { index in
            let handle = try #require(session.backend.liveWidgets.first { $0.value.properties.placeholder == "\(index)" }?.key)
            return session.backend.liveSize(of: handle).height
        }
        let one = heights[1], line = (heights[2] - one) / 2
        #expect(abs(heights[0] - one) <= 3 && line > 12 && line < 30, "\(heights)")
        #expect(abs(heights[3] - one - 3 * line) <= 2 && abs(heights[4] - one - line) <= 2, "\(heights)")
        #expect(heights[5] > one + 2 * line && heights[6] > one + 2 * line && heights[7] == heights[2], "\(heights)")
    }

    @Test("A plain text editor over a view is no higher than that, also with a greatest width")
    @MainActor
    func lowEditor() throws {
        let session = GTK4HarnessSession(title: "EditorProbe", width: 300, height: 300)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        session.mountAndPresent(VStack {
            Color.red.frame(width: 200, height: 24).overlay { TextEditor(text: .constant("words")).textEditorStyle(.plain) }
            List { Text(verbatim: "row") }.frame(maxWidth: 250)
            Color.red.frame(width: 200, height: 24).overlay { TextEditor(text: .constant("more words")).textEditorStyle(.plain).frame(maxWidth: 150) }
        })
        session.pump(ticks: 10)
        let editors = backend.liveWidgets.filter { $0.value.kind == .textEditor }.keys.sorted { $0.rawValue < $1.rawValue }
        #expect(editors.map { backend.liveSize(of: $0).height } == [24, 24])
        #expect(abs(backend.liveSize(of: try #require(editors.last)).width - 150) <= 1)
    }

    @Test("What reaches beyond a scroll view shows with .scrollClipDisabled(), and only then")
    @MainActor
    func scrollClip() throws {
        for shows in [false, true] {
            let session = GTK4HarnessSession(title: "ClipProbe", width: 300, height: 200)
            defer { session.close() }
            guard session.backend.isLiveDisplayActive else { return }
            session.mountAndPresent(ZStack {
                Color.white
                ScrollView(.horizontal) { Color.red.frame(width: 60, height: 40).offset(y: 40) }
                    .scrollClipDisabled(shows)
                    .frame(width: 60, height: 40)
            }.accessibilityIdentifier("page"))
            session.pump(ticks: 10)
            let page = try #require(session.backend.currentRoot)
            let color = try #require(session.backend.liveColor(of: page, x: 0.5, y: 0.7))
            #expect((color & 0xFF00 < 0x8000) == shows, "\(shows): \(String(color, radix: 16))")
        }
    }

    @Test("A stepper shows views as its label, until it is hidden")
    @MainActor
    func stepperLabels() throws {
        struct Steppers: View {
            var hides = false
            var body: some View {
                VStack(alignment: .leading) {
                    Stepper(value: .constant(2), in: 1...9) { Label("Copies", systemImage: "star").accessibilityIdentifier("one") }
                        .labelsVisibility(hides ? .hidden : .automatic)
                    Stepper(value: .constant(2), in: 1...8) {
                        Text("Pages")
                        Text("On both sides")
                    }
                    Stepper(value: .constant(2), in: 1...7) { EmptyView() }
                }
            }
        }
        let session = GTK4HarnessSession(title: "StepperProbe", width: 400, height: 300)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        session.mountAndPresent(Steppers())
        session.pump(ticks: 10)
        func handle(_ matches: (WidgetDescriptor) -> Bool) throws -> WidgetHandle { try unwrapped(backend.liveWidgets.first { matches($0.value) }?.key) }
        func width(_ upper: Double) throws -> Double {
            let stepper = try handle { $0.kind == .stepper && $0.properties.rangeUpper == upper }
            return backend.liveSize(of: stepper).width
        }
        for text in ["Copies", "Pages", "On both sides"] {
            let size = try (backend.liveSize(of: handle { $0.properties.text == text }))
            #expect(size.width > 20 && size.height > 8, "\(text): \(size)")
        }
        let first = try (backend.livePlace(of: handle { $0.properties.text == "Pages" }))
        let second = try (backend.livePlace(of: handle { $0.properties.text == "On both sides" }))
        #expect(second.minY > first.minY && second.minX == first.minX, "more texts say more about the first, below it")
        let bare = try width(7)
        #expect(try width(9) > bare + 30)

        session.reconciler.update(Steppers(hides: true))
        session.pump(ticks: 10)
        #expect(try width(9) == bare, "a hidden label leaves no gap")
    }

    @Test("The app's own font is used by its name")
    @MainActor
    func ownFont() throws {
        let path = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("AndroidDevice/TepBlocks.ttf").path
        let bytes = try #require(FileManager.default.contents(atPath: path))
        AppFonts.files.append(try #require(AppFonts.read([UInt8](bytes), path: path)))
        let session = GTK4HarnessSession(title: "FontProbe", width: 500, height: 400)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        // Each letter is a block as wide as it is high.
        let font = Font.custom("Tep Blocks", fixedSize: 30)
        session.mountAndPresent(VStack(alignment: .leading) {
            Text("text").font(font)
            Text("\(Text("part").font(font))")
            Button("abcd") {}.font(.custom("TepBlocks-Regular", fixedSize: 30)).buttonStyle(.plain)
            Text("iiii").font(.custom("No Such Font", fixedSize: 30))
            Canvas { context, _ in context.draw(Text("ab").font(font), at: .zero, anchor: .topLeading) }
                .frame(width: 100, height: 30).accessibilityIdentifier("canvas")
        })
        session.pump(ticks: 20)
        func handle(_ matches: (WidgetProperties) -> Bool) throws -> WidgetHandle { try #require(backend.liveWidgets.first { matches($0.value.properties) }?.key) }
        for text in ["text", "part"] {
            let size = try backend.liveSize(of: handle { $0.text == text })
            #expect(abs(size.width - 120) <= 1 && abs(size.height - 30) <= 1, "\(text): \(size)")
        }
        #expect(try abs(backend.liveSize(of: handle { $0.title == "abcd" }).width - 120) <= 2)
        #expect(try backend.liveSize(of: handle { $0.text == "iiii" }).width < 60)
        let canvas = try handle { $0.accessibilityIdentifier == "canvas" }
        let drawn = try #require(backend.liveColor(of: canvas, x: 0.55, y: 0.5)), empty = try #require(backend.liveColor(of: canvas, x: 0.65, y: 0.5))
        #expect(drawn & 0xFF < 0x60 && empty & 0xFF > 0xC0, "\(String(drawn, radix: 16)) \(String(empty, radix: 16))")
    }

    @Test("What is in a field is in its font")
    @MainActor
    func fieldFonts() throws {
        let session = GTK4HarnessSession(title: "FieldFontProbe", width: 600, height: 900)
        defer { session.close() }
        let backend = session.backend
        guard backend.isLiveDisplayActive else { return }
        func fields(_ font: Font?) -> some View {
            VStack(alignment: .leading) {
                TextField("field", text: .constant("abc"))
                SecureField("secret", text: .constant("abc"))
                TextField("tall", text: .constant("abc"), axis: .vertical)
                TextEditor(text: .constant("abc")).frame(height: 100)
            }
            .font(font)
        }
        session.mountAndPresent(fields(nil))
        session.pump(ticks: 20)
        func heights() -> [String: Double] {
            var all: [String: Double] = [:]
            for (handle, widget) in backend.liveWidgets where [.textField, .secureField, .textEditor].contains(widget.kind) {
                all["\(widget.kind) \(widget.properties.placeholder ?? "") \(widget.properties.title ?? "")"] = Double(backend.liveSize(of: handle).height)
            }
            return all
        }
        let usual = heights()
        session.reconciler.update(fields(.system(size: 40)))
        session.pump(ticks: 20)
        let large = heights()
        for field in usual.keys where field != "textEditor  " { // that one has a fixed height
            #expect(large[field, default: 0] > usual[field, default: 0] + 10, "\(field): \(large)")
        }
        session.reconciler.update(fields(nil))
        session.pump(ticks: 20)
        #expect(usual.count == 4 && heights() == usual)
    }

    @Test("The cells of a grid line up by guides of the app's, in their column and row")
    func liveGridGuides() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        let alignment = Alignment(horizontal: HorizontalAlignment(Mark.self), vertical: VerticalAlignment(Middle.self))
        reconciler.mount(VStack {
            Grid(alignment: alignment, horizontalSpacing: 10, verticalSpacing: 10) {
                GridRow {
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("0")
                    Color.blue.frame(width: 100, height: 60).accessibilityIdentifier("1")
                }
                GridRow {
                    Color.red.frame(width: 80, height: 20).accessibilityIdentifier("2")
                    Color.blue.frame(width: 60, height: 20).accessibilityIdentifier("3")
                }
            }
        })
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 400, height: 300) {
            for _ in 0..<60 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            let cells = (0..<4).compactMap { cell in
                backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "\(cell)" }.map { backend.livePlace(of: $0.key) }
            }
            guard cells.count == 4 else { Issue.record("\(cells.count) cells"); return }
            let places = cells.map { [Int(($0.minX - cells[2].minX).rounded()), Int(($0.minY - cells[1].minY).rounded())] }
            #expect(places == [[30, 20], [90, 0], [0, 70], [120, 70]])
        }
    }

    @Test("Labels-hidden switch toggles keep natural switch width and align flush trailing beside spacers")
    func liveLabelsHiddenTogglesAlignFlushTrailing() async throws {
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(
            VStack(spacing: 8) {
                HStack {
                    Text(verbatim: "One")
                    Spacer()
                    Toggle("", isOn: .constant(false)).labelsHidden().accessibilityIdentifier("t1")
                }
                HStack {
                    Text(verbatim: "A much longer row title")
                    Spacer()
                    Toggle("", isOn: .constant(true)).labelsHidden().accessibilityIdentifier("t2")
                }
            }
            .padding(16)
            .frame(width: 340)
        )
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 360, height: 180) {
            for _ in 0..<40 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            let r1 = backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "t1" }.map { backend.livePlace(of: $0.key) }
            let r2 = backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "t2" }.map { backend.livePlace(of: $0.key) }
            guard let r1, let r2 else { Issue.record("missing toggles"); return }
            #expect(abs(r1.minX - r2.minX) <= 2, "t1=\(r1) t2=\(r2)")
            #expect(abs(r1.maxX - r2.maxX) <= 2, "t1=\(r1) t2=\(r2)")
            #expect(r1.width < 80 && r2.width < 80, "expected compact switch width, got t1=\(r1) t2=\(r2)")
        }
    }

    @Test("Custom layout top-anchored expanding ViewThatFits stays within container bounds")
    func liveCustomLayoutExpandingChildStaysWithinBounds() async throws {
        struct TopOverBar: Layout {
            func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
                proposal.replacingUnspecifiedDimensions()
            }
            func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
                guard subviews.count == 2 else { return }
                let wanted = subviews[1].sizeThatFits(.init(width: bounds.width, height: nil)).height
                let barHeight = min(wanted, max(0, bounds.height - 260))
                let topSize = subviews[0].sizeThatFits(.init(width: bounds.width, height: bounds.height - barHeight))
                subviews[0].place(at: .init(x: bounds.midX, y: bounds.minY), anchor: .top, proposal: .init(topSize))
                subviews[1].place(
                    at: .init(x: bounds.midX, y: bounds.minY + topSize.height),
                    anchor: .top,
                    proposal: .init(width: bounds.width, height: barHeight)
                )
            }
        }
        let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
        guard backend.isLiveDisplayActive else { return }
        let reconciler = Reconciler(backend: backend)
        let bar = VStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    Text(verbatim: "Left").accessibilityIdentifier("bar-left")
                    Spacer(minLength: 8)
                    Text(verbatim: "Middle")
                    Spacer(minLength: 8)
                    Text(verbatim: "Right").accessibilityIdentifier("bar-right")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            HStack {
                Text(verbatim: "Status line")
                Spacer()
            }
            .padding(.vertical, 6)
            Text(verbatim: "Extra line to force scrolling")
                .padding(.vertical, 6)
        }
        reconciler.mount(
            HStack(spacing: 0) {
                TopOverBar {
                    Color.blue.frame(maxWidth: .infinity, maxHeight: .infinity)
                    ViewThatFits(in: .vertical) {
                        bar
                        ScrollView(.vertical) { bar }
                    }
                }
                Color.gray.frame(width: 200)
            }
            .frame(width: 680, height: 320)
        )
        defer { reconciler.unmount() }
        await backend.withLiveTestWindow(width: 720, height: 360) {
            for _ in 0..<60 {
                GTK4MainQueueBridge.iteratePendingMainLoopEvents()
                reconciler.flushIfNeeded()
                try? await Task.sleep(for: .milliseconds(17))
            }
            let left = backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "bar-left" }.map { backend.livePlace(of: $0.key) }
            let right = backend.liveWidgets.first { $0.value.properties.accessibilityIdentifier == "bar-right" }.map { backend.livePlace(of: $0.key) }
            guard let left, let right else { Issue.record("missing bar endpoints"); return }
            #expect(left.minX < 80, "leading label shifted too far right: left=\(left) right=\(right)")
            #expect(right.maxX <= 510, "trailing label overflowed container: left=\(left) right=\(right)")
            #expect(right.minX > left.maxX + 200, "bar did not span container width: left=\(left) right=\(right)")
        }
    }
}
#endif
