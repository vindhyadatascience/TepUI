#if canImport(AppKit)
import AppKit
#endif
import Foundation
import TepCore
import TepWinUI

// Pages whose texts say what came of an input, for the checks "inputs", "paths" and "settings".

private struct DemoTopicKey: FocusedValueKey { typealias Value = String }
private struct DemoCountKey: FocusedValueKey { typealias Value = Binding<Int> }

extension FocusedValues {
    fileprivate var demoTopic: String? {
        get { self[DemoTopicKey.self] }
        set { self[DemoTopicKey.self] = newValue }
    }
    fileprivate var demoCount: Binding<Int>? {
        get { self[DemoCountKey.self] }
        set { self[DemoCountKey.self] = newValue }
    }
}

private func demoDate(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
    Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: day, hour: hour, minute: minute))!
}

private struct InputsDemoView: View {
    @State private var secret = ""
    @State private var sent = "nothing"
    @State private var date = demoDate(14, 9, 30)
    @State private var free = demoDate(14, 9, 30)
    @State private var color = Color(red: 1, green: 0, blue: 0)
    @State private var days: Set<DateComponents> = [DateComponents(year: 2026, month: 3, day: 14)]

    private func text(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.month, .day, .hour, .minute], from: date)
        return "\(c.month!)/\(c.day!) \(c.hour!):\(c.minute!)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(verbatim: "Secret \(secret), sent \(sent)")
                SecureField("Password", text: $secret).onSubmit { sent = secret }
                Text(verbatim: "Meeting \(text(date)), any \(text(free))")
                DatePicker("Meeting", selection: $date, in: demoDate(5, 8)...demoDate(25, 18))
                DatePicker("Any day", selection: $free, displayedComponents: .date)
                DatePicker("Any time", selection: $free, displayedComponents: .hourAndMinute)
                Button("Next day") { date += 86_400 }
                Text(verbatim: "Color \(color.value == Color(red: 0, green: 0, blue: 1).value ? "blue" : color.value == Color(red: 1, green: 0, blue: 0).value ? "red" : "other")")
                ColorPicker("Ink", selection: $color, supportsOpacity: false)
                Button("Red again") { color = Color(red: 1, green: 0, blue: 0) }
                Text(verbatim: "Days \(days.compactMap(\.day).sorted().map(String.init).joined(separator: " "))")
                MultiDatePicker("Days off", selection: $days).frame(width: 320)
            }
            .padding(16)
        }
    }
}

@_cdecl("tepui_demo_create_winui_inputs_session")
public func tepui_demo_create_winui_inputs_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { InputsDemoView() } } ?? 0
}

/// Fields with several lines, and texts that keep room for some.
private struct GrowingFieldsDemoView: View {
    @State private var note = ""
    @State private var draft = ""
    @State private var sent = "nothing"

    /// A text, and one right under the room it has.
    private func room(_ name: String, @ViewBuilder _ text: (Text) -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            text(Text(verbatim: name))
            Text(verbatim: "under \(name)")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: "Note \(note.split(separator: "\n", omittingEmptySubsequences: false).count)")
            TextField("Note", text: $note, axis: .vertical).lineLimit(2...4).accessibilityIdentifier("note")
            HStack {
                ForEach([2, 3, 4, 6], id: \.self) { count in
                    Button("Write \(count)") { note = (1...count).map { "Line \($0)" }.joined(separator: "\n") }
                }
            }
            Text(verbatim: "Draft \(draft.replacingOccurrences(of: "\n", with: "|")), sent \(sent)")
            TextField("Draft", text: $draft, axis: .vertical)
                .onSubmit { sent = draft.replacingOccurrences(of: "\n", with: "|") }
                .accessibilityIdentifier("draft")
            HStack(alignment: .top, spacing: 20) {
                room("One") { $0 }
                room("Short") { $0.lineLimit(2, reservesSpace: true) }
                room("Two\nlines") { $0.lineLimit(2, reservesSpace: true) }
                room("Large") { $0.font(.title).lineLimit(2...) }
                room("Large\ntwo") { $0.font(.title).lineLimit(2...) }
                room("Framed") { $0.lineLimit(2, reservesSpace: true).frame(minHeight: 100) }
            }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_growing_fields_session")
public func tepui_demo_create_winui_growing_fields_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { GrowingFieldsDemoView() } } ?? 0
}

/// Fonts by their names: "Tep Blocks" is a file of the app's, in which each letter is a block as wide as it is high.
private struct FontsDemoView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: "text").font(.custom("Tep Blocks", size: 30))
            Text(verbatim: "bold").font(.custom("tepblocks-regular", size: 30))
            Text("\(Text(verbatim: "part").font(.custom("Tep Blocks", fixedSize: 30)))s")
            Button("press") {}.font(.custom("Tep Blocks", size: 30)).buttonStyle(.plain)
            Text(verbatim: "Hamburg").font(.custom("Georgia", size: 30))
            Text(verbatim: "Hamburg s").font(.custom("No Such Font", size: 30))
            Text(verbatim: "narrow").font(.system(size: 30)).fontWidth(.condensed)
            Text(verbatim: "narrower").font(.system(size: 30).width(.compressed))
            Text("\(Text(verbatim: "narr").fontWidth(.compressed))ow").font(.system(size: 30))
            Canvas { context, _ in context.draw(Text(verbatim: "ab").font(.custom("Tep Blocks", fixedSize: 30)), at: .zero, anchor: .topLeading) }
                .frame(width: 100, height: 30).accessibilityIdentifier("drawn")
            HStack(alignment: .top, spacing: 16) {
                Text(verbatim: "usual\nlines").font(.body)
                Text(verbatim: "loose\nlines").font(.body.leading(.loose))
                Text(verbatim: "tight\nlines").font(.body.leading(.tight))
                Text(verbatim: "spaced\nlines").font(.body).lineSpacing(2)
                Text(verbatim: "Capitals").font(.body.smallCaps())
            }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_fonts_session")
public func tepui_demo_create_winui_fonts_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { FontsDemoView() } } ?? 0
}

/// Sheets with a height of the app's, and one with parts of the screen only.
private struct SheetHeightsDemoView: View {
    @State private var isLow = false
    @State private var isHalf = false
    @State private var isTall = false
    @State private var isSized = false
    @State private var sizing = "form"

    @ViewBuilder private var sized: some View {
        let content = VStack {
            Text(verbatim: "In the sized sheet")
            Button("As a page") { sizing = "page" }
            Button("As its content") { sizing = "fitted" }
            Button("As usual") { sizing = "automatic" }
            Button("Close sized") { isSized = false }
        }
        switch sizing {
        case "form": content.presentationSizing(.form)
        case "page": content.presentationSizing(.page.fitted(horizontal: false, vertical: true))
        case "fitted": content.presentationSizing(.fitted)
        default: content.presentationSizing(.automatic)
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            Button("Show low") { isLow = true }
            Button("Show half") { isHalf = true }
            Button("Show sized") { isSized = true }
        }
        .sheet(isPresented: $isSized) { sized }
        .sheet(isPresented: $isLow) {
            VStack {
                Text(verbatim: "In the low sheet")
                Button("Change height") { isTall.toggle() }
                Button("Close low") { isLow = false }
            }
            .presentationDetents([.medium, .height(isTall ? 5000 : 320)])
        }
        .sheet(isPresented: $isHalf) {
            VStack {
                Text(verbatim: "In the half sheet")
                Button("Close half") { isHalf = false }
            }
            .presentationDetents([.medium, .large])
        }
    }
}

@_cdecl("tepui_demo_create_winui_sheet_heights_session")
public func tepui_demo_create_winui_sheet_heights_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { SheetHeightsDemoView() } } ?? 0
}

/// Pictures and colors of an asset catalog, which the harness writes: a picture with two pixels to a point that is blue in the
/// dark and green otherwise, and a color in a folder with a name of its own.
private struct AssetCatalogDemoView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image("Harness Logo").accessibilityIdentifier("light").environment(\.colorScheme, .light)
            Image("Harness Logo").accessibilityIdentifier("dark").environment(\.colorScheme, .dark)
            Image("Harness Logo").resizable().frame(width: 60, height: 30).accessibilityIdentifier("stretched").environment(\.colorScheme, .light)
            Color("Brand/Warm").frame(width: 40, height: 40).accessibilityIdentifier("color")
        }
    }
}

@_cdecl("tepui_demo_create_winui_asset_catalog_session")
public func tepui_demo_create_winui_asset_catalog_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { AssetCatalogDemoView() } } ?? 0
}

private struct MenuExtraDemoApp: App {
    @State private var isInserted = true
    @State private var poured = 0
    @State private var isHot = false
    @State private var size = 0

    var body: some Scene {
        WindowGroup("Extra") {
            VStack {
                Text(verbatim: "Poured \(poured)")
                Text(verbatim: "\(isHot ? "Hot" : "Cold"), size \(size)")
                Toggle("Show the extra", isOn: $isInserted)
            }
            .padding(16)
        }
        .commands { CommandMenu("Tools") { Button("Boil") {} } }
        Window("Cups", id: "cups") { Text(verbatim: "Cups") }
        MenuBarExtra("Kettle", systemImage: "cup.and.saucer", isInserted: $isInserted) {
            Button("Pour") { poured += 1 }
            Toggle("Hot", isOn: $isHot)
            Divider()
            Picker("Size", selection: $size) {
                Text("Small").tag(0)
                Text("Large").tag(1)
            }
            Menu("More") { Button("Drain & Clean") { poured = 0 } }
            Button("Off") {}.disabled(true)
        }
        MenuBarExtra("Timer", systemImage: "timer") { Text(verbatim: "Three minutes") }
            .menuBarExtraStyle(.window)
    }
}

@_cdecl("tepui_demo_create_winui_menu_extra_session")
public func tepui_demo_create_winui_menu_extra_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(MenuExtraDemoApp()) } ?? 0
}

/// Pictures with caps and tiles, sharp ones, templates, and one that changes like an animation. In the first ones green says the column and red the row of the image.
private struct PictureModesDemoView: View {
    @State private var isTiled = true
    @State private var isRed = true
    @State private var isTemplate = true

    private func numbered(_ scale: Int) -> Image {
        var data = Data()
        for y in 0..<12 * scale { for x in 0..<12 * scale { data.append(contentsOf: [UInt8(20 * (y / scale)), UInt8(20 * (x / scale)), 0, 255]) } }
        return Image(decorativeRGBA: data, width: 12 * scale, height: 12 * scale, scale: CGFloat(scale)).interpolation(.none)
    }

    /// 20 x 20, blue in the left half and clear in the right one.
    private var half: Image {
        picture((0..<400).flatMap { $0 % 20 < 10 ? [0, 0, 255, 255] : [0, 0, 0, 0] })
    }

    /// 20 x 20, from a `CGImage`.
    private func picture(_ rgba: [UInt8]) -> Image {
        guard let provider = CGDataProvider(data: Data(rgba) as CFData), let image = CGImage(
            width: 20, height: 20, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 80, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), provider: provider,
            decode: nil, shouldInterpolate: true, intent: .defaultIntent
        ) else { return Image(systemName: "photo") }
        return Image(decorative: image, scale: 1)
    }

    var body: some View {
        let image = numbered(1), caps = EdgeInsets(top: 2, leading: 3, bottom: 4, trailing: 5)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                image.resizable(resizingMode: .tile).frame(width: 30, height: 20).accessibilityIdentifier("tile")
                numbered(2).resizable(capInsets: caps, resizingMode: .tile).frame(width: 30, height: 20).accessibilityIdentifier("both")
                image.resizable(capInsets: caps).frame(width: 30, height: 20).accessibilityIdentifier("caps")
                image.resizable().scaledToFit().frame(width: 60, height: 36).accessibilityIdentifier("sharp")
                Rectangle().fill(ImagePaint(image: image, scale: 2)).frame(width: 30, height: 20).accessibilityIdentifier("paint")
                image.resizable(capInsets: isTiled ? caps : EdgeInsets(), resizingMode: isTiled ? .tile : .stretch).interpolation(isTiled ? .none : .high)
                    .frame(width: 30, height: 20).accessibilityIdentifier("changing")
            }
            HStack {
                half.renderingMode(.template).foregroundStyle(isRed ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
                    .accessibilityIdentifier("colored")
                half.renderingMode(isTemplate ? .template : .original).accessibilityIdentifier("plain")
                half.resizable(resizingMode: .tile).renderingMode(.template).foregroundStyle(Color(red: 1, green: 0, blue: 0))
                    .frame(width: 60, height: 20).accessibilityIdentifier("tiledTemplate")
                Image("tepui-styled").resizable().renderingMode(.template).foregroundStyle(Color(red: 1, green: 0, blue: 0))
                    .frame(width: 40, height: 40).accessibilityIdentifier("vector")
                Button {} label: { half.renderingMode(.template).accessibilityIdentifier("inButton") }.buttonStyle(.borderedProminent)
                Button {} label: { half.renderingMode(.template).accessibilityIdentifier("inDisabled") }.buttonStyle(.borderedProminent).disabled(!isRed)
            }
            HStack {
                let smooth = image.interpolation(.high).resizable()
                smooth.scaledToFit().frame(width: 60, height: 36).accessibilityIdentifier("fitted")
                smooth.scaledToFill().frame(width: 60, height: 36).clipped().accessibilityIdentifier("filled")
                smooth.aspectRatio(2, contentMode: .fit).frame(width: 60, height: 36).accessibilityIdentifier("ratio")
                picture((0..<400).flatMap { _ in isRed ? [255, 0, 0, 255] : [0, 0, 255, 255] }).accessibilityIdentifier("frame")
            }
            Button("Change") { isTiled.toggle(); isRed.toggle(); isTemplate.toggle() }
        }
    }
}

@_cdecl("tepui_demo_create_winui_picture_modes_session")
public func tepui_demo_create_winui_picture_modes_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { PictureModesDemoView() } } ?? 0
}

/// A sheet and a popover that only the app closes, until a switch in them says otherwise.
private struct HeldSheetsDemoView: View {
    @State private var showsSheet = false
    @State private var showsPopover = false
    @State private var showsAskingSheet = false
    @State private var isHeld = true
    @State private var dismissals = 0

    var body: some View {
        VStack(spacing: 12) {
            Text("Dismissed \(dismissals)")
            Button("Open held sheet") { isHeld = true; showsSheet = true }
                .sheet(isPresented: $showsSheet, onDismiss: { dismissals += 1 }) {
                    VStack(spacing: 12) {
                        Text("Held sheet")
                        Button("Let go") { isHeld = false }
                        Button("Close it") { showsSheet = false }
                    }
                    .padding()
                    .interactiveDismissDisabled(isHeld)
                }
            Button("Open asking sheet") { showsAskingSheet = true }
                .sheet(isPresented: $showsAskingSheet, onDismiss: { dismissals += 1 }) {
                    Text("Asking sheet")
                        .padding()
                        .dismissalConfirmationDialog("Discard the draft?", shouldPresent: true) {
                            Button("Discard", role: .destructive) {}
                            Button("Keep editing", role: .cancel) {}
                        }
                }
            Button("Open held popover") { isHeld = true; showsPopover = true }
                .popover(isPresented: $showsPopover) {
                    VStack(spacing: 12) {
                        Text("Held popover").interactiveDismissDisabled(isHeld)
                        Button("Let go") { isHeld = false }
                    }
                    .padding()
                }
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_heldsheets_session")
public func tepui_demo_create_winui_heldsheets_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { HeldSheetsDemoView() } } ?? 0
}

/// Every kind of control in a frame with more room than it needs.
private struct FramedControlsDemoView: View {
    @State private var name = "Name"
    @State private var amount = 0.5
    @State private var count = 2
    @State private var isOn = true
    @State private var choice = 1
    @State private var date = Date(timeIntervalSince1970: 1_700_000_000)
    @State private var color = Color(red: 0.2, green: 0.4, blue: 0.9)

    private func room(_ id: String, _ control: some View) -> some View {
        control.accessibilityIdentifier(id)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.gray.opacity(0.2))
    }

    private var picker: some View {
        Picker("Choice", selection: $choice) {
            Text("One").tag(1)
            Text("Two").tag(2)
        }
        .labelsHidden()
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                room("room.button", Button("Button") {})
                room("room.prominent", Button("Prominent") {}.buttonStyle(.borderedProminent))
                room("room.plain", Button("Plain") {}.buttonStyle(.plain))
                room("room.toggle", Toggle("Toggle", isOn: $isOn).labelsHidden())
            }
            HStack(spacing: 4) {
                room("room.menu", picker.pickerStyle(.menu))
                room("room.segmented", picker.pickerStyle(.segmented))
                room("room.stepper", Stepper("Count", value: $count, in: 0...9))
                room("room.date", DatePicker("Date", selection: $date, displayedComponents: .date).labelsHidden())
            }
            HStack(spacing: 4) {
                room("room.field", TextField("Field", text: $name))
                room("room.slider", Slider(value: $amount))
                room("room.spinner", ProgressView())
                room("room.bar", ProgressView(value: 0.4))
            }
            HStack(spacing: 4) {
                room("room.link", Link("Link", destination: URL(string: "https://example.com")!))
                room("room.actions", Menu("Actions") { Button("First") {} })
                room("room.color", ColorPicker("Color", selection: $color).labelsHidden())
                room("room.gauge", Gauge(value: 0.4) { Text("Gauge") })
            }
            HStack(spacing: 4) {
                Button("Corner") {}.accessibilityIdentifier("room.corner")
                    .frame(width: 200, height: 80, alignment: .bottomTrailing).background(Color.gray.opacity(0.2))
                Button("Tall") {}.accessibilityIdentifier("room.tall")
                    .frame(height: 80).background(Color.gray.opacity(0.2))
                Button { } label: { Text("Wide label").frame(maxWidth: .infinity) }.accessibilityIdentifier("room.wide")
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_framedcontrols_session")
public func tepui_demo_create_winui_framedcontrols_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { FramedControlsDemoView() } } ?? 0
}

/// Views turned in space, and one that a button turns over.
private struct TurnsDemoView: View {
    @State private var isOver = false
    @State private var pressed = 0

    private func plate(_ degrees: Double, _ x: CGFloat, _ y: CGFloat, anchor: UnitPoint = .center, name: String) -> some View {
        Color(red: 1, green: 0, blue: 0).frame(width: 100, height: 100)
            .rotation3DEffect(.degrees(degrees), axis: (x: x, y: y, z: 0), anchor: anchor)
            .background(Color(red: 0, green: 0, blue: 1)).padding(10).background(Color(red: 1, green: 1, blue: 1))
            .accessibilityElement(children: .contain).accessibilityIdentifier(name)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                plate(60, 0, 1, name: "sideways")
                plate(60, 1, 0, name: "back")
                plate(60, 0, 1, anchor: .leading, name: "door")
                plate(0, 0, 1, name: "flat")
            }
            plate(isOver ? 90 : 0, 0, 1, name: "turning")
            Button("Turn") { withAnimation(.linear(duration: 0.6)) { isOver.toggle() } }
            Button("Pressed \(pressed)") { pressed += 1 }.rotation3DEffect(.degrees(40), axis: (x: 0, y: 1, z: 0))
        }
    }
}

@_cdecl("tepui_demo_create_winui_turns_session")
public func tepui_demo_create_winui_turns_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TurnsDemoView() } } ?? 0
}

/// An app whose only menus come with its MenuBarExtra.
private struct LoneExtraDemoApp: App {
    @State private var isInserted = true
    @State private var poured = 0

    private struct Content: View {
        let poured: Int
        @Binding var isInserted: Bool
        @State private var text = ""
        @State private var count = 0

        var body: some View {
            VStack {
                Text(verbatim: "Poured \(poured)")
                TextField("Name", text: $text)
                Button("Count \(count)") { count += 1 }
                Toggle("Show the extra", isOn: $isInserted)
                Color(red: 1, green: 0, blue: 0).accessibilityIdentifier("rest")
            }
        }
    }

    var body: some Scene {
        WindowGroup("Alone") { Content(poured: poured, isInserted: $isInserted) }
        MenuBarExtra("Kettle", systemImage: "cup.and.saucer", isInserted: $isInserted) {
            Button("Pour") { poured += 1 }
        }
    }
}

@_cdecl("tepui_demo_create_winui_lone_extra_session")
public func tepui_demo_create_winui_lone_extra_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(LoneExtraDemoApp()) } ?? 0
}

private struct FieldFontsDemoView: View {
    @State private var text = "abcd"
    @State private var styled = AttributedString("Plain and ") + Self.bold + Self.part(" serif ", font: "Georgia") + Self.part("abcd", font: "Tep Blocks")
    @State private var hasFonts = true

    private static var bold: AttributedString {
        var part = AttributedString("bold")
        part.inlinePresentationIntent = .stronglyEmphasized
        return part
    }

    private static func part(_ text: String, font: String) -> AttributedString {
        var part = AttributedString(text)
        part[AttributeScopes.TepTextAttributes.FontAttribute.self] = .custom(font, size: 20)
        return part
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Title", text: $text).font(hasFonts ? .title : nil).accessibilityIdentifier("title")
            TextField("Code", text: $text).font(hasFonts ? .body.monospaced() : nil).accessibilityIdentifier("code")
            SecureField("Secret", text: $text).font(hasFonts ? .title : nil).accessibilityIdentifier("secret")
            VStack {
                TextField("Inside", text: $text).accessibilityIdentifier("inside")
                TextEditor(text: $text).frame(height: 60).accessibilityIdentifier("editor")
                TextEditor(text: $styled).frame(height: 60).accessibilityIdentifier("styled")
            }
            .font(hasFonts ? .system(size: 20, weight: .semibold).italic() : nil)
            TextField("Blocks", text: $text).font(hasFonts ? .custom("Tep Blocks", size: 20) : nil).accessibilityIdentifier("blocks")
            TextField("Usual", text: $text).accessibilityIdentifier("usual")
            TextField("Aligned", text: $text).multilineTextAlignment(.trailing).accessibilityIdentifier("aligned")
            List { TextField("Row", text: $text).accessibilityIdentifier("row") }
                .frame(height: 60)
                .searchable(text: $text, prompt: "Search")
                .frame(height: 130)
                .font(hasFonts ? .system(size: 20, weight: .semibold).italic() : nil)
            Button("Switch fonts") { hasFonts.toggle() }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_field_fonts_session")
public func tepui_demo_create_winui_field_fonts_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { FieldFontsDemoView() } } ?? 0
}

private struct FocusedPartDemoView: View {
    let topic: String
    @State private var count = 0
    @State private var text = ""

    var body: some View {
        HStack {
            TextField(topic, text: $text)
            Text(verbatim: "\(topic) \(count)")
        }
        .focusedValue(\.demoTopic, topic)
        .focusedValue(\.demoCount, $count)
    }
}

private struct FocusedReaderDemoView: View {
    @FocusedValue(\.demoTopic) private var topic
    @FocusedBinding(\.demoCount) private var count

    var body: some View {
        HStack {
            Text(verbatim: "At \(topic ?? "nothing"), count \(count ?? -1)")
            Button("Count here") { count? += 1 }.focusable(false)
        }
    }
}

private struct PathsDemoView: View {
    @State private var path = NavigationPath()
    @State private var names = ["Ada", "Ben", "Cleo"]
    @State private var refreshed = 0

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: "Depth \(path.count)")
                Button("Push two") { path.append(1); path.append("word") }
                Button("To the root") { path = NavigationPath() }
                NavigationStack(path: $path) {
                    NavigationLink("Number seven", value: 7)
                        .navigationDestination(for: Int.self) { Text(verbatim: "Number \($0)") }
                        .navigationDestination(for: String.self) { Text(verbatim: "String \($0)") }
                }
                .frame(height: 160)
                FocusedReaderDemoView()
                FocusedPartDemoView(topic: "Upper")
                FocusedPartDemoView(topic: "Lower")
            }
            .frame(width: 300)
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: "Refreshed \(refreshed), names \(names.joined(separator: " "))")
                List {
                    ForEach(names, id: \.self) { name in
                        Text(name).swipeActions {
                            Button("Remove", role: .destructive) { names.removeAll { $0 == name } }
                        }
                    }
                }
                .refreshable { refreshed += 1 }
                .frame(height: 200)
                NavigationView {
                    List { NavigationLink("Open tea") { Text("About tea") } }
                    Text("Choose a drink")
                }
                .frame(height: 240)
            }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_paths_session")
public func tepui_demo_create_winui_paths_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { PathsDemoView() } } ?? 0
}

/// The same views left to right and right to left, side by side.
private struct DirectionsDemoView: View {
    private struct Wedge: Shape {
        func path(in rect: CGRect) -> Path {
            Path { $0.move(to: .zero); $0.addLine(to: CGPoint(x: 0, y: rect.maxY)); $0.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY)); $0.closeSubpath() }
        }
    }

    private struct Half: View {
        let name: String
        @State private var tap = "none"
        @State private var left = CGFloat(0)
        @State private var isOn = true
        @State private var amount = 0.25
        @State private var shift = 0.0
        @State private var from = 0
        private static let picture = Data(
            base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAABAAAAAICAIAAAB/FOjAAAAAFklEQVR42mP4z8CAFeEQ/s8wqoEWGgClN3+BkZs1VQAAAABJRU5ErkJggg=="
        ).flatMap { UIImage(data: $0) } ?? UIImage()
        @State private var isShown = false
        @Environment(\.layoutDirection) private var direction

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("\(name) \(direction == .rightToLeft ? "right to left" : "left to right")")
                HStack { Text("\(name) first"); Text("\(name) second") }
                Text("\(name) end").frame(maxWidth: .infinity, alignment: .trailing)
                Text("\(name) padded")
                    .overlay(alignment: .trailing) { Color.pink.frame(width: 40, height: 16).clipShape(Wedge()).offset(x: 60) }
                    .overlay(alignment: .trailing) {
                        Text(verbatim: "■■■■").fixedSize().foregroundStyle(LinearGradient(colors: [.red, .blue], startPoint: .leading, endPoint: .trailing)).offset(x: 130)
                    }
                    .padding(.leading, 40)
                Text("\(name) offset").offset(x: 30)
                Color.gray.frame(width: 200, height: 40).overlay(alignment: .topLeading) { Text("\(name) over") }
                ZStack { Color.gray; Text("\(name) placed").position(x: 60, y: 20) }.frame(width: 200, height: 40)
                HStack {
                    Wedge().fill(.blue).frame(width: 40, height: 30)
                    Canvas { context, size in
                        context.fill(Path(CGRect(x: 0, y: 0, width: size.width / 4, height: size.height)), with: .color(.red))
                    }
                    .frame(width: 40, height: 30).background(Color.green).accessibilityIdentifier("\(name) canvas")
                    Canvas { context, size in
                        context.draw(Text("\(name)F"), at: CGPoint(x: size.width / 4, y: size.height / 2))
                    }
                    .frame(width: 60, height: 30).background(Color.yellow)
                    LinearGradient(colors: [.red, .blue], startPoint: .leading, endPoint: .trailing).frame(width: 40, height: 30)
                    Image(systemName: "arrow.right")
                    Image(systemName: "chevron.forward")
                }
                HStack(spacing: 0) {
                    Text("\(name) picture")
                    Image(uiImage: Self.picture).resizable().frame(width: 40, height: 20)
                }
                HStack(spacing: 0) {
                    Text("\(name) way")
                    Image(systemName: "chevron.forward").frame(width: 40, height: 20)
                    Image(systemName: "chevron.right").frame(width: 40, height: 20)
                }
                Text("\(name) tap \(tap) at \(Int(left.rounded()))")
                Color.orange.frame(width: 200, height: 30).accessibilityLabel("\(name) touch").onTapGesture { tap = "\(Int($0.x))" }
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minX } action: { left = $0 }
                Color.purple.frame(width: 40, height: 30).accessibilityLabel("\(name) drag").offset(x: shift)
                    .gesture(DragGesture().onChanged {
                        // An offset is mirrored, and how far a pointer moves isn't.
                        shift = $0.translation.width * (direction == .rightToLeft ? -1 : 1)
                        from = Int($0.startLocation.x)
                    })
                Text("\(name) from \(from)")
                Text("\(name) turned").overlay(alignment: .trailing) { Color.pink.frame(width: 40, height: 6).rotationEffect(.degrees(30)).offset(x: 60) }
                    .overlay(alignment: .trailing) { Color.pink.frame(width: 12, height: 12).transformEffect(CGAffineTransform(translationX: 20, y: 0)).offset(x: 130) }
                    .overlay(alignment: .trailing) { Color.pink.frame(width: 40, height: 6).transformEffect(CGAffineTransform(rotationAngle: 0.3)).offset(x: 210) }
                    .overlay(alignment: .trailing) {
                        Color.pink.frame(width: 40, height: 12).rotation3DEffect(.degrees(40), axis: (x: 0, y: 1, z: 0), anchor: .leading).offset(x: 270)
                    }
                Button("\(name) opens") { isShown = true }
                    .sheet(isPresented: $isShown) {
                        VStack(alignment: .leading) {
                            HStack { Text("\(name) one"); Text("\(name) two") }
                            Color(red: 0, green: 1, blue: 0).frame(width: 200, height: 150).rotation3DEffect(.degrees(40), axis: (x: 0, y: 1, z: 0))
                            Button("\(name) closes") { isShown = false }
                        }
                        .frame(width: 300)
                    }
                Toggle("\(name) switch", isOn: $isOn)
                Slider(value: $amount).frame(width: 200)
                ProgressView(value: 0.25).frame(width: 200)
                Grid { GridRow { Text("\(name) a"); Text("\(name) b") } }
                LazyVGrid(columns: [GridItem(.fixed(90)), GridItem(.fixed(90))]) { Text("\(name) c"); Text("\(name) d") }.frame(width: 200)
            }
            .frame(width: 340)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 40) {
            Half(name: "L").environment(\.layoutDirection, .leftToRight)
            Half(name: "R").environment(\.layoutDirection, .rightToLeft)
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_directions_session")
public func tepui_demo_create_winui_directions_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { DirectionsDemoView() } } ?? 0
}

/// The mouse's pointer over views, by `.pointerStyle`, `.pointerVisibility` and `NSCursor`.
private struct PointerStylesDemoView: View {
    @State private var hasStyle = true

    var body: some View {
        VStack(spacing: 24) {
            Text("Plain")
            Text("Link").pointerStyle(.link)
            HStack(spacing: 80) {
                Text("Left")
                Text("Right").pointerStyle(.rectSelection)
            }
            .pointerStyle(.columnResize)
            Text("Hidden").pointerVisibility(.hidden)
            Text("Hovered").onHover { $0 ? NSCursor.iBeam.push() : NSCursor.pop() }
            Text("Changing").pointerStyle(hasStyle ? .rowResize : nil)
            Button("Change") { hasStyle.toggle() }
        }
    }
}

@_cdecl("tepui_demo_create_winui_pointer_styles_session")
public func tepui_demo_create_winui_pointer_styles_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { PointerStylesDemoView() } } ?? 0
}

/// Windows that open again as the person left them, but for one.
private struct KeptWindowsDemoApp: App {
    private struct Main: View {
        @Environment(\.openWindow) private var openWindow
        var body: some View {
            VStack {
                Button("Open Kept") { openWindow(id: "kept") }
                Button("Open Fresh") { openWindow(id: "fresh") }
            }
        }
    }

    var body: some Scene {
        WindowGroup("Kept windows", id: "main") { Main() }
        Window("Kept Window", id: "kept") { Text("Kept").frame(maxWidth: .infinity, maxHeight: .infinity) }
            .defaultSize(width: 420, height: 300).defaultPosition(.topLeading)
        Window("Fresh Window", id: "fresh") { Text("Fresh").frame(maxWidth: .infinity, maxHeight: .infinity) }
            .defaultSize(width: 420, height: 300).defaultPosition(.topLeading).restorationBehavior(.disabled)
    }
}

@_cdecl("tepui_demo_create_winui_kept_windows_session")
public func tepui_demo_create_winui_kept_windows_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(KeptWindowsDemoApp()) } ?? 0
}

/// Three columns, of which a narrow window shows one.
private struct NarrowSplitDemoView: View {
    @State private var folder: String?
    @State private var note: String?
    @State private var stars = 0

    var body: some View {
        NavigationSplitView {
            List(["Work", "Home"], id: \.self, selection: $folder) { Text($0) }
                .navigationTitle("Folders")
        } content: {
            if let folder {
                List(["\(folder) one", "\(folder) two"], id: \.self, selection: $note) { Text($0) }
                    .navigationTitle("Notes")
            } else {
                Text("No folder")
            }
        } detail: {
            NavigationStack {
                VStack {
                    Text(verbatim: "Shows \(note ?? "nothing"), \(stars) stars")
                    Button("Star") { stars += 1 }
                    NavigationLink("Read on") { Text("Further").navigationTitle("More of it") }
                }
                .navigationTitle("Note")
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_narrow_split_session")
public func tepui_demo_create_winui_narrow_split_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { NarrowSplitDemoView() } } ?? 0
}

/// Views whose controls the program that hosts them gets, to set what SwiftUI has no word for.
private struct NativeControlsDemoView: View {
    @State private var text = "a"
    @State private var isOn = false
    @State private var beside = 0

    var body: some View {
        VStack {
            Button("Next") { text += "b" }
            Button("Beside") { beside += 1 }
            TextField("Name", text: $text).nativeControl("own field")
            TextEditor(text: $text).nativeControl("own editor").frame(height: 60)
            Toggle("Switch", isOn: $isOn).nativeControl("own switch")
            Text("framed").nativeControl("own text").frame(width: 200, height: 30).background(.yellow)
            Text("unknown").nativeControl("nobody")
            Text(verbatim: "Beside \(beside), \(isOn ? "on" : "off")")
            List {
                Button("In a list") {}.nativeControl("own row")
                Text(verbatim: "Row \(beside)")
            }
            .frame(height: 120)
        }
    }
}

@_cdecl("tepui_demo_create_winui_native_controls_session")
public func tepui_demo_create_winui_native_controls_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { NativeControlsDemoView() } } ?? 0
}

/// Its settings are open for as long as the person likes, and both windows show the same stored value.
private struct SettingsDemoApp: App {
    private struct Page: View {
        @AppStorage("tepui.demo.units") private var units = "metric"
        @Environment(\.openSettings) private var openSettings

        var body: some View {
            NavigationSplitView {
                List { Text("Side row") }
            } detail: {
                VStack {
                    Text(verbatim: "Units \(units), stored \(UserDefaults.standard.string(forKey: "tepui.demo.units") ?? "nothing")")
                    Button("Open the settings") { openSettings() }
                }
            }
        }
    }

    private struct SettingsPage: View {
        @AppStorage("tepui.demo.units") private var units = "metric"
        var body: some View {
            VStack {
                Text(verbatim: "Settings say \(units)")
                Button("Use imperial") { units = "imperial" }
                Button("Use metric") { units = "metric" }
            }
            .padding(24)
        }
    }

    var body: some Scene {
        WindowGroup("Units") { Page() }.commands { SidebarCommands() }
        Settings { SettingsPage() }
    }
}

@_cdecl("tepui_demo_create_winui_settings_session")
public func tepui_demo_create_winui_settings_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(SettingsDemoApp()) } ?? 0
}

/// Views that a screen reader reads in another order than they are shown, and buttons that move its focus.
struct ReadingOrderDemoView: View {
    enum Field: Hashable { case note, row, name }

    @State private var name = ""
    @State private var isLate = false
    @AccessibilityFocusState private var focus: Field?
    @AccessibilityFocusState private var isOnLate: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Third")
                Text("First").accessibilitySortPriority(2).padding(4).background(Color.teal.opacity(0.3))
                HStack {
                    Text("Inner last")
                    Text("Inner first").accessibilitySortPriority(9)
                }
                Text("Second").accessibilitySortPriority(1)
                Text("Last").accessibilitySortPriority(-1)
            }
            ZStack(alignment: .leading) {
                Text("Below").frame(width: 300, alignment: .trailing)
                Text("Above").accessibilitySortPriority(1)
            }
            Text("Focus: \(focus.map { "\($0)" } ?? "none") \(isOnLate)")
            HStack {
                Button("To note") { focus = .note }
                Button("To row") { focus = .row }
                Button("To name") { focus = .name }
                Button("Nowhere") { focus = nil }
                Button("Add late") {
                    isLate = true
                    isOnLate = true
                }
            }
            Text("A note").accessibilityFocused($focus, equals: .note)
            HStack {
                Color.teal.frame(width: 20, height: 20)
                Text("In the row")
            }
            .accessibilityFocused($focus, equals: .row)
            TextField("Name", text: $name).frame(width: 200).accessibilityFocused($focus, equals: .name)
            if isLate { Text("Late").accessibilityFocused($isOnLate) }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_readingorder_session")
public func tepui_demo_create_winui_readingorder_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { ReadingOrderDemoView() }
    } ?? 0
}

/// Lists and tables whose rows have other backgrounds, heights and distances than usual.
struct RowLooksDemoView: View {
    struct Fruit: Identifiable { let id: Int, name: String, color: String }

    @State private var selection: Set<Int> = [1]
    @State private var isOn = true
    @State private var alternates = true
    private let fruits = ["Apple", "Lime", "Plum", "Fig"].enumerated().map { Fruit(id: $0.offset, name: $0.element, color: "color \($0.offset)") }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Alternate") { alternates.toggle() }
            HStack(alignment: .top, spacing: 12) {
                List {
                    Section("One") {
                        Text("Plain 1")
                        Text("Plain 2")
                        Toggle("Plain 3", isOn: $isOn)
                        Button("Plain 4") {}
                    }
                    Section("Two") {
                        Text("Plain 5")
                        Text("Plain 6").listRowBackground(Color.red)
                    }
                }
                .alternatingRowBackgrounds(alternates ? .enabled : .disabled)
                .environment(\.defaultMinListRowHeight, 48)
                .listSectionSpacing(30)
                .frame(width: 200, height: 400)

                List(selection: $selection) {
                    ForEach(0..<4, id: \.self) { row in
                        Text("Chosen \(row)").tag(row)
                            .listRowBackground(row == 2 ? Color.green : row == 3 ? Color.clear : nil)
                    }
                }
                .listRowSpacing(10)
                .frame(width: 200, height: 250)

                VStack {
                    Table(fruits) {
                        TableColumn("Fruit", value: \.name)
                        TableColumn("Color", value: \.color)
                    }
                    .tableStyle(.bordered(alternatesRowBackgrounds: true))
                    .tableColumnHeaders(.hidden)
                    .frame(width: 300, height: 180)
                    Table(fruits) { TableColumn("Usual", value: \.name) }.frame(width: 300, height: 180)
                }
            }
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_rowlooks_session")
public func tepui_demo_create_winui_rowlooks_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { RowLooksDemoView() }
    } ?? 0
}

/// Cells of a grid that take several columns, sit elsewhere than the others, or ask for no room.
struct GridCellsDemoView: View {
    private func box(_ name: String, _ width: CGFloat, _ height: CGFloat = 20) -> some View {
        Color.teal.frame(width: width, height: height).accessibilityIdentifier(name)
    }

    @State private var span = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Grid(alignment: .topLeading, horizontalSpacing: 10, verticalSpacing: 10) {
                GridRow {
                    box("a1", 100, 60)
                    box("b1", 80).gridColumnAlignment(.trailing)
                    box("c1", 60).gridCellAnchor(.bottomTrailing)
                }
                GridRow {
                    box("a2", 40).gridCellAnchor(.center)
                    box("b2", 30)
                    box("c2", 120)
                }
                GridRow {
                    box("a3", 50).gridCellColumns(span).gridCellAnchor(.trailing)
                    box("c3", 20)
                }
                GridRow {
                    Color.red.frame(height: 5).accessibilityIdentifier("line").gridCellColumns(3).gridCellUnsizedAxes(.horizontal)
                }
            }
            .accessibilityIdentifier("grid")
            Grid(horizontalSpacing: 10) {
                GridRow {
                    box("f1", 50)
                    Color.red.frame(height: 20).accessibilityIdentifier("wide").gridCellColumns(2)
                }
                GridRow {
                    box("f2", 50)
                    box("g2", 50)
                    box("h2", 50)
                }
            }
            .frame(width: 320)
            Button("One column") { span = 1 }
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_gridcells_session")
public func tepui_demo_create_winui_gridcells_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { GridCellsDemoView() }
    } ?? 0
}

/// What a page says about its title row and its sheet, and the shapes of buttons.
struct PageLooksDemoView: View {
    @State private var isShown = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Button("Rounded") {}.buttonBorderShape(.roundedRectangle(radius: 10))
                    Button("Capsule") {}.buttonBorderShape(.capsule)
                    Button {} label: { Image(systemName: "plus") }.accessibilityLabel("Circle").buttonBorderShape(.circle)
                    Button("Usual") {}
                }
                .buttonStyle(.bordered)
                HStack {
                    Image(systemName: "star").accessibilityIdentifier("usual symbol")
                    Image(systemName: "star").imageScale(.large).accessibilityIdentifier("large symbol")
                }
                NavigationLink("Without a way back") {
                    Text("Second page").navigationTitle("Second").navigationBarBackButtonHidden()
                }
                NavigationLink("With a way back") { Text("Third page").navigationTitle("Third") }
                Button("Show the sheet") { isShown = true }
                    .sheet(isPresented: $isShown) {
                        VStack {
                            Text("In a green sheet")
                            Button("Close the sheet") { isShown = false }
                        }
                        .frame(width: 300, height: 200)
                        .presentationBackground(Color(red: 0, green: 0.5, blue: 0))
                        .presentationCornerRadius(24)
                    }
                Spacer()
            }
            .padding(16)
            .navigationTitle("Page")
            .navigationSubtitle("Three of nine")
            .toolbarBackground(Color(red: 0.2, green: 0.3, blue: 0.8), for: .navigationBar)
        }
    }
}

@_cdecl("tepui_demo_create_winui_pagelooks_session")
public func tepui_demo_create_winui_pagelooks_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { PageLooksDemoView() }
    } ?? 0
}

/// What a page says about its bar's text and the tabs above it, radio buttons in a row, and a month in place.
struct BarLooksDemoView: View {
    private enum Look: String, CaseIterable { case light, own, bare, plain }
    @State private var look = Look.light
    @State private var tab = 0
    @State private var size = 0
    @State private var isInRow = true
    @State private var date = demoDate(14, 9, 30)

    private var day: String {
        let c = Calendar.current.dateComponents([.month, .day, .hour, .minute], from: date)
        return "\(c.month!)/\(c.day!) \(c.hour!):\(c.minute!)"
    }

    @ViewBuilder private func bar(_ page: some View) -> some View {
        let blue = Color(red: 0.2, green: 0.3, blue: 0.8), green = Color(red: 0, green: 1, blue: 0)
        switch look {
        case .light: page.toolbarBackground(blue, for: .navigationBar).toolbarColorScheme(.dark, for: .navigationBar)
        case .own: page.toolbarBackground(blue, for: .navigationBar).toolbarForegroundStyle(green, for: .navigationBar)
        case .bare: page.toolbarColorScheme(.dark, for: .navigationBar).toolbarColorScheme(.light, for: .navigationBar)
        case .plain: page
        }
    }

    @ViewBuilder private var sizes: some View {
        let picker = Picker("Size", selection: $size) { Text("Small").tag(0); Text("Medium").tag(1); Text("Large").tag(2) }.pickerStyle(.inline)
        if isInRow { picker.horizontalRadioGroupLayout() } else { picker }
    }

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                bar(VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        ForEach(Look.allCases, id: \.self) { one in Button("Look \(one.rawValue)") { look = one } }
                        NavigationLink("Without tabs") {
                            bar(Text("No tabs above").navigationTitle("Alone").toolbar(.hidden, for: .tabBar))
                        }
                    }
                    HStack(alignment: .top, spacing: 24) {
                        VStack(alignment: .leading) {
                            sizes
                            Button("Turn") { isInRow.toggle() }
                            Text(verbatim: "Size \(size), on \(day)")
                            Button("Next month") { date = Calendar.current.date(byAdding: .month, value: 1, to: date)! }
                        }
                        DatePicker("Meeting", selection: $date).datePickerStyle(.graphical)
                    }
                    Spacer()
                }
                .padding(16)
                .navigationTitle("Bar")
                .navigationSubtitle("Below"))
            }
            .tabItem { Text("First") }.tag(0)
            Text("The second tab").tabItem { Text("Second") }.tag(1)
        }
        .tabViewStyle(.tabBarOnly)
    }
}

@_cdecl("tepui_demo_create_winui_barlooks_session")
public func tepui_demo_create_winui_barlooks_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { BarLooksDemoView() }
    } ?? 0
}

/// A page that grows out of what it is about, and goes back into it (nav.zoom).
private struct ZoomPagesDemoView: View {
    @Namespace private var space
    @State private var path: [Int] = []

    private func open(_ page: Int, _ animation: Animation?) -> some View {
        Button(page == 1 ? (animation == nil ? "Open" : "Open slowly") : "Open plain") { withAnimation(animation) { path = [page] } }
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(alignment: .leading, spacing: 16) {
                open(1, nil)
                open(1, .linear(duration: 2))
                open(2, nil)
                Color.red.frame(width: 60, height: 60).accessibilityIdentifier("photo").matchedTransitionSource(id: 1, in: space)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .navigationTitle("Photos")
            .navigationDestination(for: Int.self) { page in
                VStack {
                    Text(verbatim: "Page \(page)")
                    Button("Back slowly") { withAnimation(.linear(duration: 2)) { path = [] } }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.red)
                .accessibilityIdentifier("page")
                .navigationTransition(page == 1 ? AnyNavigationTransition(.zoom(sourceID: 1, in: space)) : AnyNavigationTransition(.automatic))
                .navigationTitle("Photo")
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_zoompages_session")
public func tepui_demo_create_winui_zoompages_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { ZoomPagesDemoView() }
    } ?? 0
}

/// A window whose content has the title bar's room, one with neither bar nor buttons, and a usual one.
private struct WindowStylesDemoApp: App {
    private struct Main: View {
        @State private var presses = 0
        @Environment(\.openWindow) private var openWindow

        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                Button("At the top") { presses += 1 }.padding(.top, 2)
                Text(verbatim: "Pressed \(presses)")
                Button("Open plain") { openWindow(id: "plain") }
                Button("Open usual") { openWindow(id: "usual") }
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private func page(_ name: String) -> some View {
        Text(name).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    var body: some Scene {
        WindowGroup("Styled", id: "main") { Main() }.windowStyle(.hiddenTitleBar)
        Window("Plain Window", id: "plain") { page("Plain") }.windowStyle(.plain).defaultSize(width: 420, height: 300)
        Window("Usual Window", id: "usual") { page("Usual") }.defaultSize(width: 420, height: 300)
    }
}

@_cdecl("tepui_demo_create_winui_windowstyles_session")
public func tepui_demo_create_winui_windowstyles_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(WindowStylesDemoApp()) } ?? 0
}

/// What some modifiers ask for on Windows: styles.badge-prominence, menu.stays-open, scrolling.clip, text.by-writing and toolbar.hidden-bottom.
struct TepAskedLooksDemoView: View {
    @State private var count = 0
    @State private var isOn = false
    @State private var hides = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 24) {
                    ForEach([BadgeProminence.standard, .increased, .decreased], id: \.self) { prominence in
                        Text(verbatim: prominence.rawValue).padding(.trailing, 48).badge(7).badgeProminence(prominence)
                    }
                    Text("dot").padding(.trailing, 48).badge("new").badgeProminence(.increased)
                }
                Menu("Choices") {
                    Button("Add one") { count += 1 }.menuActionDismissBehavior(.disabled)
                    Toggle("Marked", isOn: $isOn).menuActionDismissBehavior(.disabled)
                    Button("Add ten") { count += 10 }
                }
                Text(verbatim: "Counted \(count), \(isOn ? "marked" : "plain")")
                HStack(spacing: 40) {
                    ForEach([true, false], id: \.self) { shows in
                        ScrollView(.horizontal) { Color(red: 1, green: 0, blue: 0).frame(width: 60, height: 40).offset(y: 30) }
                            .scrollClipDisabled(shows)
                            .frame(width: 60, height: 40)
                            .accessibilityIdentifier(shows ? "shows" : "cuts")
                    }
                }
                .padding(.bottom, 40)
                Text(verbatim: "\u{05E9}\u{05DC}\u{05D5}\u{05DD} \u{05E9}\u{05DC}\u{05D5}\u{05DD} \u{05E9}\u{05DC}\u{05D5}\u{05DD}\n\u{05E9}\u{05DC}\u{05D5}\u{05DD}").multilineTextAlignment(strategy: .writingDirectionBased)
                    .frame(width: 300, alignment: .leading).accessibilityIdentifier("writing")
                Text(verbatim: "\u{05E9}\u{05DC}\u{05D5}\u{05DD} \u{05E9}\u{05DC}\u{05D5}\u{05DD} \u{05E9}\u{05DC}\u{05D5}\u{05DD}\n\u{05E9}\u{05DC}\u{05D5}\u{05DD}").frame(width: 300, alignment: .leading).accessibilityIdentifier("layout")
                Button(hides ? "Show the bar" : "Hide the bar") { hides.toggle() }
            }
            .padding(16)
            .toolbar { ToolbarItem(placement: .bottomBar) { Button("Below") {} } }
            .toolbar(hides ? .hidden : .visible, for: .bottomBar)
            .navigationTitle("Asked for")
        }
    }
}

@_cdecl("tepui_demo_create_winui_askedlooks_session")
public func tepui_demo_create_winui_askedlooks_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepAskedLooksDemoView() } } ?? 0
}

/// A layout of the app in a row is as wide as what it places, however that grows (layout.layout-in-row).
private struct LayoutInRowDemoView: View {
    private struct Side: Layout {
        private func places(_ width: CGFloat, _ subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
            var x: CGFloat = 0, y: CGFloat = 0, line: CGFloat = 0, widest: CGFloat = 0
            var origins: [CGPoint] = []
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x > 0, x + size.width > width { (x, y, line) = (0, y + line + 10, 0) }
                origins.append(CGPoint(x: x, y: y))
                x += size.width + 10
                widest = max(widest, x - 10)
                line = max(line, size.height)
            }
            return (CGSize(width: widest, height: y + line), origins)
        }

        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            places(proposal.width ?? .infinity, subviews).size
        }

        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            for (subview, origin) in zip(subviews, places(bounds.width, subviews).origins) {
                subview.place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), anchor: .topLeading, proposal: ProposedViewSize(subview.sizeThatFits(.unspecified)))
            }
        }
    }

    @State private var step = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 0) {
                Side { Text(verbatim: ["row", "much longer", "a", "much longer still"][step]); Text("two") }
                Color.green.frame(height: 20).accessibilityIdentifier("rest")
            }
            .frame(width: 400)
            Button("Next") { step = (step + 1) % 4 }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_layoutinrow_session")
public func tepui_demo_create_winui_layoutinrow_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { LayoutInRowDemoView() } } ?? 0
}

/// In each column one bar as wide as the column and one that asks for half of it.
struct ColumnWidthsDemoView: View {
    @ViewBuilder private func bars(_ name: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.blue.frame(maxWidth: .infinity).frame(height: 12).accessibilityIdentifier("\(name)-whole")
            Color.red.frame(height: 12).containerRelativeFrame(.horizontal) { width, _ in width / 2 }.accessibilityIdentifier("\(name)-half")
            Spacer()
        }
    }

    var body: some View {
        NavigationSplitView {
            bars("sidebar")
        } content: {
            bars("middle")
        } detail: {
            VStack {
                bars("detail")
                NavigationStack { bars("stack") }.frame(width: 200, height: 120)
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_columnwidths_session")
public func tepui_demo_create_winui_columnwidths_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { ColumnWidthsDemoView() } } ?? 0
}

/// A canvas that draws views on an app's very first page, which is made before there is a window. Nothing here changes later.
struct FirstCanvasDemoView: View {
    var body: some View {
        Canvas { context, _ in
            if let red = context.resolveSymbol(id: "red") { context.draw(red, at: CGPoint(x: 30, y: 30)) }
            if let blue = context.resolveSymbol(id: "blue") { context.draw(blue, at: CGPoint(x: 90, y: 30)) }
        } symbols: {
            Color(red: 1, green: 0, blue: 0).frame(width: 40, height: 40).tag("red")
            Circle().fill(Color(red: 0, green: 0, blue: 1)).frame(width: 40, height: 40).tag("blue")
        }
        .frame(width: 120, height: 60)
        .accessibilityIdentifier("canvas")
    }
}

@_cdecl("tepui_demo_create_winui_firstcanvas_session")
public func tepui_demo_create_winui_firstcanvas_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { FirstCanvasDemoView() } } ?? 0
}

/// A document whose changes outlive the end of the Windows session.
private struct NotesDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.plainText]
    var text = ""
    init() {}
    init(configuration: FileDocumentReadConfiguration) throws {
        text = configuration.file.regularFileContents.flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }
    func fileWrapper(configuration: FileDocumentWriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

struct DraftsDemoApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: { NotesDocument() }) { file in
            TextField("Note", text: file.$document.text).accessibilityIdentifier("note").padding()
        }
    }
}

@_cdecl("tepui_demo_create_winui_drafts_session")
public func tepui_demo_create_winui_drafts_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(DraftsDemoApp()) } ?? 0
}

/// A table with a menu and a primary action for its rows.
struct TableMenuDemoView: View {
    private struct Tool: Identifiable { let id: Int; let name: String; let use: String }
    private let tools = (1...4).map { Tool(id: $0, name: "Tool \($0)", use: "Use \($0)") }
    @State private var selection: Set<Int> = [1, 2]
    @State private var said = "nothing"

    var body: some View {
        VStack(alignment: .leading) {
            Text("Did: \(said)")
            Table(tools, selection: $selection) {
                TableColumn("Name", value: \.name)
                TableColumn("Use", value: \.use)
            }
            .contextMenu(forSelectionType: Int.self) { rows in
                Button("Clean \(rows.sorted().map(String.init).joined(separator: " "))") { said = "cleaned \(rows.count)" }
            } primaryAction: { rows in
                said = "opened \(rows.sorted().map(String.init).joined(separator: " "))"
            }
            .frame(width: 600, height: 300)
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_tablemenu_session")
public func tepui_demo_create_winui_tablemenu_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TableMenuDemoView() } } ?? 0
}

/// Buttons in views with a `highPriorityGesture`: the gesture gets the touch, and the button what the gesture doesn't want.
private struct FirstGesturesDemoView: View {
    @State private var said: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Did: \(said.joined(separator: ", "))")
            Button("Tapped") { said.append("button tapped") }
                .highPriorityGesture(TapGesture().onEnded { said.append("tap") })
            Button("Twice") { said.append("button twice") }
                .highPriorityGesture(TapGesture(count: 2).onEnded { said.append("two taps") })
            Button("Held") { said.append("button held") }
                .highPriorityGesture(LongPressGesture().onEnded { _ in said.append("long press") })
            Button("Dragged") { said.append("button dragged") }
                .highPriorityGesture(DragGesture(minimumDistance: 30).onEnded { said.append("drag \(Int($0.translation.width.rounded()))") })
            Text(verbatim: "Inner").onTapGesture { said.append("inner tap") }
                .padding(10)
                .highPriorityGesture(TapGesture().onEnded { said.append("outer tap") })
            Button("Off") { said.append("button off") }
                .highPriorityGesture(TapGesture().onEnded { said.append("tap off") }, isEnabled: false)
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_firstgestures_session")
public func tepui_demo_create_winui_firstgestures_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { FirstGesturesDemoView() } } ?? 0
}

/// Parts of a text with a gradient of their own.
private struct PaintedPartsDemoView: View {
    var body: some View {
        let colors = [Color(red: 1, green: 0, blue: 0), Color(red: 0, green: 0, blue: 1)]
        VStack(alignment: .leading, spacing: 16) {
            Text("\(Text(verbatim: "■■")) \(Text(verbatim: "■■■■■■").foregroundStyle(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)))")
                .accessibilityIdentifier("linear")
            Text("\(Text(verbatim: "■■")) \(Text(verbatim: "■■■■■■").foregroundStyle(RadialGradient(colors: colors, center: .leading, startRadius: 0, endRadius: 150)))")
                .accessibilityIdentifier("radial")
            Text("\(Text(verbatim: "■■")) \(Text(verbatim: "■■■■■■").foregroundStyle(AngularGradient(colors: colors, center: .center)))")
                .accessibilityIdentifier("angular")
            Text("■■\(Text(verbatim: "■■").foregroundStyle(Color(red: 0, green: 1, blue: 0)))■■")
                .foregroundStyle(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                .accessibilityIdentifier("around")
        }
        .font(.system(size: 30))
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_paintedparts_session")
public func tepui_demo_create_winui_paintedparts_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { PaintedPartsDemoView() } } ?? 0
}

/// Tabs that take what is dropped on them, or open when something is held over them.
private struct TabDropsDemoView: View {
    @State private var got = "nothing"
    @State private var tab = "one"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Got \(got), on \(tab)")
            Text(verbatim: "Drag me").padding(10).draggable("a card")
            TabView(selection: $tab) {
                Tab("First", systemImage: "house", value: "one") { Text(verbatim: "Page one") }
                Tab("Second", systemImage: "star", value: "two") { Text(verbatim: "Page two") }
                Tab("Third", systemImage: "gear", value: "three") { Text(verbatim: "Page three") }
                    .dropDestination(for: String.self) { items in got = items.joined(separator: " ") }
            }
            .springLoadingBehavior(.enabled)
            .frame(width: 600, height: 300)
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_tabdrops_session")
public func tepui_demo_create_winui_tabdrops_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TabDropsDemoView() } } ?? 0
}

/// Copying and cutting around a text field: the keys are the field's while it has the focus, also with nothing selected.
private struct EditKeysDemoView: View {
    @State private var heard: [String] = []
    @State private var text = "word"

    var body: some View {
        VStack(spacing: 12) {
            Text(verbatim: "Heard: \(heard.isEmpty ? "nothing" : heard.joined(separator: " "))")
            TextField("Word", text: $text).accessibilityIdentifier("field")
            SecureField("Secret", text: $text).accessibilityIdentifier("secret")
            TextEditor(text: $text).frame(height: 60).accessibilityIdentifier("editor")
            Button("Elsewhere") {}
        }
        .padding(16)
        // Nothing is given, so that the clipboard stays as it is.
        .onCopyCommand {
            heard.append("copy")
            return []
        }
        .cuttable(for: String.self) {
            heard.append("cut")
            return []
        }
    }
}

@_cdecl("tepui_demo_create_winui_editkeys_session")
public func tepui_demo_create_winui_editkeys_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { EditKeysDemoView() } } ?? 0
}

/// Ctrl+F goes to the search field, unless the app has a use of its own for it.
private struct SearchKeyDemoView: View {
    @State private var query = "abc"
    @State private var isOwn = false
    @State private var found = 0

    var body: some View {
        VStack(spacing: 12) {
            Text(verbatim: "Found \(found)")
            Button("Elsewhere") {}
            Toggle("Own", isOn: $isOwn)
            if isOwn { Button("Find") { found += 1 }.keyboardShortcut("f") }
        }
        .padding(16)
        .searchable(text: $query, prompt: "Search")
    }
}

@_cdecl("tepui_demo_create_winui_searchkey_session")
public func tepui_demo_create_winui_searchkey_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { SearchKeyDemoView() } } ?? 0
}

// MARK: - Many squares as one path

public struct SquaresDemoView: View {
    public init() {}

    public var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 1, green: 0, blue: 0)))
            var squares = Path()
            for row in 0..<8 {
                for column in 0..<8 where (row + column) % 2 == 0 {
                    squares.addRect(CGRect(
                        x: size.width * CGFloat(column) / 8, y: size.height * CGFloat(row) / 8, width: size.width / 8, height: size.height / 8
                    ))
                }
            }
            context.fill(squares, with: .color(Color(red: 0, green: 1, blue: 0)))
        }
        .accessibilityIdentifier("squares")
    }
}

@_cdecl("tepui_demo_create_winui_squares_session")
public func tepui_demo_create_winui_squares_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { SquaresDemoView() }
    } ?? 0
}

// MARK: - A cover at launch

/// A cover that is there from the start, and below it what the check `launch` looks at once it is closed.
public struct TepLaunchDemoView: View {
    @State private var isCovered = true
    @State private var isOpen = false
    @State private var played = "nothing"
    @State private var sounds = Sounds()

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DisclosureGroup(isExpanded: $isOpen) {
                Text("What it opens")
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text("First of three lines")
                    Text("Second of three lines")
                    Text("Last of three lines")
                }
            }
            (Text("E = mc") + Text("2").font(.caption).baselineOffset(6) + Text(" is raised"))
            Text("Lifted as a whole").baselineOffset(10).background(Color.yellow)
            Button("Play twice") { sounds.play { played = $0 ? "to its end" : "not at all" } }
            Text("Played \(played)")
        }
        .padding(16)
        .fullScreenCover(isPresented: $isCovered) {
            VStack(spacing: 12) {
                Text("A cover at launch")
                Button("Close cover") { isCovered = false }
            }
        }
    }

    @MainActor
    private final class Sounds: TepAudioPlayerDelegate {
        private var player: TepAudioPlayer?
        private var onEnd: ((Bool) -> Void)?

        /// A fifth of a second of silence, and once more.
        func play(onEnd: @escaping (Bool) -> Void) {
            let samples = 1600
            func bytes(_ number: Int, _ count: Int) -> [UInt8] { (0..<count).map { UInt8(truncatingIfNeeded: number >> ($0 * 8)) } }
            let head = Array("RIFF".utf8) + bytes(36 + samples * 2, 4) + Array("WAVEfmt ".utf8) + bytes(16, 4) + bytes(1, 2) + bytes(1, 2)
            let format = bytes(8000, 4) + bytes(16000, 4) + bytes(2, 2) + bytes(16, 2) + Array("data".utf8) + bytes(samples * 2, 4)
            player = try? TepAudioPlayer(data: Data(head + format + [UInt8](repeating: 0, count: samples * 2)))
            player?.numberOfLoops = 1
            player?.delegate = self
            self.onEnd = onEnd
            if player?.play() != true { onEnd(false) }
        }

        func audioPlayerDidFinishPlaying(_ player: TepAudioPlayer, successfully flag: Bool) { onEnd?(flag) }
    }
}

@_cdecl("tepui_demo_create_winui_launch_session")
public func tepui_demo_create_winui_launch_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepLaunchDemoView() }
    } ?? 0
}

/// A picker whose choices the app changes while its list may be open.
private struct TepChangingPickerDemoView: View {
    @State private var choices = ["Oslo", "Paris", "Quito"]
    @State private var chosen = "Paris"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("City", selection: $chosen) {
                ForEach(choices, id: \.self) { Text($0).tag($0) }
            }
            Button("Add First") { choices.insert("Accra", at: 0) }
            Button("Remove Last") { choices.removeLast() }
            Text(verbatim: "Chosen \(chosen) of \(choices.count)")
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_changingpicker_session")
public func tepui_demo_create_winui_changingpicker_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepChangingPickerDemoView() } } ?? 0
}

/// A list in edit mode: each row ends in a trash can and a handle.
private struct TepEditRowsDemoView: View {
    @State private var mode = EditMode.active
    @State private var names = ["Ash", "Beech", "Cedar", "Oak"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            List {
                ForEach(names, id: \.self) { Text($0) }
                    .onDelete { names.remove(atOffsets: $0) }
                    .onMove { names.move(fromOffsets: $0, toOffset: $1) }
            }
            .environment(\.editMode, $mode)
            .frame(height: 260)
            Text(verbatim: "Order \(names.joined(separator: " "))")
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_editrows_session")
public func tepui_demo_create_winui_editrows_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepEditRowsDemoView() } } ?? 0
}

/// A window that people move by what is between its views (`scenes.window-background`).
private struct WindowBackgroundDemoApp: App {
    var body: some Scene {
        WindowGroup("Background") { Button("Press") {}.padding(60).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) }
            .windowBackgroundDragBehavior(.enabled)
    }
}

@_cdecl("tepui_demo_create_winui_window_background_session")
public func tepui_demo_create_winui_window_background_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(WindowBackgroundDemoApp()) } ?? 0
}

/// What a form puts on cards, and what not (`containers.form-cards`).
private struct TepFormCardsDemoView: View {
    @State private var isOn = true
    @State private var presses = 0
    @State private var hasMore = false
    @State private var unit = "Metric"

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    NavigationLink("Profile") { Text("The profile") }
                    Toggle("Reminders", isOn: $isOn)
                    Picker("Units", selection: $unit) { ForEach(["Metric", "Imperial"], id: \.self) { Text($0) } }
                    Button { presses += 1 } label: { HStack { Text("Whole row"); Spacer(); Text("\(presses)") } }.buttonStyle(.plain)
                    Text("On the page").listRowBackground(Color.clear)
                    Text("Colored").listRowBackground(Color.green)
                    DisclosureGroup("Details") { Text("Inside") }
                }
                Section {
                    Button("Add a row") { hasMore = true }
                    if hasMore { Text("One more") }
                    Text("With a sheet").sheet(isPresented: .constant(false)) { Text("Sheet") }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

@_cdecl("tepui_demo_create_winui_formcards_session")
public func tepui_demo_create_winui_formcards_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepFormCardsDemoView() } } ?? 0
}

/// A frame, padding and a background one after another, each measured by what is beside and below it, and shadows of views without a background.
struct TepChainsDemoView: View {
    private func measured(_ name: String, _ view: some View) -> some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) { view; Color.red.frame(width: 5, height: 5).accessibilityIdentifier("below \(name)") }
            Color.red.frame(width: 5, height: 5).accessibilityIdentifier("beside \(name)")
        }
        .frame(width: 100, height: 100, alignment: .topLeading).accessibilityIdentifier(name)
    }

    var body: some View {
        let stack = VStack { Text("a") }
        HStack(alignment: .top, spacing: 20) {
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    measured("color", Color.blue.frame(width: 40, height: 50).padding(20).background(.white))
                    measured("text", Text("a").frame(width: 40, height: 50).padding(20).background(.white))
                    measured("stack", stack.frame(width: 40, height: 50).padding(20).background(.white))
                    measured("border", Group { Color.blue }.frame(width: 40, height: 50).padding(20).border(.red))
                }
                HStack(spacing: 4) {
                    measured("two", Color.blue.frame(width: 40, height: 50).background(.green).padding(20).background(.white))
                    measured("least", Text("a").frame(minWidth: 40, minHeight: 50).padding(20).background(.white))
                    measured("side", stack.frame(minWidth: 40, minHeight: 50).padding(.leading, 20).background(.white))
                    measured("plain", Text("a").frame(width: 40, height: 50).padding(20))
                }
                HStack(spacing: 4) {
                    measured("inside", Text("a").padding(10).frame(width: 40, height: 50).background(.white))
                    measured("inside color", Color.blue.padding(10).frame(width: 40, height: 50).background(.white))
                    measured("less", Color.blue.frame(width: 40, height: 50).padding(-10).background(.white))
                    measured("less text", Text("a").frame(width: 40, height: 50).padding(-10).background(.white))
                }
                HStack(spacing: 4) {
                    measured("less stack", stack.frame(width: 40, height: 50).padding(-10).background(.white))
                    measured("less inside", stack.padding(-5).frame(width: 40, height: 50).background(.white))
                    measured("less button", Button("a") {}.frame(width: 40, height: 50).padding(.leading, -10).background(.white))
                    measured("rounded", RoundedRectangle(cornerRadius: 15).fill(Color.blue).frame(width: 40, height: 50).padding(20).background(.white))
                }
            }
            VStack(spacing: 0) {
                Color.blue.frame(width: 40, height: 40).padding(20).shadow(color: .red, radius: 0, x: 15, y: 15)
                HStack(spacing: 40) { Color.blue.frame(width: 20, height: 40); Color.blue.frame(width: 20, height: 40) }
                    .shadow(color: .red, radius: 1, y: 30).frame(width: 80, height: 80, alignment: .top)
                Color.blue.frame(width: 40, height: 40).padding(20).background(.white).shadow(color: .red, radius: 0, x: 15, y: 15)
            }
            .frame(width: 80, height: 240).background(.white).accessibilityIdentifier("shadows")
        }
        .padding(20)
    }
}

@_cdecl("tepui_demo_create_winui_chains_session")
public func tepui_demo_create_winui_chains_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepChainsDemoView() } } ?? 0
}

private struct TepOrderCell<V: View>: View {
    let n: Int; let v: V
    init(_ n: Int, @ViewBuilder _ v: () -> V) { self.n = n; self.v = v() }
    var body: some View {
        v.frame(width: 90, height: 84).overlay(alignment: .topLeading) { Text("\(n)").font(.system(size: 8)).foregroundColor(.black) }
            .border(Color(white: 0.85))
    }
}
/// Chains of frame, padding, border, corners, turns, shadow and opacity, each in an order that makes a difference.
struct TepModifierOrderDemoView: View {
    let b = Color.blue, r = Color.red, y = Color.yellow
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                TepOrderCell(1) { b.frame(width: 30, height: 30).padding(8).background(y).cornerRadius(10).padding(4).border(r, width: 2) }
                TepOrderCell(2) { b.frame(width: 30, height: 30).border(r, width: 3).padding(6).background(y).clipShape(Circle()) }
                TepOrderCell(3) { b.frame(width: 30, height: 30).background(y).padding(8).overlay(Circle().stroke(r, lineWidth: 2)) }
                TepOrderCell(4) { b.frame(width: 30, height: 30).offset(x: 10, y: 10).background(y).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(5) { b.frame(width: 30, height: 30).padding(8).border(r, width: 2).padding(6).background(y) }
                TepOrderCell(6) { b.opacity(0.5).frame(width: 40, height: 30).background(y).opacity(0.5).padding(5).background(r) }
                TepOrderCell(7) { b.frame(width: 40, height: 20).rotationEffect(.degrees(30)).background(y).padding(4).border(r) }
                TepOrderCell(8) { b.frame(width: 40, height: 20).padding(5).background(y).rotationEffect(.degrees(30)).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(9) { b.frame(width: 40, height: 20).scaleEffect(1.5).background(y).padding(4).border(r) }
                TepOrderCell(10) { b.frame(width: 20, height: 20).frame(width: 50, height: 40, alignment: .topTrailing).background(y).padding(4).border(r) }
                TepOrderCell(11) { b.frame(width: 20, height: 20).padding(.leading, 20).background(y).frame(width: 60, height: 50, alignment: .bottomLeading).border(r) }
                TepOrderCell(12) { b.frame(maxWidth: 50, maxHeight: 30).padding(6).background(y).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(13) { HStack(spacing: 4) { b; r }.padding(6).background(y, in: RoundedRectangle(cornerRadius: 12)).frame(width: 70, height: 40) }
                TepOrderCell(14) { b.frame(width: 60, height: 40).overlay(alignment: .bottomTrailing) { r.frame(width: 20, height: 10).padding(4) }.padding(6).background(y) }
                TepOrderCell(15) { b.frame(width: 40, height: 40).clipShape(Circle()).background(y).padding(6).background(r).clipShape(Capsule()) }
                TepOrderCell(16) { b.frame(width: 50, height: 50).mask(Circle().padding(8)).background(y).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(17) { b.frame(width: 30, height: 30).padding(-6).background(y.opacity(0.6)).border(r) }
                TepOrderCell(18) { Circle().fill(b).frame(width: 30, height: 30).padding(8).background(Circle().fill(y)).overlay(Circle().strokeBorder(r, lineWidth: 3)) }
                TepOrderCell(19) { RoundedRectangle(cornerRadius: 8).stroke(r, lineWidth: 6).padding(6).background(y).frame(width: 60, height: 50) }
                TepOrderCell(20) { ZStack(alignment: .topLeading) { b.frame(width: 50, height: 40); y.frame(width: 20, height: 20).offset(x: -6, y: -6) }.padding(4).border(r).clipped() }
            }
            HStack(spacing: 2) {
                TepOrderCell(21) { b.frame(width: 30, height: 30).position(x: 20, y: 20).frame(width: 60, height: 60).background(y) }
                TepOrderCell(22) { b.aspectRatio(2, contentMode: .fit).padding(4).background(y).frame(width: 70, height: 70).border(r) }
                TepOrderCell(23) { VStack(spacing: 0) { b.frame(height: 10); Spacer(); r.frame(width: 20, height: 10) }.frame(width: 50, height: 50).padding(.vertical, 6).background(y) }
                TepOrderCell(24) { b.frame(width: 30, height: 30).padding(6).background(y).cornerRadius(8).shadow(color: .black, radius: 0, x: 5, y: 5).padding(5).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(25) { b.frame(width: 60, height: 60).scaledToFit().frame(width: 30, height: 30).clipped().padding(5).background(y) }
                TepOrderCell(26) { LinearGradient(colors: [b, r], startPoint: .top, endPoint: .bottom).frame(width: 40, height: 40).padding(6).background(y).cornerRadius(12) }
                TepOrderCell(27) { b.frame(width: 40, height: 30).background(alignment: .topLeading) { r.frame(width: 20, height: 20).offset(x: -8, y: -8) }.padding(8).background(y) }
                TepOrderCell(28) { b.frame(width: 30, height: 30).padding(6).background(y).opacity(0.5).overlay(r.frame(width: 12, height: 12)).border(.black) }
            }
        }
        .frame(width: 370, height: 620).background(Color.white).accessibilityIdentifier("page")
    }
}

@_cdecl("tepui_demo_create_winui_modifierorder_session")
public func tepui_demo_create_winui_modifierorder_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepModifierOrderDemoView() } } ?? 0
}

/// Text, rows, grids and symbols as an app uses them every day, each where a detail of the layout shows.
struct TepTextComparisonDemoView: View {
    let b = Color.blue, r = Color.red, y = Color.yellow
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                TepOrderCell(1) { Text("One line that is too long").lineLimit(1).background(y).padding(4) }
                TepOrderCell(2) { Text("One line that is too long").lineLimit(1).truncationMode(.middle).background(y).padding(4) }
                TepOrderCell(3) { Text("Centered on two or three").multilineTextAlignment(.center).background(y).frame(width: 80) }
                TepOrderCell(4) { Text("Trailing on two or three").multilineTextAlignment(.trailing).background(y).frame(width: 80) }
            }
            HStack(spacing: 2) {
                TepOrderCell(5) { HStack(alignment: .firstTextBaseline) { Text("Ag").font(.largeTitle).background(y); Text("sm").font(.caption).background(y) } }
                TepOrderCell(6) { Text("Lines far apart").lineSpacing(10).frame(width: 60).background(y) }
                TepOrderCell(7) { HStack { b.frame(width: 15); Text("a").background(y); r.frame(width: 15) }.frame(height: 30).border(.black) }
                TepOrderCell(8) { Label("Hi", systemImage: "star").background(y) }
            }
            HStack(spacing: 2) {
                TepOrderCell(9) { HStack { Text("L").background(y); Spacer(); Text("R").background(y) }.border(r).padding(4) }
                TepOrderCell(10) { Text("Stays on one line").fixedSize().background(y).frame(width: 60).border(r).clipped() }
                TepOrderCell(11) { Text("Shrinks to fit in here").lineLimit(1).minimumScaleFactor(0.3).background(y).frame(width: 80) }
                TepOrderCell(12) { HStack { Text("first one").layoutPriority(1).background(y); Text("second").background(y) }.lineLimit(1).frame(width: 84) }
            }
            HStack(spacing: 2) {
                TepOrderCell(13) { VStack { Text("a").background(y); Divider(); Text("b").background(y) }.frame(width: 60).border(r) }
                TepOrderCell(14) { HStack { Text("a").background(y); Divider(); Text("b").background(y) }.frame(height: 30).border(r) }
                TepOrderCell(15) { Grid { GridRow { Text("a").background(y); Text("bbbb").background(y) }; GridRow { Text("ccc").background(y); Text("d").background(y) } }.border(r) }
                TepOrderCell(16) { LazyVGrid(columns: [GridItem(.adaptive(minimum: 20))]) { ForEach(0..<5, id: \.self) { _ in b.frame(height: 14) } }.frame(width: 76).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(17) { ViewThatFits { Text("This is far too long").background(r); Text("Fits").background(y) }.frame(width: 60) }
                TepOrderCell(18) { VStack(alignment: .leading) { Text("a").background(y); Text("longer").background(y) }.border(r) }
                TepOrderCell(19) { ZStack(alignment: .bottomTrailing) { b.frame(width: 50, height: 40); Text("x").background(y) }.border(r) }
                TepOrderCell(20) { (Text("B").bold() + Text("i").italic() + Text("u").underline() + Text("s").strikethrough()).font(.title).background(y) }
            }
            HStack(spacing: 2) {
                TepOrderCell(21) { Text("Hi").frame(maxWidth: .infinity, alignment: .leading).background(y).padding(4) }
                TepOrderCell(22) { Image(systemName: "star.fill").resizable().scaledToFit().frame(width: 50, height: 30).background(y) }
                TepOrderCell(23) { Image(systemName: "star.fill").resizable().scaledToFill().frame(width: 50, height: 30).clipped().border(r) }
                TepOrderCell(24) { Text("one two three").frame(width: 50, height: 20).border(r) }
            }
            HStack(spacing: 2) {
                TepOrderCell(25) { HStack(spacing: 0) { b; r.frame(width: 20); Spacer(minLength: 10); y }.frame(width: 80, height: 30).border(.black) }
                TepOrderCell(26) { Text("Hi").padding().background(y) }
                TepOrderCell(27) { VStack { b; r }.frame(width: 40, height: 50).border(.black) }
                TepOrderCell(28) { Text("Kern").kerning(4).background(y).border(r) }
            }
        }
        .foregroundColor(.black).frame(width: 370, height: 620).background(Color.white).accessibilityIdentifier("page")
    }
}

@_cdecl("tepui_demo_create_winui_textlayouts_session")
public func tepui_demo_create_winui_textlayouts_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepTextComparisonDemoView() } } ?? 0
}

/// Rows whose views stand on one line of text, whatever is around the text.
struct TepTextLinesDemoView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("Big").font(.largeTitle).accessibilityIdentifier("big")
                Text("small").font(.caption).accessibilityIdentifier("small")
                Text("framed").padding(6).background(Color.yellow).accessibilityIdentifier("framed")
                Button("Press") {}.accessibilityIdentifier("button")
                Image(systemName: "star.fill").accessibilityIdentifier("icon")
                Color.blue.frame(width: 12, height: 12).accessibilityIdentifier("box")
                VStack { Text("upper"); Text("lower") }.accessibilityIdentifier("stack")
                Text("one\ntwo").accessibilityIdentifier("lines")
            }
            .border(Color.red)
            HStack(alignment: .lastTextBaseline) {
                Text("Big").font(.largeTitle).accessibilityIdentifier("last big")
                Text("small").font(.caption).accessibilityIdentifier("last small")
                VStack { Text("upper"); Text("lower") }.accessibilityIdentifier("last stack")
                Text("one\ntwo").accessibilityIdentifier("last lines")
            }
            .border(Color.red)
            HStack(alignment: .firstTextBaseline) {
                Text("Big").font(.largeTitle).accessibilityIdentifier("high big")
                Text("one\ntwo\nthree").accessibilityIdentifier("high lines")
            }
            .frame(height: 110).border(Color.red).accessibilityIdentifier("high")
            Grid(alignment: .leadingFirstTextBaseline, verticalSpacing: 4) {
                GridRow {
                    Text("Big").font(.largeTitle).accessibilityIdentifier("cell big")
                    Text("one\ntwo\nthree").accessibilityIdentifier("cell lines")
                }
                GridRow { Text("next").accessibilityIdentifier("cell next"); Text("row") }
                GridRow(alignment: .bottom) {
                    Text("Big").font(.largeTitle).accessibilityIdentifier("bottom big")
                    Text("low").accessibilityIdentifier("bottom small")
                }
            }
            .border(Color.red)
            Text("It starts here and ends there").lineLimit(1).truncationMode(.head).frame(width: 110).accessibilityIdentifier("cut head")
            Text("It starts here and ends there").lineLimit(1).truncationMode(.middle).frame(width: 110).accessibilityIdentifier("cut middle")
            Text("Fits").lineLimit(1).truncationMode(.head).frame(width: 110).accessibilityIdentifier("cut none")
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_textlines_session")
public func tepui_demo_create_winui_textlines_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepTextLinesDemoView() } } ?? 0
}

/// Several views in containers that WinUI gives only one, and steppers with and without bounds.
struct TepSeveralViewsDemoView: View {
    @State private var rows = 3
    @State private var count = 3
    @State private var low = -5
    @State private var bounded = 2
    @State private var open = true
    @State private var inner = true
    @State private var showsSheet = false
    var body: some View {
        HStack(alignment: .top) {
            VStack {
                ScrollView { Text("scrolled 1"); Text("scrolled 2") }.frame(height: 100)
                NavigationStack { Text("page 1"); Text("page 2") }.frame(height: 160)
                Button("Fewer") { rows -= 1 }
                Button("Sheet") { showsSheet = true }
            }
            .frame(width: 130)
            List {
                DisclosureGroup("Listed", isExpanded: $open) { Text("listed 1"); Text("listed 2"); Text("listed 3") }
                Text("after the group")
            }
            .frame(width: 280)
            ScrollView {
                VStack(alignment: .leading) {
                    DisclosureGroup("Repeated", isExpanded: $open) { ForEach(0..<rows, id: \.self) { Text("repeated \($0 + 1)") } }
                    DisclosureGroup("Outer", isExpanded: $open) {
                        Text("outer 1")
                        DisclosureGroup("Inner", isExpanded: $inner) { Text("inner 1"); Text("inner 2") }
                        Text("outer 2")
                    }
                    GroupBox("Box") { Text("boxed 1"); Text("boxed 2") }
                    Stepper("Count: \(count)", value: $count).accessibilityIdentifier("free")
                    Stepper("Low: \(low)", value: $low).accessibilityIdentifier("low")
                    Stepper("Bounded: \(bounded)", value: $bounded, in: 1...3).accessibilityIdentifier("bounded")
                }
            }
            .frame(width: 380)
        }
        .padding(8)
        .sheet(isPresented: $showsSheet) { Text("sheet 1"); Text("sheet 2") }
    }
}

@_cdecl("tepui_demo_create_winui_severalviews_session")
public func tepui_demo_create_winui_severalviews_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepSeveralViewsDemoView() } } ?? 0
}
