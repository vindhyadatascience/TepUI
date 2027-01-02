import Foundation
import Observation
import TepCore
import TepWinUI
import TepAndroid
#if !os(macOS) && !os(iOS) && !os(tvOS) && !os(watchOS) && !os(visionOS)
import DropInSwiftUISample
#endif

/// Interactive SwiftUI view mounted inside the live `TepApp` dynamic library
/// to verify end-to-end native integration across:
/// - Windows 10/11: C# `TepWinUINativeBridge` (P/Invoke) <-> `TepApp.dll`
/// - Linux/Android: C `tepui_jni.c` (JNI) <-> `libTepApp.so`
public struct TepIntegrationDemoView: View {
    @State private var count = 0
    @State private var query = ""
    @State private var selectedTheme = 0
    @State private var asyncStatus = "Loading..."

    public init() {}

    public var body: some View {
        VStack(spacing: 12) {
            Text("Count: \(count)")
                .font(.title2)
            Text("Async: \(asyncStatus)")
            Button("Increment") {
                count += 1
            }
            TextField("Search", text: $query)
            Picker("Theme", selection: $selectedTheme) {
                Text("Light").tag(0)
                Text("Dark").tag(1)
                Text("System").tag(2)
            }
            ProgressView(value: Double(count), total: 10.0)
        }
        .padding(16)
        .task {
            try? await Task.sleep(for: .milliseconds(30))
            asyncStatus = "Ready"
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepIntegrationDemoView` and returns its session ID.
@_cdecl("tepui_demo_create_winui_session")
public func tepui_demo_create_winui_session() -> UInt64 {
    // Returns 0 if called off the thread that owns Tep's UI state.
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepIntegrationDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepIntegrationDemoView` and returns its session ID.
@_cdecl("tepui_demo_create_android_session")
public func tepui_demo_create_android_session() -> UInt64 {
    // Returns 0 if called off the thread that owns Tep's UI state.
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepIntegrationDemoView()
        }
    } ?? 0
}

/// Layout and gesture coverage for the live WinUI 3 harness: stack alignment, ZStack overlay,
/// onTapGesture, and Menu, which previously fell back to an empty Grid on Windows.
public struct TepLayoutDemoView: View {
    @State private var taps = 0
    @State private var name = ""
    @State private var menuFlag = false
    @State private var menuSize = 1
    @State private var asking = false

    public init() {}

    public var body: some View {
        VStack(spacing: 16) {
            Text("Centered title")
            VStack(alignment: .leading, spacing: 4) {
                Text("Leading short")
                Text("Leading aligned, noticeably longer line")
            }
            HStack(alignment: .top, spacing: 8) {
                Text("Top")
                Text("Two\nlines")
            }
            ZStack(alignment: .bottomTrailing) {
                Text("Back layer text")
                Text("Front")
            }
            Text("Taps: \(taps)")
                .onTapGesture { taps += 1 }
            Menu("Actions") {
                Button("Add 10") { taps += 10 }
                Button("Reset") { taps = 0 }
                Section("Options") {
                    Button { taps += 1 } label: { Label("Starred", systemImage: "star") }
                    Toggle("Flag", isOn: $menuFlag)
                    Picker("Size", selection: $menuSize) {
                        Text("Small").tag(0)
                        Text("Large").tag(1)
                    }
                    Menu {
                        Button("Inner") { taps += 100 }
                    } label: {
                        Label("More", systemImage: "gearshape")
                    }
                }
                Divider()
                Button("Erase", role: .destructive) {}.disabled(taps == 0)
                Button("Ask first") { asking = true }
                    .alert("Sure?", isPresented: $asking) { Button("Yes") { taps += 5 } }
            }
            .contextMenu { Button("From context") { taps += 1000 } }
            VStack(alignment: .leading, spacing: 0) {
                // layout.frame.stack-position
                Color.gray.frame(height: 1)
                VStack {
                    Text("Held in the middle")
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                Color.gray.frame(height: 1)
                HStack {
                    Text("Held at the end")
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                // layout.frame.capped-fill
                TextField("Capped field", text: $name)
                    .frame(maxWidth: 200)
                TextField("Boxed field", text: $name)
                    .frame(maxWidth: 200)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepLayoutDemoView` and returns its session ID.
@_cdecl("tepui_demo_create_winui_layout_session")
public func tepui_demo_create_winui_layout_session() -> UInt64 {
    // Returns 0 if called off the thread that owns Tep's UI state.
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepLayoutDemoView()
        }
    } ?? 0
}

/// Creates a live Android Jetpack Compose session hosting `TepLayoutDemoView` and returns its session ID.
@_cdecl("tepui_demo_create_android_layout_session")
public func tepui_demo_create_android_layout_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepLayoutDemoView()
        }
    } ?? 0
}

/// Rich multi-screen TepUI showcase exercising tabs, navigation push/pop, live system
/// Dark Mode (`@Environment(\.colorScheme)`), async `.task`, Material 3 / Fluent controls,
/// frame & alignment layout, shapes, gradients, in-memory PNG bitmaps, and vector `Canvas`.
public struct TepShowcaseView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var activeTab = 0
    @State private var count = 0
    @State private var query = ""
    @State private var selectedPreset = 0
    @State private var asyncStatus = "Loading..."
    @State private var featureEnabled = false
    @State private var sliderValue = 40.0
    @State private var stepCount = 3
    @State private var detailsExpanded = false
    @State private var menuAction = "None"

    public init() {}

    private static let samplePNGData = Data([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x08, 0x00, 0x00, 0x00, 0x08, 0x08, 0x06, 0x00, 0x00, 0x00, 0xC4, 0x0F, 0xBE,
        0x8B, 0x00, 0x00, 0x00, 0x96, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x15, 0xCA, 0xA1, 0x11, 0x02,
        0x51, 0x0C, 0x40, 0x41, 0x2A, 0xB9, 0x36, 0x68, 0x83, 0x36, 0x30, 0xA9, 0x21, 0x83, 0x39, 0x1F,
        0x81, 0xC1, 0x86, 0x0E, 0x6E, 0xD2, 0x00, 0x26, 0x06, 0x83, 0x8C, 0xC3, 0x47, 0xD0, 0x41, 0x78,
        0x7F, 0xF5, 0x9E, 0x36, 0xF9, 0xCD, 0x59, 0xBE, 0x73, 0x91, 0xCF, 0x5C, 0xE5, 0x35, 0x37, 0x39,
        0xE6, 0x21, 0xCF, 0x39, 0xE4, 0x3E, 0x6F, 0xD9, 0xE7, 0xB4, 0x29, 0x41, 0x09, 0x4A, 0x50, 0x82,
        0x12, 0x94, 0xA0, 0x04, 0x5D, 0xC1, 0x08, 0x46, 0x30, 0x82, 0x11, 0x8C, 0x60, 0x04, 0x23, 0xD8,
        0x0A, 0x4E, 0x70, 0x82, 0x13, 0x9C, 0xE0, 0x04, 0x27, 0x38, 0xC1, 0x57, 0x08, 0x42, 0x10, 0x82,
        0x10, 0x84, 0x20, 0x04, 0x21, 0x08, 0xB1, 0x42, 0x12, 0x92, 0x90, 0x84, 0x24, 0x24, 0x21, 0x09,
        0x49, 0xC8, 0x15, 0x8A, 0x50, 0x84, 0x22, 0x14, 0xA1, 0x08, 0x45, 0x28, 0x42, 0xAD, 0xD0, 0x84,
        0x26, 0x34, 0xA1, 0x09, 0x4D, 0x68, 0x42, 0x13, 0x7A, 0x9F, 0x3F, 0x0D, 0xDD, 0xB7, 0x41, 0xB6,
        0x4D, 0xF4, 0x82, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
    ])

    public var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text("TepUI Showcase")
                    .font(.title2)
                    .bold()
                Spacer()
                Text("Theme: \(colorScheme == .dark ? "Dark" : "Light")")
                    .font(.caption)
                    .bold()
            }
            .padding(EdgeInsets(top: 12, leading: 16, bottom: 4, trailing: 16))

            TabView(selection: $activeTab) {
                overviewTab
                    .tabItem {
                        Label("Overview", systemImage: "house")
                    }
                    .tag(0)

                controlsTab
                    .tabItem {
                        Label("Controls", systemImage: "slider.horizontal.3")
                    }
                    .tag(1)

                graphicsTab
                    .tabItem {
                        Label("Graphics", systemImage: "paintbrush")
                    }
                    .tag(2)
            }
        }
        .task {
            try? await Task.sleep(for: .milliseconds(30))
            asyncStatus = "Ready"
        }
    }

    private var overviewTab: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 40)
                    .cornerRadius(12)

                    HStack {
                        Text("Count: \(count)")
                            .font(.title3)
                            .bold()
                        Spacer()
                        Text("Async: \(asyncStatus)")
                            .font(.callout)
                    }

                    Button("Increment") {
                        count += 1
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)

                    ProgressView(value: Double(min(count, 10)), total: 10.0)

                    TextField("Search", text: $query)

                    Picker("Preset", selection: $selectedPreset) {
                        Text("Alpha").tag(0)
                        Text("Beta").tag(1)
                        Text("Gamma").tag(2)
                    }

                    NavigationLink("Inspect Architecture") {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Single-Hop Native Architecture")
                                .font(.title2)
                                .bold()
                            Text("Swift 6.4 reconciles state and emits batched JSON mutations directly to Jetpack Compose Material 3.")
                            Text("Active Count: \(count) | Scheme: \(colorScheme == .dark ? "Dark" : "Light")")
                                .bold()
                        }
                        .padding(16)
                    }
                }
                .padding(16)
            }
        }
    }

    private var controlsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Feature: \(featureEnabled ? "On" : "Off") | Level: \(Int(sliderValue))% | Action: \(menuAction)")
                    .font(.callout)
                    .bold()

                Toggle("Enable Feature", isOn: $featureEnabled)

                Slider(value: $sliderValue, in: 0...100, step: 5)

                Stepper("Items: \(stepCount)", value: $stepCount, in: 0...20)

                DisclosureGroup("Advanced Details", isExpanded: $detailsExpanded) {
                    Text("Native Material 3 controls bound directly to Swift @State.")
                        .padding(8)
                }

                Menu("Quick Actions") {
                    Button("Max Level") {
                        sliderValue = 100
                        menuAction = "Max"
                    }
                    Button("Reset Controls") {
                        featureEnabled = false
                        sliderValue = 40
                        stepCount = 3
                        menuAction = "Reset"
                    }
                }
            }
            .padding(16)
        }
    }

    private var graphicsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Shapes & Bitmap")
                    .font(.headline)

                HStack(spacing: 12) {
                    Color.blue
                        .frame(width: 44, height: 44)
                        .cornerRadius(8)
                    Circle()
                        .fill(.green)
                        .frame(width: 44, height: 44)
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(.orange, lineWidth: 3)
                        .frame(width: 56, height: 44)
                    Image(data: Self.samplePNGData)
                        .frame(width: 44, height: 44)
                        .accessibilityLabel("Sample PNG Bitmap")
                }

                Text("Horizontal Scroll")
                    .font(.headline)

                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        Text("Chip 1").padding(10).background(Color.blue.opacity(0.2)).cornerRadius(8)
                        Text("Chip 2").padding(10).background(Color.green.opacity(0.2)).cornerRadius(8)
                        Text("Chip 3").padding(10).background(Color.orange.opacity(0.2)).cornerRadius(8)
                        Text("Chip 4").padding(10).background(Color.purple.opacity(0.2)).cornerRadius(8)
                        Text("Chip 5").padding(10).background(Color.red.opacity(0.2)).cornerRadius(8)
                    }
                }

                Text("Vector Canvas")
                    .font(.headline)

                Canvas { ctx, _ in
                    ctx.fill(
                        Path(CGRect(x: 12, y: 12, width: 72, height: 44)),
                        with: .color(.blue)
                    )
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: 104, y: 12, width: 44, height: 44)),
                        with: .color(.green)
                    )
                    var wave = Path()
                    wave.move(to: CGPoint(x: 16, y: 84))
                    wave.addLine(to: CGPoint(x: 72, y: 66))
                    wave.addLine(to: CGPoint(x: 132, y: 92))
                    wave.addLine(to: CGPoint(x: 196, y: 68))
                    ctx.stroke(wave, with: .color(.orange), lineWidth: 3)
                }
                .frame(maxWidth: .infinity, minHeight: 112, maxHeight: 112)
            }
            .padding(16)
        }
    }
}

/// Creates a live Android Compose session hosting the multi-screen `TepShowcaseView`.
@_cdecl("tepui_demo_create_android_showcase_session")
public func tepui_demo_create_android_showcase_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepShowcaseView()
        }
    } ?? 0
}

/// Creates a live WinUI 3 session hosting the multi-screen `TepShowcaseView`.
@_cdecl("tepui_demo_create_winui_showcase_session")
public func tepui_demo_create_winui_showcase_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepShowcaseView()
        }
    } ?? 0
}

/// Main-axis layout cases (Spacer, flexible views, minLength) shared by the WinUI harness and
/// the platform-neutral evaluation cases in docs/Conformance.md (`layout.*`).
public struct TepSpacerDemoView: View {
    @State private var name = ""

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // layout.spacer.push-trailing
            HStack {
                Text("Leading")
                Spacer()
                Text("Trailing")
            }
            // layout.spacer.center-between
            HStack {
                Spacer()
                Text("Centered by spacers")
                Spacer()
            }
            // layout.flexible.textfield-fills-row
            HStack {
                Text("Name")
                TextField("Flexible field", text: $name)
            }
            // layout.flexible.equal-max-width
            HStack {
                Button("Half A") {}
                    .frame(maxWidth: .infinity)
                Button("Half B") {}
                    .frame(maxWidth: .infinity)
            }
            // layout.spacer.min-length
            HStack(spacing: 0) {
                Text("Cramped label that is wide")
                Spacer(minLength: 40)
                Text("B")
            }
            .frame(width: 160)
            // layout.spacer.push-footer
            VStack {
                Text("Top")
                Spacer()
                Text("Footer")
            }
            .frame(height: 160)
            // layout.frame.center: padding before the frame is inside it; the text is centered.
            Text("Framed center")
                .padding(8)
                .frame(width: 220, height: 60)
            // layout.frame.alignment
            Text("Framed leading")
                .frame(width: 220, height: 40, alignment: .leading)
            // layout.frame.minimum
            HStack {
                Text("7").frame(minWidth: 60, minHeight: 34).background { Capsule().fill(.red) }
                Text("8").frame(minWidth: 60, minHeight: 34, alignment: .bottomTrailing)
                Text("Longer than its least width").frame(minWidth: 60)
            }
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepSpacerDemoView`.
@_cdecl("tepui_demo_create_winui_spacer_session")
public func tepui_demo_create_winui_spacer_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepSpacerDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepSpacerDemoView`.
@_cdecl("tepui_demo_create_android_spacer_session")
public func tepui_demo_create_android_spacer_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepSpacerDemoView()
        }
    } ?? 0
}

/// Presentation cases (alert, confirmationDialog, sheet, popover) shared by the WinUI harness and
/// the platform-neutral evaluation cases in docs/conformance/presentations.md (`present.*`).
public struct TepPresentationDemoView: View {
    @State private var status = "Status: idle"
    @State private var showAlert = false
    @State private var showDialog = false
    @State private var showLeave = false
    @State private var showSheet = false
    @State private var showPopover = false
    @State private var showForm = false
    @State private var showOptions = false
    @State private var showRoomy = false
    @State private var showUntitled = false
    @State private var showRename = false
    @State private var newName = ""
    @State private var sheetDismissals = 0

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(status)
            Text("Sheet dismissals: \(sheetDismissals)")
            Text("Popover: \(showPopover ? "open" : "closed")")

            // present.alert.actions
            Button("Show Alert") { showAlert = true }
                .alert("Delete item?", isPresented: $showAlert) {
                    Button("Delete", role: .destructive) { status = "Status: deleted" }
                    Button("Cancel", role: .cancel) { status = "Status: kept" }
                } message: {
                    Text("This cannot be undone.")
                }

            // present.confirmation.many-choices
            Button("Pick Color") { showDialog = true }
                .confirmationDialog("Choose a color", isPresented: $showDialog) {
                    Button("Red") { status = "Status: Red" }
                    Button("Green") { status = "Status: Green" }
                    Button("Blue") { status = "Status: Blue" }
                    Button("Cancel", role: .cancel) {}
                }

            // present.confirmation.long-choices
            Button("Leave Page") { showLeave = true }
                .confirmationDialog("Leave this page?", isPresented: $showLeave) {
                    Button("Leave") { status = "Status: left" }
                    Button("Leave and Remove Everything Here", role: .destructive) { status = "Status: removed" }
                    Button("Cancel", role: .cancel) {}
                }

            // present.sheet.dismiss
            Button("Show Sheet") { showSheet = true }
                .sheet(isPresented: $showSheet, onDismiss: { sheetDismissals += 1 }) {
                    TepPresentationSheet()
                }

            // present.sheet.form
            Button("Show Form") { showForm = true }
                .sheet(isPresented: $showForm) {
                    TepPresentationForm { status = "Status: saved \($0)" }
                }

            // present.sheet.fit
            Button("Show Options") { showOptions = true }
                .sheet(isPresented: $showOptions) { TepPresentationOptions(title: "Fitted") }
            Button("Show Untitled") { showUntitled = true }
                .sheet(isPresented: $showUntitled) {
                    TepPresentationOptions(title: "")
                        .safeAreaInset(edge: .bottom) { Text("Below the page") }
                }

            // present.sheet.room
            Button("Show Roomy") { showRoomy = true }
                .sheet(isPresented: $showRoomy) { TepPresentationRoomy() }

            // present.popover.anchor
            Button("Show Popover") { showPopover = true }
                .popover(isPresented: $showPopover) {
                    TepPresentationPopover()
                }

            // present.alert.field
            Button("Rename") { showRename = true }
                .alert("New name", isPresented: $showRename) {
                    TextField("Name", text: $newName)
                    Button("Apply") { status = "Status: named \(newName)" }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("Length: \(newName.count)")
                }
        }
        .padding(16)
    }
}

/// Wants to be at least 500 high, which a low window hasn't.
private struct TepPresentationRoomy: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("First line")
                Spacer()
                Text("Last line")
            }
            .navigationTitle("Roomy")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close roomy") { dismiss() } }
            }
        }
        .frame(minWidth: 460, minHeight: 500)
    }
}

/// Asks for a size, and ends with toolbar buttons from two toolbars.
private struct TepPresentationForm: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    let save: @MainActor (String) -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                TextField("Name", text: $name)
                Text("Characters: \(name.count)")
                Spacer()
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save(name)
                        dismiss()
                    }
                }
            }
        }
        .frame(minWidth: 320, idealWidth: 440, minHeight: 160, idealHeight: 240)
    }
}

private struct TepPresentationOptions: View {
    let title: String
    @Environment(\.dismiss) private var dismiss
    @State private var showsMore = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Button("More lines") { showsMore = true }
                    Text("Last line")
                    if showsMore {
                        ForEach(0..<60, id: \.self) { Text("Line \($0)") }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem { Button("Fewer lines") { showsMore = false } }
                ToolbarItem(placement: .confirmationAction) { Button("Close Options") { dismiss() } }
            }
        }
    }
}

private struct TepPresentationPopover: View {
    @State private var note = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Popover body")
            TextField("Note", text: $note)
            Text("Note length: \(note.count)")
        }
        .padding(12)
    }
}

private struct TepPresentationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var asking = false
    @State private var answer = "Answer: none"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sheet body")
            Text(answer)
            // present.nested: a dialog raised from a dialog.
            Button("Ask") { asking = true }
                .alert("Really?", isPresented: $asking) {
                    Button("Yes") { answer = "Answer: yes" }
                    Button("No", role: .cancel) { answer = "Answer: no" }
                }
            Button("Done") { dismiss() }
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepPresentationDemoView`.
@_cdecl("tepui_demo_create_winui_presentation_session")
public func tepui_demo_create_winui_presentation_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepPresentationDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepPresentationDemoView`.
@_cdecl("tepui_demo_create_android_presentation_session")
public func tepui_demo_create_android_presentation_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepPresentationDemoView()
        }
    } ?? 0
}

/// Grid and Table cases shared by the WinUI harness and the platform-neutral evaluation cases in
/// docs/conformance/grids.md (`grid.*`).
public struct TepGridDemoView: View {
    struct FileRow: Identifiable {
        let id: String
        let name: String
        let kind: String
    }

    @State private var selection: String?
    @State private var sortOrder: [KeyPathComparator<FileRow>] = []

    private let files = [
        FileRow(id: "b", name: "beta.txt", kind: "Text"),
        FileRow(id: "a", name: "alpha.png", kind: "Image"),
        FileRow(id: "c", name: "gamma.mov", kind: "Movie"),
    ]

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // grid.columns-align: columns line up across rows; a Divider spans them.
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 6) {
                GridRow {
                    Text("Key")
                    Text("Value")
                }
                Divider()
                GridRow {
                    Text("A much longer key")
                    Text("1")
                }
            }

            // grid.lazy.flexible-3: three flexible columns in a 300-wide grid.
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(1...7, id: \.self) { i in
                    Text("Cell \(i)")
                }
            }
            .frame(width: 300)

            // grid.lazy.adaptive: as many 80-wide columns as fit in 300 (three).
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                ForEach(1...5, id: \.self) { i in
                    Text("Tile \(i)")
                }
            }
            .frame(width: 300)

            // grid.table.columns / grid.table.select / grid.table.sort
            Text("Selected: \(selection ?? "none")")
            Table(files.sorted(using: sortOrder), selection: $selection, sortOrder: $sortOrder) {
                TableColumn("Name", value: \.name)
                TableColumn("Kind", value: \.kind)
            }
            .frame(height: 160)
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepGridDemoView`.
@_cdecl("tepui_demo_create_winui_grid_session")
public func tepui_demo_create_winui_grid_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepGridDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepGridDemoView`.
@_cdecl("tepui_demo_create_android_grid_session")
public func tepui_demo_create_android_grid_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepGridDemoView()
        }
    } ?? 0
}

/// `.searchable` on a list in a NavigationStack, as in the corpus's MyToDos (strata-637.13):
/// the modified view must stay visible under the search field, and typing filters it.
/// Platform-neutral cases `search.*` in docs/conformance/search.md.
public struct TepSearchDemoView: View {
    @State private var query = ""
    @State private var submitted: String?
    private let fruits = ["Apple", "Apricot", "Banana", "Cherry", "Grape"]

    public init() {}

    private var matches: [String] {
        query.isEmpty ? fruits : fruits.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Matches: \(matches.count)")
                if let submitted { Text("Searched for \(submitted)") }
                List(matches, id: \.self) { Text($0) }
            }
            .navigationTitle("Fruit")
            .searchable(text: $query, prompt: "Search fruit")
            .onSubmit(of: .search) { submitted = query }
        }
    }
}

/// A page with a panel beside it, whose width can change (`containers.inspector-width`).
struct TepInspectorDemoView: View {
    @State private var isShown = false
    @State private var isWide = false

    var body: some View {
        VStack(spacing: 12) {
            Text("The page")
            Button("Panel") { isShown.toggle() }
            Button("Width") { isWide.toggle() }
        }
        .inspector(isPresented: $isShown) {
            Text("The panel")
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .inspectorColumnWidth(isWide ? 360 : 220)
        }
    }
}

@_cdecl("tepui_demo_create_winui_inspector_session")
public func tepui_demo_create_winui_inspector_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepInspectorDemoView() }
    } ?? 0
}

/// A search field that is a button until it is used (`search.minimized`), and tells what is selected in it
/// (`search.selection`).
struct TepSearchButtonDemoView: View {
    @State private var query = ""
    @State private var selection: TextSelection?

    private var selected: String {
        guard let selection, case .selection(let range) = selection.indices, range.upperBound <= query.endIndex else { return "nothing" }
        return "'\(query[range])'"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text("Query '\(query)', selected \(selected)")
                Button("Fill") { query = "pear tree" }
                Button("Select") { selection = TextSelection(range: query.startIndex..<query.index(query.startIndex, offsetBy: 4)) }
                Button("Empty") { query = "" }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Trees")
            .searchable(text: $query, prompt: "Search trees")
            .searchSelection($selection)
            .searchToolbarBehavior(.minimize)
        }
    }
}

@_cdecl("tepui_demo_create_winui_searchbutton_session")
public func tepui_demo_create_winui_searchbutton_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepSearchButtonDemoView() }
    } ?? 0
}

/// A search field with suggestions, which are over what is found.
struct TepSearchSuggestionsDemoView: View {
    @State private var query = ""
    @State private var submitted = "nothing"
    @FocusState private var isSearching: Bool
    @State private var asksForFocus = true
    private var suggestions: [String] { ["Apple", "Apricot", "Grape"].filter { query.isEmpty || $0.lowercased().hasPrefix(query.lowercased()) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button("Elsewhere") {}
                Button("Search now") { isSearching = true }
                Button("Leave the field") { isSearching = false }
                Text(verbatim: isSearching ? "searching" : "not searching")
                Button("Another field") { asksForFocus = false }
            }
            if asksForFocus { page.searchFocused($isSearching) } else { page }
        }
        .padding(16)
    }

    private var page: some View {
        VStack(alignment: .leading) { Text(verbatim: "Searched for \(submitted), field \(query)"); Spacer() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .searchable(text: $query, prompt: "Search")
            .searchSuggestions { ForEach(suggestions, id: \.self) { Text(verbatim: "Try \($0)").searchCompletion($0) } }
            .onSubmit(of: .search) { submitted = query }
    }
}

@_cdecl("tepui_demo_create_winui_searchsuggestions_session")
public func tepui_demo_create_winui_searchsuggestions_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepSearchSuggestionsDemoView() } } ?? 0
}

/// Creates a live WinUI 3 session hosting `TepSearchDemoView`.
@_cdecl("tepui_demo_create_winui_search_session")
public func tepui_demo_create_winui_search_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepSearchDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepSearchDemoView`.
@_cdecl("tepui_demo_create_android_search_session")
public func tepui_demo_create_android_search_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepSearchDemoView()
        }
    } ?? 0
}

/// A NavigationSplitView sidebar shaped like the corpus's NavigationStackExample menu
/// (strata-637.12): `List(selection:)` of `NavigationLink(value:)` rows inside a Group that
/// carries `.navigationTitle` and `.toolbar`; the detail column follows the selection.
/// Platform-neutral cases `split.*` in docs/conformance/split-view.md.
public struct TepSplitViewDemoView: View {
    public enum Category: String, CaseIterable, Hashable, Identifiable {
        case food = "Food", drinks = "Drinks", desserts = "Desserts"
        public var id: String { rawValue }
        var symbol: String {
            switch self {
            case .food: return "fork.knife"
            case .drinks: return "cup.and.saucer"
            case .desserts: return "birthday.cake"
            }
        }
    }

    @State private var selection: Category?
    @State private var cartTaps = 0
    @State private var columns = NavigationSplitViewVisibility.automatic
    @State private var isHidden: Bool?

    public init() {}

    public var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            Group {
                List(Category.allCases, selection: $selection) { category in
                    NavigationLink(value: category) {
                        Label(category.rawValue, systemImage: category.symbol)
                    }
                }
            }
            .navigationTitle("Menu")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Cart (\(cartTaps))") { cartTaps += 1 }
                }
            }
        } detail: {
            if let selection {
                TepSplitDetailDemoView(category: selection)
            } else {
                VStack {
                    Text("Pick a category")
                    if let isHidden { Text(isHidden ? "Sidebar hidden" : "Sidebar shown") }
                }
            }
        }
        .onChange(of: columns) { isHidden = $1 == .detailOnly }
    }
}

/// A detail column whose link pushes a page onto the column, with no NavigationStack of its own.
private struct TepSplitDetailDemoView: View {
    let category: TepSplitViewDemoView.Category
    @State private var notes = 0

    var body: some View {
        VStack(spacing: 8) {
            Text("Showing \(category.rawValue)")
            Button("Notes (\(notes))") { notes += 1 }
            NavigationLink("Open \(category.rawValue)", value: category)
        }
        .navigationDestination(for: TepSplitViewDemoView.Category.self) { category in
            Text("Inside \(category.rawValue)").navigationTitle("\(category.rawValue) page")
        }
    }
}

/// A cover over the whole window, title bar included, that a button takes away.
public struct TepWindowToolbarDemoView: View {
    @State private var covered = true

    public init() {}

    public var body: some View {
        ZStack {
            VStack {
                Text("Content")
                Spacer()
                Button("Uncover") { covered = false }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if covered {
                Color.indigo.opacity(0.5).ignoresSafeArea()
            }
        }
        .toolbar(covered ? .hidden : .automatic, for: .windowToolbar)
    }
}

@_cdecl("tepui_demo_create_winui_windowtoolbar_session")
public func tepui_demo_create_winui_windowtoolbar_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepWindowToolbarDemoView() }
    } ?? 0
}

/// Vector artwork whose colors are in a style sheet, as Illustrator exports it.
@_cdecl("tepui_demo_create_winui_vector_session")
public func tepui_demo_create_winui_vector_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            Image("tepui-styled").resizable().frame(width: 80, height: 60)
        }
    } ?? 0
}

/// Gestures that begin with the press itself, before anything moves.
private struct TepPressesDemoView: View {
    @State private var press = "none"
    @State private var far = "none"
    @State private var inner = 0
    @State private var around = 0
    @State private var buttons = 0
    @State private var beside = 0
    @State private var taps = "none"
    @State private var short = 0
    @State private var carried = "none"

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Press: \(press)")
            HStack(spacing: 20) {
                Text("Press here").frame(width: 240, height: 60).background(.blue)
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { press = $0.translation == .zero ? "down" : "moving" }
                        .onEnded { press = $0.translation == .zero ? "clicked" : "dragged" })
                Text("First line to choose.\nSecond line to choose.\nThird line to choose.").textSelection(.enabled)
            }
            Text("Far: \(far)")
            Text("Drag far").frame(width: 240, height: 40).background(.green)
                .gesture(DragGesture().onChanged { _ in far = "moving" }.onEnded { _ in far = "dragged" })
            Text("Inner \(inner), around \(around)")
            Text("Tap twice").frame(width: 240, height: 40).background(.orange)
                .onTapGesture(count: 2) { inner += 1 }
                .simultaneousGesture(DragGesture(minimumDistance: 0).onEnded { _ in around += 1 })
            Text("Buttons \(buttons), beside \(beside)")
            HStack { Button("Push") { buttons += 1 }; Text("Beside it") }
                .gesture(DragGesture(minimumDistance: 0).onEnded { _ in beside += 1 })
            Text("Taps: \(taps)")
            Text("Once or twice").frame(width: 240, height: 40).background(.yellow)
                .gesture(TapGesture(count: 2).onEnded { taps = "twice" }.exclusively(before: TapGesture().onEnded { taps = "once" }))
            Text("Short \(short)")
            Text("Hold shortly").frame(width: 240, height: 40).background(.mint)
                .gesture(LongPressGesture(minimumDuration: 0.2).onEnded { _ in short += 1 })
            Text("Carried: \(carried)")
            Text("Hold, then drag").frame(width: 240, height: 40).background(.pink)
                .gesture(LongPressGesture(minimumDuration: 0.3).sequenced(before: DragGesture()).onEnded { value in
                    if case .second(true, let drag?) = value { carried = "\(Int(drag.translation.width.rounded()))" }
                })
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_presses_session")
public func tepui_demo_create_winui_presses_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepPressesDemoView() } } ?? 0
}

/// The mouse's other parts: a drag with the right button beside a context menu, the wheel, and
/// scroll views that stay still.
public struct TepPointerDemoView: View {
    @State private var drag = "none"
    @State private var wheel = 0.0
    @State private var isLocked = true
    @State private var held = 0
    @State private var isHolding = false

    private struct PressStyle: TepCore.ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            HStack { configuration.label; Text(configuration.isPressed ? "is down" : "is up") }
        }
    }

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hold me: \(held), \(isHolding ? "holding" : "let go")")
                .onLongPressGesture(minimumDuration: 0.4) { held += 1 } onPressingChanged: { isHolding = $0 }
            Button("Own button") {}.buttonStyle(PressStyle())
            Text("Drag: \(drag)")
            Text("Wheel: \(Int(wheel))")
            Text("Drag here")
                .frame(width: 240, height: 80)
                .background(.blue)
                .onSecondaryDrag(
                    minimumDistance: 10,
                    onChanged: { _ in drag = "moving" },
                    onEnded: { drag = "\($0.button.rawValue) \(Int($0.translation.width.rounded())),\(Int($0.translation.height.rounded()))" }
                )
                .contextMenu { Button("Menu item") {} }
            Text("Turn here")
                .frame(width: 240, height: 60)
                .background(.green)
                .onScrollWheel { wheel += Double($0.height) }
            Button(isLocked ? "Unlock" : "Lock") { isLocked.toggle() }
            ScrollView {
                VStack {
                    ForEach(0..<40, id: \.self) { Text("Line \($0)") }
                }
                .frame(width: 240)
            }
            .scrollDisabled(isLocked)
            .frame(width: 240, height: 120)
        }
        .padding(16)
    }
}

/// Two fingers on a view.
public struct TepPinchDemoView: View {
    @State private var size = "none"
    @State private var angle = "none"
    @State private var ends = 0

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Size: \(size)")
            Text("Angle: \(angle)")
            Text("Ends: \(ends)")
            Text("Pinch and turn")
                .frame(width: 320, height: 240)
                .background(.blue)
                .gesture(
                    MagnifyGesture().simultaneously(with: RotateGesture())
                        .onChanged { value in
                            if let first = value.first {
                                size = "\(Int((first.magnification * 100).rounded())) from \(Int(first.startLocation.x)),\(Int(first.startLocation.y))"
                            }
                            if let second = value.second { angle = "\(Int(second.rotation.degrees.rounded()))" }
                        }
                        .onEnded { _ in ends += 1 }
                )
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_pinch_session")
public func tepui_demo_create_winui_pinch_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepPinchDemoView() }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_pointer_session")
public func tepui_demo_create_winui_pointer_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepPointerDemoView() }
    } ?? 0
}

/// A desktop sidebar: a plain list of places, and buttons kept below it.
public struct TepSidebarFooterDemoView: View {
    @State private var selection: String? = "Inbox"
    @State private var settingsOpened = 0
    @State private var showsPreview = false
    @State private var isMuted = false
    @State private var ownToggle = false
    @State private var visibility = NavigationSplitViewVisibility.automatic
    @State private var count = 12

    public init() {}

    public var body: some View {
        NavigationSplitView(columnVisibility: $visibility) {
            List(selection: $selection) {
                ForEach(["Inbox", "Archive"], id: \.self) { place in
                    HStack {
                        Label(place, systemImage: place == "Inbox" ? "tray" : "archivebox")
                        if place == "Inbox" {
                            Spacer()
                            Text("\(count)")
                        }
                        if showsPreview { Button("Preview") {} }
                    }
                    .help("Go to " + place)
                    .accessibilityIdentifier("place." + place)
                    .tag(place)
                }
            }
            .toolbar {
                Menu {
                    Toggle("Mute", isOn: $isMuted)
                } label: {
                    Label("Options", systemImage: "ellipsis.circle")
                }
                ToolbarItem {
                    Button { settingsOpened += 1 } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add")
                }
            }
            .toolbar(removing: ownToggle ? .sidebarToggle : nil)
            .safeAreaInset(edge: .bottom) {
                VStack {
                    Button { settingsOpened += 1 } label: { Label("Settings", systemImage: "gearshape") }
                    Button("Sync") {}.disabled(true)
                }
            }
        } detail: {
            VStack {
                Text("Place: \(selection ?? "none")")
                Text("Settings opened: \(settingsOpened)")
                Text(isMuted ? "Muted" : "Not muted")
                Button("Toggle previews") { showsPreview.toggle() }
                Button("Own toggle") { ownToggle.toggle() }
                Button("Detail only") { visibility = visibility == .detailOnly ? .automatic : .detailOnly }
                Button("Below zero") { count = count == 12 ? -5 : 12 }
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_sidebar_session")
public func tepui_demo_create_winui_sidebar_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepSidebarFooterDemoView()
        }
    } ?? 0
}

/// Creates a live WinUI 3 session hosting `TepSplitViewDemoView`.
@_cdecl("tepui_demo_create_winui_split_session")
public func tepui_demo_create_winui_split_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepSplitViewDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepSplitViewDemoView`.
@_cdecl("tepui_demo_create_android_split_session")
public func tepui_demo_create_android_split_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepSplitViewDemoView()
        }
    } ?? 0
}

/// NavigationStack chrome (strata-637.6): the title of the shown screen, a back button once
/// something is pushed, and a destructive button. Cases `nav.*` in docs/conformance/navigation.md.
public struct TepNavigationDemoView: View {
    @State private var deleted = 0

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("Inbox root")
                NavigationLink("Open message", value: "Hello")
                Button("Delete all", role: .destructive) { deleted += 1 }
                Text("Deleted: \(deleted)")
            }
            .navigationTitle("Inbox")
            .navigationDestination(for: String.self) { subject in
                Text("Message: \(subject)")
                    .navigationTitle("Message")
            }
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepNavigationDemoView`.
@_cdecl("tepui_demo_create_winui_navigation_session")
public func tepui_demo_create_winui_navigation_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepNavigationDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepNavigationDemoView`.
@_cdecl("tepui_demo_create_android_navigation_session")
public func tepui_demo_create_android_navigation_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepNavigationDemoView()
        }
    } ?? 0
}

/// Semantic styles that must follow the light/dark theme (strata-637.15): hierarchical text
/// styles, background levels, materials and the separator. Cases `theme.*` in
/// docs/conformance/theme.md.
public struct TepThemeDemoView: View {
    @State private var sheet: String?

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Primary text")
            Text("Secondary text").foregroundStyle(.secondary)
            Text("Tertiary text").foregroundStyle(.tertiary)
            Text("Blue text").foregroundStyle(.blue)
            Rectangle().fill(Color.purple.opacity(0.5)).frame(width: 150, height: 12)
            RoundedRectangle(cornerRadius: 8).fill(.background).frame(width: 160, height: 24)
            RoundedRectangle(cornerRadius: 8).fill(.background.secondary).frame(width: 160, height: 24)
            RoundedRectangle(cornerRadius: 8).fill(.thinMaterial).frame(width: 160, height: 24)
            Rectangle().fill(.separator).frame(width: 160, height: 2)
            Divider()
            HStack(spacing: 8) {
                card("Dark").environment(\.colorScheme, .dark)
                card("Light").environment(\.colorScheme, .light)
            }
        }
        .padding(16)
    }

    private func card(_ name: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(name) card")
            Text("\(name) details").foregroundStyle(.secondary)
            Button("\(name) button") { sheet = name }
                .sheet(isPresented: Binding { sheet == name } set: { sheet = $0 ? name : nil }) {
                    VStack {
                        Text("\(name) sheet")
                        Button("Close \(name)") { sheet = nil }
                    }
                    .padding(24)
                }
        }
        .padding(8)
        .background(.background)
    }
}

/// Creates a live WinUI 3 session hosting `TepThemeDemoView`.
@_cdecl("tepui_demo_create_winui_theme_session")
public func tepui_demo_create_winui_theme_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepThemeDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepThemeDemoView`.
@_cdecl("tepui_demo_create_android_theme_session")
public func tepui_demo_create_android_theme_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepThemeDemoView()
        }
    } ?? 0
}

/// ContentUnavailableView in its three forms (strata-637.14): title/symbol/description, custom
/// label/description/actions, and `.search(text:)`. Each takes an equal share of the window
/// and centers its content. Cases `unavailable.*` in docs/conformance/content-unavailable.md.
public struct TepContentUnavailableDemoView: View {
    @State private var retries = 0

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            ContentUnavailableView("No Mail", systemImage: "tray",
                                   description: Text("New messages appear here."))
            Divider()
            ContentUnavailableView {
                Label("Offline", systemImage: "wifi.slash")
            } description: {
                Text("Retries: \(retries)")
            } actions: {
                Button("Retry") { retries += 1 }
            }
            Divider()
            ContentUnavailableView.search(text: "zzz")
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepContentUnavailableDemoView`.
@_cdecl("tepui_demo_create_winui_unavailable_session")
public func tepui_demo_create_winui_unavailable_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepContentUnavailableDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepContentUnavailableDemoView`.
@_cdecl("tepui_demo_create_android_unavailable_session")
public func tepui_demo_create_android_unavailable_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepContentUnavailableDemoView()
        }
    } ?? 0
}

/// `.background` / `.cornerRadius` on views without a background of their own (strata-637.4),
/// and padding before vs after `.background`. Cases `decor.*` in docs/conformance/decorations.md.
public struct TepDecorationDemoView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Chip")
                .padding(10)
                .background(Color.blue.opacity(0.3))
                .cornerRadius(8)
            Text("Tight")
                .background(Color.green.opacity(0.4))
                .padding(10)
            VStack(alignment: .leading) {
                Text("Card title")
                Text("Card body")
            }
            .padding(12)
            .background(.background.secondary)
            .cornerRadius(12)
            // Gradient direction and shadows (strata-637.5).
            HStack(spacing: 16) {
                LinearGradient(colors: [.red, .blue], startPoint: .leading, endPoint: .trailing)
                    .frame(width: 80, height: 40)
                LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)
                    .frame(width: 80, height: 40)
                RadialGradient(colors: [.yellow, .orange], center: .center, startRadius: 0, endRadius: 20)
                    .frame(width: 40, height: 40)
            }
            HStack(spacing: 24) {
                Text("Raised")
                    .padding(12)
                    .background(Color.orange)
                    .cornerRadius(10)
                    .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 4)
                Circle()
                    .fill(Color.blue)
                    .frame(width: 40, height: 40)
                    .shadow(radius: 4)
                Text("Glow")
                    .shadow(color: .red, radius: 1, x: 2, y: 2)
                HStack(spacing: 20) {
                    Circle().fill(Color.blue).frame(width: 20, height: 20)
                    Circle().fill(Color.blue).frame(width: 20, height: 20)
                }
                .accessibilityLabel("Pair")
                .shadow(color: .red, radius: 1, x: 5)
            }
            .padding(8)
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepDecorationDemoView`.
@_cdecl("tepui_demo_create_winui_decor_session")
public func tepui_demo_create_winui_decor_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepDecorationDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepDecorationDemoView`.
@_cdecl("tepui_demo_create_android_decor_session")
public func tepui_demo_create_android_decor_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepDecorationDemoView()
        }
    } ?? 0
}

/// Every mapped SF Symbol as a Label, to check the icon fonts (strata-637.19 / 637.22).
public struct TepSymbolGalleryDemoView: View {
    public init() {}

    private let names = SemanticSymbol.table.keys.sorted()

    public var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), alignment: .leading)], alignment: .leading, spacing: 8) {
                ForEach(names, id: \.self) { name in
                    Label(name, systemImage: name)
                }
            }
            .padding(12)
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepSymbolGalleryDemoView`.
@_cdecl("tepui_demo_create_winui_symbols_session")
public func tepui_demo_create_winui_symbols_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepSymbolGalleryDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepSymbolGalleryDemoView`.
@_cdecl("tepui_demo_create_android_symbols_session")
public func tepui_demo_create_android_symbols_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepSymbolGalleryDemoView()
        }
    } ?? 0
}

/// `.toolbar` items placed by `ToolbarItemPlacement` around a NavigationStack screen (strata-637.20).
/// Cases `toolbar.*` in docs/conformance/toolbar.md.
public struct TepToolbarDemoView: View {
    @State private var added = 0

    public init() {}

    public var body: some View {
        NavigationStack {
            List(0..<(added + 3), id: \.self) { row in
                Text("Message \(row)")
            }
            .navigationTitle("Inbox")
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button("Lead") {}
                }
                ToolbarItem(placement: .principal) {
                    Text("Principal")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Add") { added += 1 }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {} label: { Label("Share report", systemImage: "square.and.arrow.up") }
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Archive") {}
                    Button("Delete") {}
                }
                ToolbarItem(placement: .keyboard) {
                    Button("Done typing") {}
                }
                Button("Bare") {}
            }
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepToolbarDemoView`.
@_cdecl("tepui_demo_create_winui_toolbar_session")
public func tepui_demo_create_winui_toolbar_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepToolbarDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepToolbarDemoView`.
@_cdecl("tepui_demo_create_android_toolbar_session")
public func tepui_demo_create_android_toolbar_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepToolbarDemoView()
        }
    } ?? 0
}

/// `.accessibilityValue` and `.accessibilityHidden` (strata-637.8). Cases `a11y.*` in
/// docs/conformance/accessibility.md.
public struct TepAccessibilityDemoView: View {
    @State private var volume = 50
    @State private var showsFront = false
    @State private var backClicks = 0
    @State private var mode = 0
    @State private var isCalmAtFirst: Bool?
    @Environment(\.accessibilityVoiceOverEnabled) private var reads
    @Environment(\.accessibilityReduceMotion) private var isCalm
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.dynamicTypeSize) private var textSize
    @ScaledMetric private var gap: CGFloat = 10

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Set up: \(reads) \(isCalm) \(contrast == .increased), at first \(isCalmAtFirst ?? false)")
                .onAppear { isCalmAtFirst = isCalm }
            Text(verbatim: "Text: \(textSize), gap \(Int(gap.rounded()))")
            Text("Volume")
                .accessibilityValue("\(volume) percent")
            Button("Louder") { volume += 10 }
            Button("Announce") {
                AccessibilityNotification.Announcement("Volume is \(volume) percent").post()
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    AccessibilityNotification.Announcement("Still \(volume) percent").post()
                }
            }
            HStack(spacing: 8) {
                Button {} label: {
                    HStack {
                        Image(systemName: "doc")
                        VStack(alignment: .leading) {
                            Text("Report")
                            Text("\(volume) pages")
                            Text("decorative").accessibilityHidden(true)
                        }
                    }
                }
                Button {} label: { HStack { Text("X mark") } }
                    .accessibilityLabel("Remove report")
                Menu {
                    Button("Newest") {}
                    Button("Oldest") {}
                } label: {
                    HStack { Text("Sort") }
                }
            }
            HStack(spacing: 8) {
                HStack { Text("Open"); Text("\(volume) files") }
                    .onTapGesture {}
                ZStack {
                    Color.gray.frame(width: 60, height: 20).accessibilityLabel("Drawing of two bars")
                    Color.clear.frame(width: 10, height: 10).accessibilityLabel("First bar")
                }
                .onTapGesture {}
            }
            Image(systemName: "star")
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text("Decorative A")
                Text("Decorative B")
            }
            .accessibilityHidden(true)
            Text("Announced")
            HStack {
                VStack { Text("Tonight"); Text("Wind").accessibilityValue("\(volume) km/h"); Button("Details") {} }
                    .accessibilityElement(children: .combine)
                HStack { Text("Tide chart"); Text("High at noon") }.focusable().onTapGesture {}
            }
            // Two panes in one place, both kept alive: only the visible one is there to click or read.
            ZStack(alignment: .topLeading) {
                VStack(alignment: .leading) {
                    Button("Back pane (\(backClicks))") { backClicks += 1 }
                }
                .opacity(showsFront ? 0 : 1)
                VStack(alignment: .leading) {
                    Button("Front pane") {}
                    Picker("Mode", selection: $mode) {
                        Text("First").tag(0)
                        Text("Second").tag(1)
                    }
                    .pickerStyle(.segmented)
                }
                .opacity(showsFront ? 1 : 0)
            }
            ZStack(alignment: .topLeading) {
                Button("Under a tint") {}
                Color.blue.opacity(0.1)
                    .frame(width: 120, height: 32)
                    .allowsHitTesting(false)
            }
            Button("Switch panes") { showsFront.toggle() }
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepAccessibilityDemoView`.
@_cdecl("tepui_demo_create_winui_a11y_session")
public func tepui_demo_create_winui_a11y_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepAccessibilityDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepAccessibilityDemoView`.
@_cdecl("tepui_demo_create_android_a11y_session")
public func tepui_demo_create_android_a11y_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepAccessibilityDemoView()
        }
    } ?? 0
}

/// An `App` with `.commands` (strata-637.23): a custom `CommandMenu` and `CommandGroup`s for
/// the File, View and Help menus. Cases `commands.*` in docs/conformance/commands.md.
struct TepCommandsDemoApp: App {
    @State private var lastCommand = "None"
    @State private var showSidebar = true

    var body: some Scene {
        WindowGroup("Commands") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Last command: \(lastCommand)")
                Text(showSidebar ? "Sidebar shown" : "Sidebar hidden")
            }
            .padding(16)
        }
        .commands {
            CommandMenu("Tools") {
                Button("Run Tool") { lastCommand = "Run Tool" }
                    .keyboardShortcut("r", modifiers: [.command, .shift])
                Divider()
                Menu("More") {
                    Button("Deep Tool") { lastCommand = "Deep Tool" }
                }
            }
            CommandGroup(replacing: .help) {
                Button("Tep Help") { lastCommand = "Help" }
                    .keyboardShortcut("?")
            }
            CommandGroup(after: .newItem) {
                Button("New Item") { lastCommand = "New Item" }
                    .keyboardShortcut("n")
            }
            CommandGroup(after: .sidebar) {
                Toggle("Show Sidebar", isOn: $showSidebar)
            }
        }
    }
}

/// Editors that say what is selected in them, one of them for text with styles, and a find bar.
struct TepTextEditingDemoView: View {
    @State private var styled = Self.sample
    @State private var styledSelection = AttributedTextSelection()
    @State private var plain = "one two three"
    @State private var plainSelection: TextSelection?
    @State private var searched = "a cat, a dog, a Cat"
    @State private var isFinding = true

    private static var sample: AttributedString {
        var bold = AttributedString("bold"), red = AttributedString("red")
        bold.font = TepCore.Font.body.bold()
        red.foregroundColor = Color(red: 1, green: 0, blue: 0)
        return AttributedString("a ") + bold + AttributedString(" and ") + red + AttributedString(" end")
    }

    private var parts: String {
        styled.runs.map { String(styled[$0.range].characters) + ($0[AttributeScopes.TepTextAttributes.FontAttribute.self] == nil ? "" : "*") }.joined(separator: "|")
    }

    private var selected: String {
        guard case .selection(let range)? = plainSelection?.indices else { return "none" }
        return "[\(plain[range])]"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextEditor(text: $styled, selection: $styledSelection).frame(height: 70)
            Text(verbatim: "Styled: \(parts)")
            Button("Bold") { styled.transformAttributes(in: &styledSelection) { $0.font = TepCore.Font.body.bold() } }
            TextField("Plain", text: $plain, selection: $plainSelection)
            Text(verbatim: "Selected: \(selected)")
            Button("Select two", systemImage: "checkmark") { plainSelection = plain.range(of: "two").map { TextSelection(range: $0) } }
            TextEditor(text: $searched).frame(height: 60).findNavigator(isPresented: $isFinding)
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_textediting_session")
public func tepui_demo_create_winui_textediting_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepTextEditingDemoView() } } ?? 0
}

/// Text fields with suggestions, at the top and at the bottom of the window.
struct TepTextSuggestionsDemoView: View {
    @State private var fruit = ""
    @State private var last = ""
    @FocusState private var isUsed: Bool

    private func fruits(_ start: String) -> [String] {
        ["Apple", "Apricot", "Grape"].filter { start.isEmpty || $0.lowercased().hasPrefix(start.lowercased()) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Fruit", text: $fruit).focused($isUsed)
                .textInputSuggestions(fruits(fruit), id: \.self) { Text(verbatim: "Try " + $0).textInputCompletion($0) }
                .frame(width: 300)
            Text(verbatim: "Fruit: \(fruit), \(isUsed ? "used" : "unused")")
            Button("Elsewhere") {}
            Spacer()
            TextField("Last", text: $last)
                .textInputSuggestions(fruits(last), id: \.self) { Text(verbatim: "Last " + $0).textInputCompletion($0) }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_textsuggestions_session")
public func tepui_demo_create_winui_textsuggestions_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepTextSuggestionsDemoView() } } ?? 0
}

/// A menu with the keys that text fields have for themselves.
struct TepUndoDemoApp: App {
    @State private var text = ""
    @State private var undone = 0

    var body: some Scene {
        WindowGroup("Undo") {
            VStack(alignment: .leading, spacing: 12) {
                TextField("Notes", text: $text)
                Text(verbatim: "Text: \(text), undone \(undone)")
                Button("Elsewhere") {}
            }
            .padding(16)
        }
        .commands {
            CommandGroup(replacing: .undoRedo) {
                Button("Undo Step \(undone)") { undone += 1 }.keyboardShortcut("z") // the menu changes with each
                Button("Redo Step") { undone += 10 }.keyboardShortcut("z", modifiers: [.command, .shift])
                Button("First Step") { undone += 1000 }.keyboardShortcut("j").disabled(undone > 0)
                if undone == 0 { Button("Only Step") { undone += 1000 }.keyboardShortcut("k") }
                Menu("More Steps") {
                    Button("Far Step") { undone += 100 }.keyboardShortcut("l")
                }
            }
        }
    }
}

// MARK: - Timers of the main run loop (`stateflow.timers`)

private final class WakeCount: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0
    func add() { lock.withLock { count += 1 } }
    var total: Int { lock.withLock { count } }
}

private let wakeCount: WakeCount = {
    let wakes = WakeCount()
    _ = TepUIThread.addWakeup { wakes.add() }
    return wakes
}()

@MainActor private final class TimerBox { var timer: Timer? }

/// A timer that stops itself after five ticks and leaves another one behind.
struct TepTimersDemoView: View {
    @State private var ticks = 0
    @State private var isLaterDone = false
    @State private var isPerformed = false
    @State private var wakes = 0

    var body: some View {
        VStack(spacing: 12) {
            Text("Ticks \(ticks)")
            Text(isLaterDone ? "Later done" : "Later waits")
            Text(isPerformed ? "Performed" : "Not performed")
            Button("Perform") { RunLoop.main.perform { MainActor.assumeIsolated { isPerformed = true } } }
            Text("Wakes \(wakes)")
            Button("Count wakes") { wakes = wakeCount.total }
        }
        .padding(20)
        .onAppear {
            _ = wakeCount.total
            let box = TimerBox()
            let timer = Timer(timeInterval: 0.1, repeats: true) { _ in
                MainActor.assumeIsolated {
                    ticks += 1
                    guard ticks == 5 else { return }
                    box.timer?.invalidate()
                    _ = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { _ in MainActor.assumeIsolated { isLaterDone = true } }
                }
            }
            box.timer = timer
            RunLoop.main.add(timer, forMode: .common)
        }
    }
}

@_cdecl("tepui_demo_create_winui_timers_session")
public func tepui_demo_create_winui_timers_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepTimersDemoView() } } ?? 0
}

/// Which view gets a key: the innermost first, and the ones around it only if it doesn't handle it.
private struct TepKeysDemoView: View {
    @State private var inner = 0
    @State private var outer = 0
    @State private var cancelled = 0
    @State private var arrows = 0
    @State private var isInnerOn = true
    @State private var isOuterOn = true
    @State private var showsSheet = false
    @State private var typed = ""
    @State private var secret = ""
    @State private var heard = ""
    @State private var erased = ""
    @State private var phases = ""
    @State private var held = ""

    private func hear(_ press: KeyPress, by name: String) -> KeyPress.Result {
        heard += " \(name) \(press.key == .upArrow ? "up" : press.characters)\(press.isFromTextInput ? " typed" : "")"
        return press.characters == "x" && name == "outer" ? .handled : .ignored
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Keys: inner \(inner), outer \(outer), cancelled \(cancelled), arrows \(arrows)")
            VStack { Button("Within") {} }
                .onExitCommand(perform: isInnerOn ? { @MainActor in inner += 1 } : nil)
            Button("Inner off") { isInnerOn = false }
            Button("Outer off") { isOuterOn = false }
            Button("Give up") { cancelled += 1 }.keyboardShortcut(.cancelAction).disabled(isOuterOn)
            Button("Open sheet") { showsSheet = true }
            VStack {
                Button("Beside the fields") {}
                TextField("Typed", text: $typed)
                SecureField("Secret", text: $secret)
            }
            .onKeyPress(keys: ["a", "x", .upArrow]) { hear($0, by: "inner") }
            .onKeyPress(keys: ["a", "x", .upArrow]) { hear($0, by: "outer") }
            Button("Erases") {}
                .onKeyPress(keys: [.delete, .deleteForward]) { erased += $0.key == .delete ? " back" : " forward"; return .ignored }
                .onDeleteCommand { erased += " deletes" }
            Text(verbatim: "Erased:\(erased)")
            Button("Phases") { phases += " pressed" }
                .onKeyPress(keys: ["h", .space], phases: .all) { press in
                    phases += press.phase == .down ? " down" : press.phase == .repeat ? " repeat" : " up"
                    return .handled
                }
                .onKeyPress(keys: ["h"], phases: .up) { _ in phases += " outer"; return .ignored }
            Text(verbatim: "Phases:\(phases)")
            Text("Plain").modifierKeyAlternate(.shift) { Text("With Shift") }
                .onModifierKeysChanged(initial: false) { held += " \($1.rawValue)" }
            Text(verbatim: "Held:\(held)")
            Text(verbatim: "Fields: \(typed), \(secret.count) secret")
            Text(verbatim: "Heard:\(heard)")
        }
        .onExitCommand(perform: isOuterOn ? { @MainActor in outer += 1 } : nil)
        .sheet(isPresented: $showsSheet) {
            ScrollView {
                VStack {
                    Button("Marks") {}
                        .onKeyPress(.downArrow) { arrows += 1; return .handled }
                    Color.gray.frame(width: 200, height: 2000)
                }
            }
            .frame(width: 300, height: 300)
        }
    }
}

@_cdecl("tepui_demo_create_winui_keys_session")
public func tepui_demo_create_winui_keys_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepKeysDemoView() } } ?? 0
}

/// `.focusable()` on views that aren't controls, among some that only look as if they were.
private struct TepFocusableDemoView: View {
    @State private var arrows = 0
    @State private var isOff = false
    @State private var isPlain = false
    @State private var typed = ""
    @FocusState private var isDrawingFocused: Bool
    @FocusState private var isGroupFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: "Focusable: arrows \(arrows), drawing \(isDrawingFocused), group \(isGroupFocused)")
                Button("Before") {}
                HStack {
                    Text("Card")
                    Button("Inside") {}
                }
                .padding(8)
                .focusable()
                .onKeyPress(.downArrow) { arrows += 1; return .handled }
                Color.blue.frame(width: 120, height: 40)
                    .focusable(!isPlain)
                    .focused($isDrawingFocused)
                    .accessibilityLabel("Drawing")
                    .disabled(isOff)
                Text("Words").focusable()
                Text("Not this").focusable(false)
                VStack { Text("Total"); Text("12") }.focusable()
                VStack { TextField("Field", text: $typed) }.focused($isGroupFocused)
                Text("Keys only").focusable(interactions: .activate)
                VStack { Button("Keys around") {} }.onKeyPress(.upArrow) { .handled }
                Button("Ask") { isDrawingFocused = true }
                Button("Turn off") { isOff.toggle() }
                Button("Make plain") { isPlain.toggle() }
                Color.gray.frame(width: 200, height: 2000)
            }
        }
    }
}

/// A window that is focusable as a whole, with its text in a scroll view of a split view.
private struct TepFocusableSplitDemoView: View {
    @State private var arrows = 0
    @State private var typed = ""
    @State private var isBare = false

    var body: some View {
        VStack {
            if isBare {
                split.focusable().focusEffectDisabled()
            } else {
                VStack { split }.focusable().focusEffectDisabled()
            }
        }
        .onKeyPress(.rightArrow) { arrows += 1; return .handled }
    }

    private var split: some View {
        NavigationSplitView {
            List { Text("One") }
        } detail: {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(verbatim: "Split: arrows \(arrows)")
                    TextField("Name", text: $typed)
                    Button("Go") { isBare = true }
                    Text("Plain words")
                    Color.gray.frame(width: 200, height: 2000)
                }
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_focusablesplit_session")
public func tepui_demo_create_winui_focusablesplit_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepFocusableSplitDemoView() } } ?? 0
}

/// A page that is focusable as a whole, for its keys, and starts in its field.
private struct TepFocusablePageDemoView: View {
    @State private var arrows = 0
    @State private var typed = ""
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Page: arrows \(arrows), field \(isFieldFocused)")
            TextField("Name", text: $typed).focused($isFieldFocused)
            Button("Go") {}
            Text("Plain words")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusable()
        .focusEffectDisabled()
        .onKeyPress(.rightArrow) { arrows += 1; return .handled }
        .defaultFocus($isFieldFocused, true)
    }
}

@_cdecl("tepui_demo_create_winui_focusablepage_session")
public func tepui_demo_create_winui_focusablepage_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepFocusablePageDemoView() } } ?? 0
}

@_cdecl("tepui_demo_create_winui_focusable_session")
public func tepui_demo_create_winui_focusable_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepFocusableDemoView() } } ?? 0
}

/// Two places with a way out: a card in front of one half, and the other half's own.
private struct TepCancelDemoView: View {
    @State private var closed = 0
    @State private var left = 0
    @State private var showsCard = true
    @State private var showsBack = true
    @State private var isLocked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Ways out: card \(closed), page \(left)")
            HStack {
                VStack {
                    Button("Beside") {}
                    if showsCard {
                        Button("Close card") { closed += 1; showsCard = false }
                            .keyboardShortcut(.cancelAction)
                            .disabled(isLocked)
                    }
                }
                VStack {
                    if showsBack { Button("Back") { left += 1 }.keyboardShortcut(.cancelAction) }
                    Button("On page") {}
                }
                .onExitCommand { left += 10 }
            }
            Button("No back button") { showsBack = false }
            Button("Show card") { showsCard = true }
            Button("Lock card") { isLocked = true }
        }
    }
}

@_cdecl("tepui_demo_create_winui_cancel_session")
public func tepui_demo_create_winui_cancel_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepCancelDemoView() } } ?? 0
}

/// `.preferredColorScheme`: a cover and a window with a scheme of their own.
private struct TepOwnSchemeDemoView: View {
    @State var ofWindow: ColorScheme?
    @State var ofCover: ColorScheme? = .dark
    @State var isCovered = false
    @State private var isAsking = false
    var coverHasButtons = true

    private struct Samples: View {
        let name: String
        var hasButtons = true
        @Environment(\.colorScheme) private var scheme

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                Text("\(name) \(scheme == .dark ? "dark" : "light")")
                Text("\(name) usual")
                Text("\(name) secondary").foregroundStyle(.secondary)
                Text("\(name) red").foregroundStyle(.red)
                Divider()
                GroupBox("\(name) group") { Text("\(name) grouped") }
                if hasButtons {
                    HStack {
                        Button("\(name) prominent") {}.buttonStyle(.borderedProminent)
                        Button("\(name) tinted") {}.buttonStyle(.borderedProminent).tint(.accentColor)
                    }
                }
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Samples(name: "Page").preferredColorScheme(ofWindow)
            HStack {
                Button("Cover") { isCovered = true }
                Button("Window dark") { ofWindow = .dark }
                Button("Window light") { ofWindow = .light }
                Button("As the system") { ofWindow = nil }
            }
        }
        .padding(20)
        .fullScreenCover(isPresented: $isCovered) {
            VStack(alignment: .leading, spacing: 12) {
                Samples(name: "Cover", hasButtons: coverHasButtons)
                if coverHasButtons {
                    HStack {
                        Button("Ask") { isAsking = true }
                        Button("Cover dark") { ofCover = .dark }
                        Button("Cover light") { ofCover = .light }
                        Button("As the window") { ofCover = nil }
                        Button("Uncover") { isCovered = false }
                    }
                }
            }
            .padding(20)
            .preferredColorScheme(ofCover)
            .sheet(isPresented: $isAsking) {
                VStack(alignment: .leading, spacing: 12) {
                    Samples(name: "Sheet")
                    Button("Close") { isAsking = false }
                }
                .padding(20)
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_ownscheme_session")
public func tepui_demo_create_winui_ownscheme_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepOwnSchemeDemoView() } } ?? 0
}

/// Both from the start.
@_cdecl("tepui_demo_create_winui_ownschemestart_session")
public func tepui_demo_create_winui_ownschemestart_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepOwnSchemeDemoView(ofWindow: .dark, ofCover: .light, isCovered: true, coverHasButtons: false) }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_undo_session")
public func tepui_demo_create_winui_undo_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(TepUndoDemoApp()) } ?? 0
}

/// Returns the mounted `AppSceneView` for `TepCommandsDemoApp` for in-process hosts (e.g. `GTK4Harness`).
@MainActor
public func makeTepCommandsDemoView() -> AnyView {
    AnyView(AppSceneView(TepCommandsDemoApp()))
}

/// Creates a live WinUI 3 session hosting `TepCommandsDemoApp`.
@_cdecl("tepui_demo_create_winui_commands_session")
public func tepui_demo_create_winui_commands_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createAppSession(TepCommandsDemoApp())
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepCommandsDemoApp`.
@_cdecl("tepui_demo_create_android_commands_session")
public func tepui_demo_create_android_commands_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createAppSession(TepCommandsDemoApp())
    } ?? 0
}

/// Control styles, tint, badges and image modes (strata-637.7). Cases `styles.*` in
/// docs/conformance/styles.md. `Image("tepui-sample")` loads Assets/tepui-sample.png when the
/// host provides one (the WinUI harness generates it).
public struct TepStylesDemoView: View {
    @State private var size = 1
    @State private var flavor = 0
    @State private var plain = ""
    @State private var rounded = ""
    @State private var tinted = true
    @State private var isTable = true
    @State private var mixed = 0

    public init() {}

    public var body: some View {
        TabView {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 24) {
                    Picker("Size", selection: $size) {
                        Text("S").tag(0)
                        Text("M").tag(1)
                        Text("L").tag(2)
                    }
                    .pickerStyle(.segmented)
                    Picker("Flavor", selection: $flavor) {
                        Text("Vanilla").tag(0)
                        Text("Mint").tag(1)
                    }
                    .pickerStyle(.inline)
                    Text("Size: \(size) Flavor: \(flavor)")
                    Picker("Layout", selection: $isTable) {
                        Image(systemName: "tablecells").tag(true).accessibilityLabel("Table")
                        Image(systemName: "text.justify.leading").tag(false).accessibilityLabel("Lines")
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 70)
                    Picker("Mixed", selection: $mixed) {
                        Text("All").tag(0)
                        Image(systemName: isTable ? "star" : "heart").tag(1).accessibilityLabel("Liked")
                        Image(systemName: "no.such.symbol").tag(2).accessibilityLabel("Odd")
                    }
                    .pickerStyle(.segmented)
                    Text(isTable ? "Table \(mixed)" : "Lines \(mixed)")
                }
                Picker("Way", selection: $flavor) {
                    Text("Learning by heart").tag(0)
                    Text("Practice").tag(1)
                }
                .pickerStyle(.segmented)
                .frame(width: 130)
                HStack(spacing: 12) {
                    TextField("Plain field", text: $plain)
                        .textFieldStyle(.plain)
                    TextField("Rounded field", text: $rounded)
                        .textFieldStyle(.roundedBorder)
                }
                HStack(spacing: 12) {
                    Button {} label: { Image(systemName: "magnifyingglass") }
                        .accessibilityLabel("Icon only")
                    Button {} label: { Text("Small").font(.caption) }
                        .accessibilityLabel("Small text")
                    Button("Text") {}
                        .accessibilityLabel("Text")
                    Button {} label: { Image(systemName: "magnifyingglass") }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Plain icon")
                    Button {} label: { Text("Low").font(.caption) }
                        .frame(height: 24)
                        .accessibilityLabel("Low")
                    Menu("Main") { Button("One") {} }
                        .buttonStyle(.borderedProminent)
                    Link(destination: URL(string: "https://example.com/site")!) {
                        HStack(spacing: 4) {
                            Image(systemName: "globe")
                            Text("Our site")
                        }
                    }
                    Link("Our terms", destination: URL(string: "https://example.com/terms")!)
                        .buttonStyle(.bordered)
                }
                List {
                    Text("Inbox").badge(3)
                    Text("Drafts")
                }
                .listStyle(.inset)
                .frame(height: 90)
                HStack(spacing: 12) {
                    Toggle("Tinted", isOn: $tinted)
                        .tint(.orange)
                        .frame(width: 160)
                    Image("tepui-sample")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 60)
                    Image("tepui-sample")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 60)
                }
                HStack(spacing: 12) {
                    Text("A bit too wide").shadow(radius: 1).frame(width: 70)
                    Text("Wide even at half its size").frame(width: 70)
                    Text("Fits").frame(width: 70)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            }
            .padding(16)
            .tabItem { Label("Controls", systemImage: "slider.horizontal.3") }
            .badge(2)
            Text("Other tab")
                .tabItem { Label("Other", systemImage: "star") }
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepStylesDemoView`.
@_cdecl("tepui_demo_create_winui_styles_session")
public func tepui_demo_create_winui_styles_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepStylesDemoView()
        }
    } ?? 0
}

/// One row of `TepTableDemoView`.
public struct TepTableDemoRow: Identifiable, Sendable {
    public let id: Int
    public let name: String
    public let size: Int
    public let kind: String
}

/// A 1,000-row Table: scrolling moves the materialized window, arrow keys move the selection,
/// and the header's column menu shows or hides "Kind" (strata-637.17). Cases `table.*` in
/// docs/conformance/grids.md.
public struct TepTableDemoView: View {
    @State private var selection: Int?
    @State private var columns = TableColumnCustomization<TepTableDemoRow>()

    private let rows = (0..<1000).map {
        TepTableDemoRow(id: $0, name: "Item \($0)", size: ($0 * 37) % 1000, kind: $0 % 2 == 0 ? "Even" : "Odd")
    }

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Selected: \(selection.map(String.init) ?? "none")")
            Table(rows, selection: $selection, columnCustomization: $columns) {
                TableColumn("Name", value: \.name)
                    .customizationID("name")
                TableColumn("Size") { row in Text("\(row.size) KB") }
                    .width(90)
                    .customizationID("size")
                TableColumn("Kind", value: \.kind)
                    .customizationID("kind")
                    .defaultVisibility(.hidden)
            }
            .frame(height: 300)
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepTableDemoView`.
@_cdecl("tepui_demo_create_winui_table_session")
public func tepui_demo_create_winui_table_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepTableDemoView()
        }
    } ?? 0
}

/// Animation, transitions and drag and drop (strata-637.9). Cases `motion.*` in
/// docs/conformance/animation.md.
public struct TepMotionDemoView: View {
    @State private var dimmed = false
    @State private var showDetails = false
    @State private var dropped = "nothing"
    @State private var targeted = false

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button("Dim") { dimmed.toggle() }
            Text("Fading text")
                .opacity(dimmed ? 0.3 : 1)
                .animation(.easeInOut(duration: 1), value: dimmed)
            Button("Details") {
                withAnimation(.easeInOut(duration: 1)) { showDetails.toggle() }
            }
            if showDetails {
                Text("Details panel")
                    .transition(.scale)
            }
            Text("Footer")
            HStack(spacing: 24) {
                Text("Drag me")
                    .padding(8)
                    .draggable("tepui payload")
                Text(targeted ? "Release to drop" : "Dropped: \(dropped)")
                    .padding(8)
                    .frame(width: 220, height: 60)
                    .dropDestination(for: String.self) { items, _ in
                        dropped = items.joined(separator: ",")
                        return true
                    } isTargeted: { targeted = $0 }
            }
        }
        .padding(16)
    }
}

/// Creates a live WinUI 3 session hosting `TepMotionDemoView`.
@_cdecl("tepui_demo_create_winui_motion_session")
public func tepui_demo_create_winui_motion_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepMotionDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepStylesDemoView`.
@_cdecl("tepui_demo_create_android_styles_session")
public func tepui_demo_create_android_styles_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepStylesDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepMotionDemoView`.
@_cdecl("tepui_demo_create_android_motion_session")
public func tepui_demo_create_android_motion_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepMotionDemoView()
        }
    } ?? 0
}

/// Creates a live Android Compose session hosting `TepTableDemoView`.
@_cdecl("tepui_demo_create_android_table_session")
public func tepui_demo_create_android_table_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepTableDemoView()
        }
    } ?? 0
}

#if !os(macOS) && !os(iOS) && !os(tvOS) && !os(watchOS) && !os(visionOS)
/// Creates a live Android Compose session hosting the unmodified `import SwiftUI`
/// `DropInSampleView` (zero TepUI imports, zero `#if` guards).
@_cdecl("tepui_demo_create_android_dropin_session")
public func tepui_demo_create_android_dropin_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            DropInSampleView()
        }
    } ?? 0
}
#endif

private struct ModernCardBadgeKey: ContainerValueKey {
    static let defaultValue: String = "Standard"
}

private extension ContainerValues {
    var modernCardBadge: String {
        get { self[ModernCardBadgeKey.self] }
        set { self[ModernCardBadgeKey.self] = newValue }
    }
}

/// Interactive demo exercising Pass 9 modern SwiftUI APIs on Android Compose Material 3:
/// chained shape fill+stroke, lineSpacing, Color.mix/sRGB, Optional: View, and iOS 18
/// custom container views (Group(sections:) + ContainerValues).
public struct TepModernSwiftUIDemoView: View {
    @State private var showBanner = true
    @State private var highlightCount = 0
    @State private var selectedSegment = 0
    @State private var checkEnabled = true
    @State private var chipEnabled = true
    @State private var roleStatus = "Idle"

    public init() {}

    private var optionalBanner: Text? {
        showBanner
            ? Text("Optional<Text> banner active (taps: \(highlightCount))")
            : nil
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Modern SwiftUI & M3 Parity")
                    .font(.title2)
                    .bold()

                MeshGradient(
                    width: 2,
                    height: 2,
                    points: [SIMD2(0, 0), SIMD2(1, 0), SIMD2(0, 1), SIMD2(1, 1)],
                    colors: [.blue, .purple, .teal, .orange]
                )
                .frame(maxWidth: .infinity, minHeight: 34, maxHeight: 34)
                .cornerRadius(10)

                Text("SegmentedPickerStyle & ToggleStyles")
                    .font(.headline)

                Picker("View Mode", selection: $selectedSegment) {
                    Text("Grid").tag(0)
                    Text("List").tag(1)
                    Text("Cards").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(maxWidth: .infinity)

                HStack(spacing: 12) {
                    Toggle("Checkbox", isOn: $checkEnabled)
                        .toggleStyle(.checkbox)
                    Toggle("Filter Chip", isOn: $chipEnabled)
                        .toggleStyle(.button)
                }

                HStack(spacing: 10) {
                    Button(role: .confirm) {
                        roleStatus = "Confirmed"
                    }
                    Button(role: .close) {
                        roleStatus = "Closed"
                    }
                    Spacer()
                    Text("Role: \(roleStatus)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Text("Chained Fill + Stroke Shapes & Color.mix")
                    .font(.headline)

                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.blue.mix(with: .purple, by: 0.4))
                        .stroke(Color.orange, lineWidth: 3)
                        .frame(width: 72, height: 52)
                    Circle()
                        .stroke(Color.red, lineWidth: 4)
                        .fill(Color(.sRGB, red: 0.98, green: 0.82, blue: 0.22, opacity: 1.0))
                        .frame(width: 52, height: 52)
                    RoundedRectangle(cornerRadius: 12)
                        .inset(by: 2)
                        .fill(Color.teal)
                        .stroke(Color.blue, lineWidth: 2)
                        .frame(width: 72, height: 52)
                }

                Text("Paragraph Line Spacing (10pt)")
                    .font(.headline)

                Text(AttributedString("This multi-line paragraph uses SwiftUI .lineSpacing(10) mapped directly onto Jetpack Compose Text(lineHeight) so long-form copy breathes cleanly on mobile screens."))
                    .lineSpacing(10)
                    .padding(12)
                    .background(Color.blue.opacity(0.10))
                    .cornerRadius(10)

                HStack(spacing: 10) {
                    Button(showBanner ? "Hide Optional" : "Show Optional") {
                        showBanner.toggle()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Count +1") {
                        highlightCount += 1
                    }
                    .buttonStyle(.bordered)
                }

                optionalBanner
                    .padding(10)
                    .background(Color.green.opacity(0.16))
                    .cornerRadius(8)

                Text("Procedural RGBA Raster Image")
                    .font(.headline)

                Image(
                    decorativeRGBA: Self.makeGradientStripRGBA(width: 64, height: 24),
                    width: 64,
                    height: 24
                )
                .resizable()
                .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 40)
                .cornerRadius(8)

                Text("iOS 18 Custom Container Sections")
                    .font(.headline)

                Group(sections: TupleView(
                    Section("Pinned Cards") {
                        Text("Chained Shapes").containerValue(\.modernCardBadge, "Live")
                        Text("Custom Sections").containerValue(\.modernCardBadge, "iOS 18")
                    },
                    Section("Accessibility") {
                        ForEach(0..<2) { idx in
                            Text("Row \(idx + 1) with semantics").containerValue(\.modernCardBadge, "A11y")
                        }
                    }
                )) { sections in
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(sections) { section in
                            VStack(alignment: .leading, spacing: 6) {
                                section.header
                                    .font(.subheadline)
                                    .bold()
                                ForEach(section.content) { subview in
                                    HStack {
                                        subview
                                        Spacer()
                                        Text(subview.containerValues.modernCardBadge)
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Color.purple.opacity(0.16))
                                            .cornerRadius(6)
                                    }
                                    .padding(10)
                                    .background(Color.gray.opacity(0.10))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private static func makeGradientStripRGBA(width: Int, height: Int) -> Data {
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            let fy = Double(y) / Double(max(1, height - 1))
            for x in 0..<width {
                let fx = Double(x) / Double(max(1, width - 1))
                let idx = (y * width + x) * 4
                bytes[idx] = UInt8(min(255, Int(28 + fx * 210)))
                bytes[idx + 1] = UInt8(min(255, Int(90 + (1.0 - fy) * 120)))
                bytes[idx + 2] = UInt8(min(255, Int(235 - fx * 150)))
                bytes[idx + 3] = 255
            }
        }
        return Data(bytes)
    }
}

/// Creates a live Android Compose session hosting `TepModernSwiftUIDemoView`.
@_cdecl("tepui_demo_create_android_modern_session")
public func tepui_demo_create_android_modern_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepModernSwiftUIDemoView()
        }
    } ?? 0
}

// MARK: - L4 Conformance Scenarios: controls, drawing, gestures (strata-910)

/// Controls & structural containers conformance scenario (`controls.*` in docs/conformance/controls.md).
public struct TepControlsDemoView: View {
    @State private var level: Double = 40
    @State private var stepCount: Int = 2
    @State private var selectedDate: Date = Date(timeIntervalSince1970: 1_735_689_600)
    @State private var pickedColor: Color = .blue
    @State private var notes: String = "Editable notes"
    @State private var expanded: Bool = false
    @State private var files = 0
    @State private var copies = 1
    @State private var share = 0.5
    @State private var hidesCopies = false
    @State private var hasPages = true

    public init() {}

    public var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                Text("Controls Conformance")
                    .font(.headline)

                Text("Level: \(Int(level))")
                Slider(value: $level, in: 0...100)

                Stepper("Step: \(stepCount)", value: $stepCount, in: 0...10)

                HStack(spacing: 12) {
                    ProgressView(value: 0.65)
                        .progressViewStyle(.linear)
                    ProgressView()
                    ProgressView()
                        .frame(height: 90)
                        .accessibilityLabel("Tall spinner")
                    ProgressView()
                        .frame(minHeight: 90)
                        .accessibilityLabel("Roomy spinner")
                        .progressViewStyle(.circular)
                }

                HStack(spacing: 12) {
                    ProgressView(value: 0.4) { Text("Copying files") }.frame(width: 160)
                    Menu("Sort", systemImage: "arrow.up.arrow.down") { Button("By name") {} }
                    ProgressView("Waiting for others")
                    ProgressView("On its way").progressViewStyle(.linear)
                }

                Gauge(value: 0.72, in: 0...1) {
                    Text("Load")
                }

                DatePicker("Launch Date", selection: $selectedDate)
                Picker("Hidden label", selection: $stepCount) {
                    ForEach(0..<11, id: \.self) { Text("Choice \($0)").tag($0) }
                }
                .labelsHidden()
                ColorPicker("Accent", selection: $pickedColor)
                TextEditor(text: $notes)
                    .frame(height: 60)

                Link("TepUI Docs", destination: URL(string: "https://example.com/tepui")!)

                GroupBox("Summary") {
                    Text("Grouped metrics")
                }
                GroupBox {
                    Text("Full width").frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(spacing: 8) {
                    Button("Toggle Advanced") {
                        expanded.toggle()
                    }
                    Button("Disabled Action") {}
                        .disabled(true)
                        .help("Unavailable right now")
                }

                DisclosureGroup("Advanced", isExpanded: $expanded) {
                    Text("Secret detail")
                }
                DisclosureGroup {
                    Text("Unbound detail")
                } label: {
                    Text("Custom heading").bold()
                }
                Button("Add a file") { files += 1 }
                DisclosureGroup { Text("Stored detail") } label: {
                    HStack { Text("Storage"); Text("\(files) files") }
                }
                DisclosureGroup { Text("Named detail") } label: { Text("Shown name") }
                    .accessibilityLabel("Own name")
                Stepper(value: $copies, in: 1...9) {
                    Label("Copies: \(copies)", systemImage: "star")
                }
                .labelsVisibility(hidesCopies ? .hidden : .automatic)
                Stepper(value: $copies, in: 1...8) {
                    if hasPages {
                        Text("Pages: \(copies)")
                        Text("On both sides")
                    }
                }
                Stepper("Share", value: $share, in: 0...1, step: 0.25, format: .percent)
                Button("Hide copies") { hidesCopies.toggle() }
                Button("Drop pages") { hasPages.toggle() }
            }
            .padding(16)
        }
    }
}

@_cdecl("tepui_demo_create_winui_controls_session")
public func tepui_demo_create_winui_controls_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepControlsDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_android_controls_session")
public func tepui_demo_create_android_controls_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepControlsDemoView()
        }
    } ?? 0
}

/// Vector drawing, gradients, effects, and adaptive layout conformance scenario (`drawing.*` in docs/conformance/drawing.md).
public struct TepDrawingDemoView: View {
    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Drawing & Layout Conformance")
                    .font(.headline)

                Canvas { context, size in
                    let rect = CGRect(x: 4, y: 4, width: max(10, size.width - 8), height: max(10, size.height - 8))
                    context.fill(Path(roundedRect: rect, cornerRadius: 8), with: .color(.blue))
                    context.stroke(Path(ellipseIn: rect.insetBy(dx: 8, dy: 8)), with: .color(.white), lineWidth: 2)
                    var peak = Path()
                    peak.move(to: CGPoint(x: 70, y: 44))
                    peak.addLine(to: CGPoint(x: 90, y: 16))
                    peak.addQuadCurve(to: CGPoint(x: 110, y: 44), control: CGPoint(x: 110, y: 24))
                    peak.closeSubpath()
                    context.fill(peak, with: .color(.orange))
                }
                .frame(width: 180, height: 60)

                HStack(spacing: 12) {
                    RadialGradient(colors: [.blue, .purple], center: .center, startRadius: 4, endRadius: 40)
                        .frame(width: 72, height: 48)
                    AngularGradient(colors: [.orange, .pink, .blue], center: .center)
                        .frame(width: 72, height: 48)
                    MeshGradient(
                        width: 2,
                        height: 2,
                        points: [[0, 0], [1, 0], [0, 1], [1, 1]],
                        colors: [.cyan, .blue, .indigo, .purple]
                    )
                    .frame(width: 72, height: 48)
                }

                HStack(spacing: 12) {
                    Text("Glass Card")
                        .padding(10)
                        .glassEffect()
                    Text("Soft Blur")
                        .blur(radius: 2)
                    Text("Transformed")
                        .scaleEffect(1.05)
                        .rotationEffect(.degrees(2))
                        .offset(x: 4, y: 0)
                }

                HStack(spacing: 8) {
                    Text("Priority High")
                        .layoutPriority(2)
                    Text("Aspect")
                        .aspectRatio(2.0, contentMode: .fit)
                        .frame(height: 28)
                    Text("Fixed")
                        .fixedSize()
                }

                ViewThatFits {
                    Text("Fits Compact")
                }

                GeometryReader { proxy in
                    Text("Viewport: \(Int(proxy.size.width))x\(Int(proxy.size.height))")
                }
                .frame(height: 28)

                Text("Relative Box")
                    .padding(6)
                    .background(Color.blue.opacity(0.15))
                    .containerRelativeFrame(.horizontal) { len, _ in len * 0.5 }
            }
            .padding(16)
        }
    }
}

@_cdecl("tepui_demo_create_winui_drawing_session")
public func tepui_demo_create_winui_drawing_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepDrawingDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_android_drawing_session")
public func tepui_demo_create_android_drawing_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepDrawingDemoView()
        }
    } ?? 0
}

@Observable
public final class TepGesturesDemoModel {
    public var count: Int = 0
    public init() {}
}

/// Gestures, @Observable, @AppStorage, @FocusState, @Namespace, TimelineView & lifecycle conformance (`gestures.*`).
public struct TepGesturesDemoView: View {
    @State private var model = TepGesturesDemoModel()
    @State private var taps = 0
    @State private var appeared = false
    @State private var lastChange = "none"
    @State private var taskStatus = "pending"
    @State private var dragDX = 0
    @State private var zoomPct = 100
    @State private var hovered = false
    @State private var focusedNote = ""
    @FocusState private var isFocused: Bool
    @AppStorage("tepui.conformance.flag") private var savedFlag = false
    @Namespace private var heroNS

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Gestures & Lifecycle Conformance")
                .font(.headline)

            Text("Appeared: \(appeared ? "yes" : "no") | Task: \(taskStatus)")
            Text("Observable: \(model.count) | Change: \(lastChange)")

            Button("Bump Observable") {
                model.count += 1
            }

            Text("Tap Target: \(taps)")
                .padding(8)
                .onTapGesture { taps += 1 }

            Text("Drag dx: \(dragDX)")
                .padding(8)
                .gesture(
                    DragGesture().onEnded { value in
                        dragDX = Int(value.translation.width)
                    }
                )

            Text("Zoom: \(zoomPct)%")
                .padding(8)
                .gesture(
                    MagnificationGesture().onChanged { scale in
                        zoomPct = Int((Double(scale) * 100.0).rounded())
                    }
                )

            Text("Hover: \(hovered ? "in" : "out")")
                .onHover { hovered = $0 }

            Text("Hero Badge")
                .matchedGeometryEffect(id: "hero", in: heroNS)

            TextField("Focus Input", text: $focusedNote)
                .focused($isFocused)

            Toggle("Persist Flag", isOn: $savedFlag)

            TimelineView(.periodic(from: Date(), by: 60)) { _ in
                Text("Timeline Ready")
            }
        }
        .padding(16)
        .onAppear {
            appeared = true
        }
        .onChange(of: model.count) { _, next in
            lastChange = "count=\(next)"
        }
        .task {
            taskStatus = "ready"
        }
    }
}

@_cdecl("tepui_demo_create_winui_gestures_session")
public func tepui_demo_create_winui_gestures_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepGesturesDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_android_gestures_session")
public func tepui_demo_create_android_gestures_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepGesturesDemoView()
        }
    } ?? 0
}

// MARK: - State, Data Flow & Input Conformance (`stateflow.*`)

public final class TepStateFlowModel: TepCore.ObservableObject {
    @TepCore.Published public var count: Int = 0
    public let pingPublisher = TepCore.ObservableObjectPublisher()
    public init() {}
}

private struct TepConformanceTitlePrefKey: PreferenceKey {
    static let defaultValue: String = ""
    static func reduce(value: inout String, nextValue: () -> String) {
        let next = nextValue()
        if !next.isEmpty { value = next }
    }
}

private struct TepConformanceFocusedTitleKey: FocusedValueKey {
    typealias Value = String
}

private struct TepConformanceFocusedFlagKey: FocusedValueKey {
    typealias Value = Binding<Bool>
}

private extension FocusedValues {
    var conformanceFocusedTitle: String? {
        get { self[TepConformanceFocusedTitleKey.self] }
        set { self[TepConformanceFocusedTitleKey.self] = newValue }
    }
    var conformanceFocusedFlag: Binding<Bool>? {
        get { self[TepConformanceFocusedFlagKey.self] }
        set { self[TepConformanceFocusedFlagKey.self] = newValue }
    }
}

private struct TepBadgeCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(6)
            .background(Color.blue.opacity(0.12))
            .cornerRadius(8)
    }
}

private struct TepObservedChildView: View {
    @ObservedObject var model: TepStateFlowModel
    @EnvironmentObject var envModel: TepStateFlowModel
    @FocusedValue(\.conformanceFocusedTitle) private var focusedTitle
    @FocusedBinding(\.conformanceFocusedFlag) private var focusedFlag

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Observed: \(model.count) | EnvObj: \(envModel.count)")
            Text("Focused: \(focusedTitle ?? "none") | Flag: \((focusedFlag ?? false) ? "on" : "off")")
        }
    }
}

/// State & Data Flow, Input, ViewModifier & ToggleStyle conformance scenario (`stateflow.*`).
public struct TepStateFlowDemoView: View {
    @StateObject private var model = TepStateFlowModel()
    @SceneStorage("tepui.conformance.sceneLabel") private var sceneLabel = "draft"
    @State private var focusedFlag = true
    @State private var prefTitle = "waiting"
    @State private var showTransient = true
    @State private var disappeared = false
    @State private var receivedCount = 0
    @State private var incomingLink = "none"
    @State private var submitText = ""
    @State private var submittedText = "none"
    @State private var longPressed = 0
    @State private var keyPressed = "none"
    @State private var checkboxOn = true
    @State private var chipOn = false
    @Environment(\.openURL) private var openURL
    @Environment(\.layoutDirection) private var layoutDirection

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("State & Data Flow Conformance")
                    .font(.headline)

                TepObservedChildView(model: model)
                    .environmentObject(model)

                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        Button("Bump StateObject") {
                            model.count += 1
                            model.pingPublisher.send()
                            sceneLabel = "saved-\(model.count)"
                        }
                        Button("Toggle Transient") {
                            showTransient.toggle()
                        }
                        Button("Open Link") {
                            if let u = URL(string: "https://github.com/vindhyadatascience/TepUI") {
                                openURL(u)
                            }
                        }
                    }
                }

                if showTransient {
                    Text("Transient Child")
                        .onDisappear { disappeared = true }
                }

                Text("Scene: \(sceneLabel) | Pref: \(prefTitle)")
                    .preference(key: TepConformanceTitlePrefKey.self, value: "ready")
                Text("Disappeared: \(disappeared ? "yes" : "no") | Received: \(receivedCount)")
                Text("Link: \(incomingLink)")
                    .onOpenURL { incomingLink = $0.absoluteString }
                Text("Dir: \(layoutDirection == .leftToRight ? "LTR" : "RTL") | Submitted: \(submittedText)")

                TextField("Submit Input", text: $submitText)
                    .onSubmit { submittedText = submitText.isEmpty ? "submitted" : submitText }

                HStack(spacing: 12) {
                    Text("LongPress: \(longPressed)")
                        .modifier(TepBadgeCardModifier())
                        .onLongPressGesture { longPressed += 1 }
                    Text("Key: \(keyPressed)")
                        .modifier(TepBadgeCardModifier())
                        .onKeyPress { ev in
                            keyPressed = ev.characters
                            return .handled
                        }
                }

                HStack(spacing: 12) {
                    Toggle("Check Style", isOn: $checkboxOn)
                        .toggleStyle(.checkbox)
                    Toggle("Chip Style", isOn: $chipOn)
                        .toggleStyle(.button)
                }
                Toggle(isOn: $checkboxOn) { Text("Switch \(checkboxOn ? "on" : "off")").font(.caption) }
                Toggle(isOn: $checkboxOn) { Text("Box \(checkboxOn ? "on" : "off")").font(.caption) }
                    .toggleStyle(.checkbox)
            }
            .padding(16)
            .focusedValue(\.conformanceFocusedTitle, "ActiveDoc")
            .focusedValue(\.conformanceFocusedFlag, $focusedFlag)
            .onPreferenceChange(TepConformanceTitlePrefKey.self) { next in
                if !next.isEmpty { prefTitle = next }
            }
            .onReceive(model.pingPublisher) { _ in
                receivedCount += 1
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_stateflow_session")
public func tepui_demo_create_winui_stateflow_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepStateFlowDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_android_stateflow_session")
public func tepui_demo_create_android_stateflow_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepStateFlowDemoView()
        }
    } ?? 0
}

// MARK: - Containers, Adaptive Layout & Presentations Conformance (`containers.*`)

private struct TepOutlineItem: Identifiable, Sendable {
    let id: String
    let title: String
    let children: [TepOutlineItem]?
}

private struct TepCompactRowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let totalW = subviews.reduce(0.0) { $0 + $1.sizeThatFits(proposal).width }
        let maxH = subviews.map { $0.sizeThatFits(proposal).height }.max() ?? 24
        return CGSize(width: max(totalW, 120), height: maxH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        for sub in subviews {
            let sz = sub.sizeThatFits(proposal)
            sub.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(sz))
            x += sz.width + 8
        }
    }
}

/// Labels of many natural widths, each placed by a custom Layout (`containers.layout-labels`).
public struct TepLayoutLabelsDemoView: View {
    static let words = ["Load preset", "Glycolysis", "Stemness markers", "Folate and pterines", "Neutrophil granules",
                        "Mismatch repair", "Natural killer cells", "Pentose phosphate", "Regulatory development", "Inflammation"]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Self.words, id: \.self) { word in
                    AnyLayout(TepCompactRowLayout()) {
                        Button {} label: { Text(word).font(.caption.bold()).lineLimit(1) }
                        Text(word).lineLimit(1)
                    }
                }
                // These may wrap, which they have no need to at their natural width.
                ForEach(0..<120, id: \.self) { index in
                    let phrase = "Item \(Self.words[index % 10].prefix(3 + index % 7)) vs \(String(repeating: "il", count: index % 9)) \(index)"
                    AnyLayout(TepCompactRowLayout()) {
                        Button {} label: { Text(phrase).font(index % 2 == 0 ? .subheadline : .body) }
                        Text(phrase)
                    }
                }
            }
            .padding(12)
        }
    }
}

@_cdecl("tepui_demo_create_winui_layoutlabels_session")
public func tepui_demo_create_winui_layoutlabels_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepLayoutLabelsDemoView() }
    } ?? 0
}

/// Puts its view in the middle of its box, or in the middle of the last third if the view fits there.
private struct TepNoteLayout: Layout {
    var triesTheLastThird = false

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let note = subviews.first else { return }
        let whole = ProposedViewSize(width: bounds.width, height: nil), third = ProposedViewSize(width: bounds.width / 3, height: nil)
        let height = note.sizeThatFits(whole).height
        if triesTheLastThird, note.sizeThatFits(third).height <= height {
            note.place(at: CGPoint(x: bounds.minX + bounds.width * 5 / 6, y: bounds.minY + 10), anchor: .top, proposal: third)
        } else {
            note.place(at: CGPoint(x: bounds.midX, y: bounds.minY + 10), anchor: .top, proposal: whole)
        }
    }
}

/// Views narrower than what a custom `Layout` proposes them, placed by the middle of their top (`layout.place-anchor`).
public struct TepLayoutPlaceDemoView: View {
    @State private var changes = 0

    public init() {}

    public var body: some View {
        VStack(spacing: 12) {
            Button("Change the notes") { changes += 1 }
            TepNoteLayout() { Text("Middle \(changes)") }
                .frame(width: 600, height: 60).background(.teal)
            TepNoteLayout(triesTheLastThird: true) { Text("Third \(changes)") }
                .frame(width: 600, height: 60).background(.teal)
            TepNoteLayout(triesTheLastThird: true) { Text("This note is too long for a third of its box \(changes)") }
                .frame(width: 600, height: 60).background(.teal)
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_layoutplace_session")
public func tepui_demo_create_winui_layoutplace_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepLayoutPlaceDemoView() }
    } ?? 0
}

/// A row at the bottom, and a view that has the height that leaves.
private struct TepFillOverRowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let row = subviews[1].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)).height
        return CGSize(width: proposal.width ?? 100, height: proposal.height ?? row + 40)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let row = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil)).height
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: bounds.height - row))
        subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.maxY - row), proposal: ProposedViewSize(width: bounds.width, height: row))
    }
}

/// Views in a column, each placed with the height it was measured at.
private struct TepMeasuredColumnLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let heights = subviews.map { $0.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)).height }
        return CGSize(width: proposal.width ?? 100, height: heights.reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for view in subviews {
            let height = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil)).height
            view.place(at: CGPoint(x: bounds.minX, y: y), proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
    }
}

/// As high as its view, but no higher than three quarters of what it is offered.
private struct TepAtMostLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = subviews[0].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)).height
        return CGSize(width: proposal.width ?? 100, height: min(ideal, proposal.height.map { $0 * 0.75 } ?? ideal))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}

/// A view with a square in it, as large as the row under it leaves room for. What is around the square it learns from
/// the view's height when it is offered none.
private struct TepSquareOverRowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let row = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil)).height
        let around = subviews[0].sizeThatFits(ProposedViewSize(width: bounds.width, height: 0)).height
        let side = min(bounds.width, bounds.height - row - around)
        let size = subviews[0].sizeThatFits(ProposedViewSize(width: bounds.width, height: around + side))
        subviews[0].place(at: CGPoint(x: bounds.midX, y: bounds.minY), anchor: .top, proposal: ProposedViewSize(size))
        subviews[1].place(at: CGPoint(x: bounds.midX, y: bounds.minY + size.height), anchor: .top, proposal: ProposedViewSize(width: bounds.width, height: row))
    }
}

/// A view that gets more lines by itself.
private struct TepGrowingNote: View {
    @State private var isLong = false

    var body: some View {
        VStack {
            Button("Grow") { isLong.toggle() }
            Text(isLong ? "First line\nSecond line\nThird line\nLast line" : "First line")
        }
    }
}

/// Custom layouts in boxes of a height, which are lower than the window (`layout.heights`).
public struct TepLayoutHeightsDemoView: View {
    @State private var isLow = false

    public init() {}

    public var body: some View {
        VStack(spacing: 8) {
            Button("Change Heights") { isLow.toggle() }
            HStack(alignment: .top, spacing: 8) {
                VStack(spacing: 0) {
                    Text("Above")
                    TepFillOverRowLayout() {
                        Color.orange.accessibilityLabel("Fill")
                        Text("Row")
                    }
                }
                .frame(width: 130, height: isLow ? 200 : 300).background(.gray.opacity(0.2))
                ScrollView {
                    TepFillOverRowLayout() {
                        Color.orange.accessibilityLabel("Scrolled fill")
                        Text("Scrolled row")
                    }
                }
                .frame(width: 130, height: 200).background(.gray.opacity(0.2))
                VStack(spacing: 0) {
                    TepMeasuredColumnLayout() {
                        TepGrowingNote()
                        Text("After")
                    }
                    Text("Below")
                }
                .frame(width: 130, height: 300, alignment: .top).background(.gray.opacity(0.2))
                VStack(spacing: 0) {
                    Text("Over")
                    TepAtMostLayout() {
                        ScrollView {
                            VStack(spacing: 0) { ForEach(1..<11, id: \.self) { Text("Line \($0)") } }
                        }
                    }
                    Text("Under")
                }
                .frame(width: 130, height: isLow ? 120 : 300, alignment: .top).background(.gray.opacity(0.2))
                TepSquareOverRowLayout() {
                    VStack(spacing: 0) {
                        Text("Name")
                        Color.purple.aspectRatio(1, contentMode: .fit).accessibilityLabel("Square")
                    }
                    Text("Buttons")
                }
                .frame(width: 130, height: isLow ? 120 : 300).background(.gray.opacity(0.2))
                VStack(spacing: 0) {
                    Text("Title")
                    TepSquareOverRowLayout() {
                        VStack(spacing: 0) {
                            Text("Name 2")
                            Color.purple.aspectRatio(1, contentMode: .fit).accessibilityLabel("Square 2")
                                // A gauge is drawn for the height that the square had, which says nothing about the least it can have.
                                .overlay(alignment: .leading) {
                                    GeometryReader { room in Color.yellow.frame(width: 6, height: room.size.height) }
                                }
                        }
                        Text("Buttons 2")
                    }
                }
                .frame(width: 130, height: isLow ? 120 : 300).background(.gray.opacity(0.2))
            }
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_layoutheights_session")
public func tepui_demo_create_winui_layoutheights_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepLayoutHeightsDemoView() }
    } ?? 0
}

/// The same views for three boxes: one with room for the first view, one for the second, one for neither (`layout.fits-height`).
public struct TepFitsHeightDemoView: View {
    @State private var isFirstHigh = false

    public init() {}

    private func box(_ name: String, height: CGFloat) -> some View {
        Color.gray.opacity(0.2).frame(width: 200, height: height).overlay {
            ViewThatFits(in: .vertical) {
                Text("\(name) tall").frame(width: 120, height: 300)
                Text("\(name) low").frame(width: 120, height: 100).background(Color.blue.opacity(0.2))
            }
        }
    }

    public var body: some View {
        VStack(spacing: 8) {
            Button("Swap Heights") { isFirstHigh.toggle() }
            HStack(spacing: 8) {
                box("First", height: isFirstHigh ? 400 : 200)
                box("Second", height: isFirstHigh ? 200 : 400)
                box("Third", height: 60)
            }
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_fitsheight_session")
public func tepui_demo_create_winui_fitsheight_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepFitsHeightDemoView() }
    } ?? 0
}

/// Stacks in frames too low for what is in them, and a row in one too narrow (`layout.stack-lines`).
public struct TepTightStackDemoView: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 60) {
            HStack(spacing: 8) {
                Text("Whole line")
                Button {} label: { Text("Whole button").font(.title) }
                Menu { Button("One") {} } label: { Text("Plain menu") }.buttonStyle(.plain)
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        Button {} label: { Label("Short", systemImage: "star").frame(maxWidth: .infinity) }.buttonStyle(.bordered)
                        Button {} label: { Label("A longer button in a scrolled row", systemImage: "star").frame(maxWidth: .infinity) }.buttonStyle(.bordered)
                    }
                }
                .frame(width: 150)
            }
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 4) {
                    Text("First line")
                    Button {} label: { Text("Tight button").font(.title) }
                    ZStack {
                        VStack(spacing: 4) {
                            Button {} label: { Text("Nested button").font(.title) }
                            Text("Nested line")
                        }
                    }
                }
                .frame(width: 150, height: 70)
                VStack(spacing: 4) {
                    Text("Many lines that give way first, since a text of several lines can do with fewer of them and still be read")
                    Text("Last line")
                }
                .frame(width: 150, height: 70)
                VStack(spacing: 4) {
                    Text("Above a spacer")
                    Text("Between")
                    Spacer(minLength: 0)
                    Text("Below a spacer")
                }
                .frame(width: 120, height: 40)
                VStack(spacing: 4) {
                    Text("At the top")
                    Text("In the middle")
                    Text("Past the end")
                }
                .frame(width: 100, height: 40, alignment: .top)
                VStack(spacing: 4) {
                    Color.blue.opacity(0.3).frame(height: 40).accessibilityLabel("A color of 40")
                    Text("Beside a view with a height of its own")
                }
                .frame(width: 100, height: 40)
                HStack(spacing: 4) {
                    Text("A label too long for its row").lineLimit(1)
                    Text("End")
                }
                .frame(width: 100, height: 40)
            }
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_tightstack_session")
public func tepui_demo_create_winui_tightstack_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepTightStackDemoView() }
    } ?? 0
}

/// Three buttons of each size in a box just high enough for them on Windows, and in one that isn't (`layout.fits-buttons`).
public struct TepFitsButtonsDemoView: View {
    static let heights: [(size: ControlSize, height: CGFloat)] = [(.mini, 24), (.small, 28), (.regular, 32), (.large, 40), (.extraLarge, 48)]

    public init() {}

    private func box(_ size: ControlSize, height: CGFloat) -> some View {
        Color.gray.opacity(0.2).frame(width: 150, height: height).overlay {
            ViewThatFits(in: .vertical) {
                VStack(spacing: 4) {
                    ForEach(1..<4) { number in Button("\(size.rawValue) \(number)") {} }
                }
                Text("\(size.rawValue) low")
            }
        }
    }

    /// Columns of one width, whose ideal is that of the widest button.
    private struct EqualColumns: TepCore.Layout {
        func column(_ width: CGFloat?, _ subviews: Subviews) -> CGFloat {
            width.map { ($0 - 10) / 2 } ?? subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        }
        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            let column = column(proposal.width, subviews)
            return CGSize(width: 2 * column + 10, height: subviews.map { $0.sizeThatFits(.init(width: column, height: nil)).height }.max() ?? 0)
        }
        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            let column = column(bounds.width, subviews)
            for (index, view) in subviews.enumerated() {
                view.place(at: CGPoint(x: bounds.minX + CGFloat(index) * (column + 10), y: bounds.minY), proposal: .init(width: column, height: nil))
            }
        }
    }

    /// Knows its width only once the box around it has been laid out.
    private struct LatePair: View {
        @State private var box: CGSize?

        var body: some View {
            let buttons = ForEach(["Keep", "Discard"], id: \.self) { title in
                Button {} label: { Text("Late \(title)").frame(maxWidth: .infinity) }
            }
            ZStack {
                Color.gray.opacity(0.2).onGeometryChange(for: CGSize.self) { $0.size } action: { box = $0 }
                VStack {
                    ViewThatFits(in: .horizontal) {
                        EqualColumns { buttons }
                        VStack(spacing: 10) { buttons }
                    }
                    .frame(maxWidth: box.map { min($0.width, 300) - 36 })
                    Text("Middle")
                }
                .buttonStyle(.bordered)
            }
            .frame(width: 420, height: 80)
        }
    }

    private func pair(_ name: String, width: CGFloat) -> some View {
        let buttons = ForEach(["Keep", "Discard"], id: \.self) { title in
            Button {} label: { Text("\(name) \(title)").frame(maxWidth: .infinity) }
        }
        return ViewThatFits(in: .horizontal) {
            EqualColumns { buttons }
            VStack(spacing: 10) { buttons }
        }
        .buttonStyle(.bordered)
        .frame(width: width)
        .background(Color.gray.opacity(0.2))
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 8) {
                ForEach(Self.heights, id: \.size) { size, height in
                    VStack(spacing: 12) {
                        Button("\(size.rawValue) free") {}
                        box(size, height: height * 3 + 8)
                        box(size, height: height * 3 + 6)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(size)
                }
            }
            HStack(alignment: .top, spacing: 20) {
                pair("Wide", width: 340)
                pair("Narrow", width: 180)
                VStack {
                    ForEach([132, 124], id: \.self) { width in
                        VStack {
                            ViewThatFits(in: .horizontal) {
                                Text("Long in \(width)").frame(width: 100)
                                Text("Short in \(width)")
                            }
                            .padding(.horizontal, 16)
                        }
                        .frame(width: CGFloat(width))
                        .background(Color.gray.opacity(0.2))
                    }
                }
            }
            LatePair()
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_fitsbuttons_session")
public func tepui_demo_create_winui_fitsbuttons_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepFitsButtonsDemoView() }
    } ?? 0
}

/// Texts whose parts have their own styles, and links (`text.runs`, `text.link`, `link.open-url`).
public struct TepStyledTextDemoView: View {
    @State private var opened = "nothing"
    @State private var isPlain = false

    public init() {}

    /// In steps, as one sum takes Swift 6.2 too long.
    private var styles: Text {
        let first: Text = Text("Plain, ") + Text("bold").bold() + Text(", ") + Text("italic").italic() + Text(", ")
        let second: Text = Text("large").font(.title) + Text(", ") + Text("struck").strikethrough() + Text(", ")
        let third: Text = Text("under").underline() + Text(", ") + Text("code").monospaced() + Text(" and ")
        let last: Text = Text("red").foregroundColor(.red) + Text(" in one text, long enough to wrap.")
        return first + second + third + last
    }

    private var symbols: Text {
        let star = Text(Image(systemName: "star.fill")).foregroundColor(.orange), trash = Text(Image(systemName: "trash")).bold()
        return star + Text(" Marked, then ") + trash + Text(" deleted")
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            styles.frame(width: 260, alignment: .leading)
            Text("Read [the guide](https://example.com/guide) **first**.")
            Text("Opened \(opened)")
            Link("The site", destination: URL(string: "https://example.com/site")!)
            Menu("Links") {
                Link("The shop", destination: URL(string: "https://example.com/shop")!)
            }
            isPlain ? Text("Same words") : Text("Same ") + Text("words").bold()
            symbols
            isPlain ? Text("No symbol") : Text(Image(systemName: "star")) + Text(" One symbol")
            Text("11:11").monospacedDigit()
            Text("88:88").monospacedDigit()
            Text("11:11 ")
            (Text(Image(systemName: "folder")) + Text(" Large")).font(.largeTitle)
            Button { } label: { Text(Image(systemName: "plus")) + Text(" Add item") }
            Button("Switch") { isPlain.toggle() }
        }
        .padding(16)
        .environment(\.openURL, OpenURLAction { url in
            opened = url.absoluteString
            return .handled
        })
    }
}

@_cdecl("tepui_demo_create_winui_styledtext_session")
public func tepui_demo_create_winui_styledtext_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepStyledTextDemoView() }
    } ?? 0
}

/// Texts with images among their words (`text.picture`).
public struct TepTextPicturesDemoView: View {
    @State private var opened = "nothing"
    @State private var isPlain = false
    private static var marked: AttributedString {
        var words = AttributedString("highlighted")
        words[AttributeScopes.TepTextAttributes.BackgroundColorAttribute.self] = .yellow
        return words
    }
    /// 80 by 40 red pixels.
    private static let red = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAFAAAAAoCAIAAADmAupWAAAAQ0lEQVR42u3PMQ0AAAgDsEmZf1VIwQUPTWqgmfaVCAsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsLCwsL31pKqhDTItne2gAAAABJRU5ErkJggg==")!

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            isPlain ? Text("No picture") : Text("A \(Image(data: Self.red, scale: 2)) picture")
            (Text("Mark \(Image(data: Self.red, scale: 2)) ") + Text(Self.marked) + Text(" [a link](https://example.com/pictured)"))
            Text("\(Image(data: Self.red, scale: 2)) one line that has to get smaller to fit")
                .lineLimit(1).minimumScaleFactor(0.5).frame(width: 200)
            List {
                Section { Text("Row") } header: { Text("\(Image(data: Self.red, scale: 4)) Heading") }
            }
            .frame(height: 120)
            Text("Opened \(opened)")
            Button("Switch") { isPlain.toggle() }
        }
        .padding(16)
        .environment(\.openURL, OpenURLAction { url in
            opened = url.absoluteString
            return .handled
        })
    }
}

@_cdecl("tepui_demo_create_winui_textpictures_session")
public func tepui_demo_create_winui_textpictures_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepTextPicturesDemoView() }
    } ?? 0
}

/// A sidebar of tabs with titles, actions and views around them (`tabs.sections`), whose tabs people can hide (`tabs.editing`).
public struct TepTabSidebarDemoView: View {
    @State private var place = "home"
    @State private var added = 0
    @State private var customization = TabViewCustomization()

    public init() {}

    public var body: some View {
        TabView(selection: $place) {
            Tab("Home", systemImage: "house", value: "home") { Text("Page home, added \(added)") }
            TabSection("Library") {
                Tab("Songs", systemImage: "star", value: "songs") { Text("Page songs") }.badge(4).customizationID("songs")
                Tab("Albums", systemImage: "heart", value: "albums") { Text("Page albums") }.customizationID("albums")
            }
            .sectionActions { Button("Add") { added += 1 } }
            .customizationID("library")
            Tab("About", systemImage: "info.circle", value: "about") { Text("Page about") }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tabViewSidebarHeader { Text("Pane header") }
        .tabViewSidebarFooter { Text("Pane footer") }
        .tabViewCustomization($customization)
    }
}

@_cdecl("tepui_demo_create_winui_tabsidebar_session")
public func tepui_demo_create_winui_tabsidebar_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepTabSidebarDemoView() }
    } ?? 0
}

/// A menu that the title of a page opens, and a title in the middle, in windows with one to three
/// columns (`nav.title-menu`).
public struct TepTitleMenuDemoView: View {
    @State private var columns = 1
    @State private var renamed = 0
    @State private var isCentered = false
    @State private var isTitled = true

    public init() {}

    public var body: some View {
        ZStack { // the same outer view for every layout
            switch columns {
            case 1: NavigationStack { page }
            case 2: NavigationSplitView { side } detail: { page }
            default: NavigationSplitView { side } content: { Text("Middle") } detail: { page.toolbar { Button("Extra") {} } }
            }
        }
    }

    private var side: some View { List { Text("Side") } }

    private var page: some View {
        VStack(spacing: 12) {
            Text("Page \(columns), renamed \(renamed)")
            Button("More Columns") { columns += 1 }
            Button("Center") { isCentered.toggle() }
            Button("Title") { isTitled.toggle() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(isTitled ? "Report \(renamed)" : "")
        .toolbarTitleAlignment(isCentered ? .center : .automatic)
        .toolbarTitleMenu { Button("Rename") { renamed += 1 } }
    }
}

@_cdecl("tepui_demo_create_winui_titlemenu_session")
public func tepui_demo_create_winui_titlemenu_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepTitleMenuDemoView() }
    } ?? 0
}

/// An alert with a field, a warning sign and a box to tick (`present.alert.options`), and a window
/// that asks before it closes (`present.close-question`).
public struct TepDialogOptionsDemoView: View {
    @State private var isRenaming = false
    @State private var isPlain = false
    @State private var name = "Old"
    @State private var isSuppressed = false
    @State private var asks = true
    @State private var answer = "none"

    public init() {}

    public var body: some View {
        VStack(spacing: 12) {
            Text("Name \(name), suppressed \(isSuppressed ? "yes" : "no"), answer \(answer)")
            Button("Rename") { isRenaming = true }
            Button("Plain Alert") { isPlain = true }
            Toggle("Ask first", isOn: $asks)
        }
        .padding(16)
        .alert("Rename the item?", isPresented: $isRenaming) {
            TextField("Name", text: $name)
            Button("Rename It") { answer = "renamed" }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Others see the new name.")
        }
        .dialogSeverity(.critical)
        .dialogSuppressionToggle("Never ask again", isSuppressed: $isSuppressed)
        .background {
            Text("").alert("No symbol", isPresented: $isPlain) { Button("Fine") {} }
                .dialogIcon(Image("Harness Logo"))
        }
        .dismissalConfirmationDialog("Close without saving?", shouldPresent: asks) {
            Button("Close Anyway", role: .destructive) {}
            Button("Stay", role: .cancel) { answer = "stayed" }
        }
    }
}

/// An app with windows of several kinds (`scenes.windows`, `scenes.window-limits`).
struct TepWindowsDemoApp: App {
    private struct Main: View {
        @Environment(\.openWindow) private var openWindow
        @Environment(\.pushWindow) private var pushWindow
        @Environment(\.dismissWindow) private var dismissWindow
        @State private var resizes = "none"

        var body: some View {
            VStack(spacing: 8) {
                Text("Resizing: \(resizes)")
                Button("Open Fixed") { openWindow(id: "fixed") }
                Button("Close Fixed") { dismissWindow(id: "fixed") }
                Button("Push Small") { pushWindow(id: "small") }
                Button("Close Small") { dismissWindow(id: "small") }
                Button("Open Tools") { openWindow(id: "tools") }
                Button("Close Tools") { dismissWindow(id: "tools") }
                Button("Open Placed") { openWindow(id: "placed") }
                Button("Open Beside") { openWindow(id: "beside") }
            }
            .padding(20)
            .onInteractiveResizeChange { resizes += $0 ? ", starts" : ", stops" }
        }
    }

    private struct Small: View {
        @State private var isLong = false
        var body: some View {
            Text(isLong ? "Much longer content than at the start" : "Short content").padding(24)
                .task {
                    try? await Task.sleep(for: .milliseconds(1800))
                    isLong = true
                }
        }
    }

    var body: some Scene {
        WindowGroup("Windows", id: "main") { Main() }
        Window("Fixed Window", id: "fixed") {
            Text("People can only look").frame(minWidth: 200, minHeight: 100)
                .windowDismissBehavior(.disabled).windowMinimizeBehavior(.disabled).windowResizeBehavior(.disabled)
        }
        .defaultSize(width: 420, height: 300)
        Window("Small Window", id: "small") { Small() }.windowResizability(.contentSize).defaultPosition(.bottomTrailing)
        // The chosen row has the focus first (`scenes.first-focus`).
        UtilityWindow("Tool Window", id: "tools") {
            List(["Tools"], id: \.self, selection: .constant("Tools")) { Label($0, systemImage: "hammer").badge(1) }
        }
        .defaultPosition(.topLeading)
        Window("Placed Window", id: "placed") { Text("Placed").frame(maxWidth: .infinity, maxHeight: .infinity) }
            .defaultWindowPlacement { content, context in
                let size = content.sizeThatFits(ProposedViewSize(width: 340, height: nil))
                let area = context.defaultDisplay.visibleRect
                return WindowPlacement(CGPoint(x: area.minX + 100, y: area.minY + 50), size: CGSize(width: size.width + 60, height: area.height / 2))
            }
        Window("Beside Window", id: "beside") { Text("Beside").frame(maxWidth: .infinity, maxHeight: .infinity) }
            .defaultWindowPlacement { _, context in
                WindowPlacement(context.windows.first { $0.id == "main" }.map { .trailing($0) }, width: 200, height: 150)
            }
    }
}

@_cdecl("tepui_demo_create_winui_windows_session")
public func tepui_demo_create_winui_windows_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(TepWindowsDemoApp()) } ?? 0
}

@MainActor @Observable
final class TepFirstWindowModel {
    var pages = 0
    var made = 0
    var link = "none"
}

/// An app that goes on without its first window, and says which of several is active (`scenes.first-window`,
/// `scenes.several-windows`).
struct TepFirstWindowDemoApp: App {
    private struct Page: View {
        let model: TepFirstWindowModel
        @Environment(\.openWindow) private var openWindow
        @Environment(\.appearsActive) private var isActive
        @Environment(\.supportsMultipleWindows) private var hasSeveral
        @State private var number = 0
        @State private var isDetailed = false
        @State private var hasSheet = false

        var body: some View {
            VStack(spacing: 8) {
                Text("Page \(number) is \(isActive ? "active" : "not active")")
                Text("\(model.pages) shown")
                Text("The last link came to \(model.link)")
                Text(hasSeveral ? "More windows can open" : "This is the only window")
                Button("New Page") { openWindow(id: "page") }
                Button("Open Notes") { openWindow(id: "notes") }
                Button("Details") { isDetailed.toggle() }
                Button("Show Sheet") { hasSheet = true }
            }
            .padding(20)
            .navigationTitle(isDetailed ? "Details" : "Page \(number)")
            .sheet(isPresented: $hasSheet) { Button("Done") { hasSheet = false }.padding(20).navigationTitle("Sheet") }
            .onAppear {
                model.made += 1
                model.pages += 1
                number = model.made
            }
            .onDisappear { model.pages -= 1 }
            .onOpenURL { model.link = "page \(number)\($0.isFileURL ? " with \($0.lastPathComponent)" : "")" }
        }
    }

    private struct Notes: View {
        let model: TepFirstWindowModel
        var body: some View { Text("Notes, pages: \(model.pages)").padding(20) }
    }

    @State private var model = TepFirstWindowModel()

    var body: some Scene {
        WindowGroup("Page", id: "page") { Page(model: model) }.defaultSize(width: 520, height: 420)
        Window("Notes", id: "notes") { Notes(model: model) }
    }
}

@_cdecl("tepui_demo_create_winui_firstwindow_session")
public func tepui_demo_create_winui_firstwindow_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(TepFirstWindowDemoApp()) } ?? 0
}

/// An app with a window for each value, which starts with that of the first (`scenes.window-values`).
struct TepWindowValuesDemoApp: App {
    private struct Page: View {
        let map: Int
        @Environment(\.openWindow) private var openWindow
        @Environment(\.appearsActive) private var isActive
        var body: some View {
            VStack(spacing: 8) {
                Text("Map \(map) is \(isActive ? "active" : "not active")")
                Button("Open 1") { openWindow(value: 1) }
                Button("Open 2") { openWindow(value: 2) }
            }
            .padding(20)
        }
    }

    var body: some Scene {
        WindowGroup("Map", id: "map", for: Int.self) { $map in Page(map: map) } defaultValue: { 1 }
            .defaultSize(width: 520, height: 420)
    }
}

@_cdecl("tepui_demo_create_winui_windowvalues_session")
public func tepui_demo_create_winui_windowvalues_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(TepWindowValuesDemoApp()) } ?? 0
}

@_cdecl("tepui_demo_create_winui_dialogs_session")
public func tepui_demo_create_winui_dialogs_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepDialogOptionsDemoView() }
    } ?? 0
}

/// Views that follow the size of their window, quickly, now and then or slowly (`resize.quick`,
/// `resize.share`, `resize.slow`), and
/// one with another layout at its own width than at the window's (`resize.first`), and one that
/// makes way for another in a narrower window (`resize.switch`). Rows with a reader each come as the
/// window gets higher (`resize.rows`).
public struct TepResizeDemoView: View {
    @Environment(\.viewportSize) private var window
    @State private var narrowBelow: CGFloat = 0
    @State private var hasRows = false
    /// What the reader takes for a size, in seconds.
    @State private var pause = 0.0
    @State private var isOpen = false
    @State private var evaluations = Evaluations()

    @MainActor
    private final class Evaluations {
        var count = 0
        func add(pause: Double) -> Int {
            // Counts the time out: a sleep can take half as long again.
            let end = ContinuousClock.now + .seconds(pause)
            while ContinuousClock.now < end {}
            count += 1
            return count
        }
    }

    private func slowText() -> String {
        if pause > 0 { Thread.sleep(forTimeInterval: 0.05) }
        return ""
    }

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Window \(Int(window.width))")
            HStack {
                // A size has the reader evaluated twice.
                Button("Steady") { pause = 0.02 }
                Button("Slow") { pause = 0.15 }
            }
            Button("Open") { isOpen = true }
            Button("Split") { narrowBelow = window.width }
            Button("Rows") { hasRows = true }
            HStack {
                if window.width < narrowBelow {
                    GeometryReader { geometry in
                        HStack(spacing: 0) {
                            Text(verbatim: "Below \(Int(geometry.size.width))\(slowText())")
                            // Its size follows from the outer one's, so it has a second one.
                            HStack { GeometryReader { inner in Text(verbatim: "Part \(Int(inner.size.width))") } }
                                .frame(width: geometry.size.width / 3)
                        }
                    }
                } else {
                    GeometryReader { geometry in Text(verbatim: "Beside \(Int(geometry.size.width))") }
                }
            }
            .frame(width: 150, height: 20)
            if isOpen {
                // The frame is the stack's: a reader with one of its own knows its size.
                HStack {
                    GeometryReader { geometry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: geometry.size.width < 300 ? "Narrow layout" : "Wide layout")
                            HStack {
                                GeometryReader { inner in Text(verbatim: "Inner \(Int(inner.size.width))") }
                            }
                            .frame(width: 100, height: 20)
                        }
                    }
                }
                .frame(width: 200, height: 50)
            }
            GeometryReader { geometry in
                Text(verbatim: "Reader \(Int(geometry.size.width)) count \(evaluations.add(pause: pause))")
            }
            if hasRows {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(0..<1000) { row in
                            HStack { GeometryReader { geometry in Text(verbatim: "Row \(row) \(Int(geometry.size.width))") } }
                                .frame(width: 120, height: 4)
                        }
                    }
                }
            } else {
                GeometryReader { geometry in
                    Color.teal.frame(width: geometry.size.width, height: geometry.size.height)
                        .accessibilityIdentifier("kept ratio")
                }
                .aspectRatio(4, contentMode: .fit)
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_resize_session")
public func tepui_demo_create_winui_resize_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepResizeDemoView() }
    } ?? 0
}

/// A form taller than its window, with a field, a labelled row and a button in it.
public struct TepFormDemoView: View {
    @State private var name = "Draft"
    @State private var saves = 0

    public init() {}

    public var body: some View {
        Form {
            Section {
                TextField("Name, saved \(saves) times", text: $name)
                HStack {
                    Text("Owner")
                    Spacer()
                    Text("Nobody")
                }
                Button("Save draft") { saves += 1 }
                Button("Clear name") { name = "" }
                LabeledContent("City") { TextField("The city", text: .constant("")) }
                LabeledContent("Country of residence") { TextField("The country", text: .constant("")) }
                TextField("Nickname", text: .constant("Bee"), prompt: Text("Short name"))
                SecureField("Door code", text: .constant(""), prompt: Text("Six digits"))
            } header: {
                Text("Details")
            } footer: {
                Text("Drafts stay on this device.")
            }
            Section("History") {
                ForEach(0..<40, id: \.self) { index in
                    Text("Entry \(index) of \(saves)")
                }
            }
            // Several sections with one alert and one dialog, as an account page has.
            Group {
                Section("Plan") { Text("Free") }
                Section("Devices") { Text("This computer") }
                if saves > 0 { Section("Notice") { Text("Saved to this computer") } }
            }
            .confirmationDialog("Leave?", isPresented: .constant(false)) { Button("Leave") {} }
            .alert("Delete?", isPresented: .constant(false)) { Button("Delete") {} }
        }
    }
}

/// Creates a live WinUI 3 session hosting `TepFormDemoView`.
@_cdecl("tepui_demo_create_winui_form_session")
public func tepui_demo_create_winui_form_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepFormDemoView()
        }
    } ?? 0
}

/// Structural containers, navigation chrome, custom Layout & fullScreenCover conformance (`containers.*`).
public struct TepContainersDemoView: View {
    @State private var showInspector = false
    @State private var showCover = false
    @State private var showImporter = false
    @State private var refreshed = 0
    @State private var items = ["Alpha", "Beta", "Gamma"]
    @State private var selectedTab = 0

    private let outlineRoots: [TepOutlineItem] = [
        TepOutlineItem(id: "root", title: "Root Folder", children: [
            TepOutlineItem(id: "leaf", title: "Child Leaf", children: nil),
        ]),
    ]

    public init() {}

    public var body: some View {
        NavigationView {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Containers & Layout Conformance")
                            .font(.headline)
                            .ignoresSafeArea()

                        ScrollView(.horizontal) {
                            HStack(spacing: 8) {
                                Button("Toggle Inspector") { showInspector.toggle() }
                                Button("Show Cover") { showCover = true }
                                Button("Import File") { showImporter = true }
                                EditButton()
                                ShareLink("Share", item: "https://github.com/vindhyadatascience/TepUI")
                            }
                        }

                        let transform = CGAffineTransform(translationX: 12, y: 4)
                        Text("Transform tx: \(Int(transform.tx)) | Refreshed: \(refreshed)")

                        AnyLayout(TepCompactRowLayout()) {
                            Text("Layout A")
                            Text("Layout B")
                        }

                        ScrollView(.horizontal) {
                            LazyHStack(spacing: 8) {
                                ForEach(0..<4, id: \.self) { idx in
                                    Text("Chip \(idx)").id("chip-\(idx)")
                                }
                            }
                        }
                        Button("Scroll Chip 3") {
                            proxy.scrollTo("chip-3", anchor: .trailing)
                        }

                        OutlineGroup(outlineRoots, children: \.children) { node in
                            Text(node.title)
                        }

                        HSplitView {
                            Text("Left Split")
                            VSplitView {
                                Text("Top Right")
                                Text("Bottom Right")
                            }
                        }
                        .frame(height: 80)

                        List {
                            Button("Row Sheet") {}
                                .sheet(isPresented: .constant(false)) { Text("Row sheet body") }
                            Button("Row Action") {}
                                .buttonStyle(.bordered)
                            ForEach(items, id: \.self) { row in
                                Text("Row \(row)")
                                    .swipeActions {
                                        Button("Archive") {}
                                    }
                            }
                            .onDelete { offsets in
                                for idx in offsets.sorted(by: >) where items.indices.contains(idx) {
                                    items.remove(at: idx)
                                }
                            }
                            .onMove { from, to in
                                guard let first = from.first, items.indices.contains(first) else { return }
                                let moved = items.remove(at: first)
                                let dest = min(max(0, to), items.count)
                                items.insert(moved, at: dest)
                            }
                        }
                        .frame(height: 110)
                        .refreshable { refreshed += 1 }

                        TabView(selection: $selectedTab) {
                            TabSection("Workspace") {
                                Tab("Feed", systemImage: "list.bullet", value: 0) {
                                    Text("Tab Feed Content")
                                }
                                Tab("Saved", systemImage: "bookmark", value: 1) {
                                    Text("Tab Saved Content")
                                }
                            }
                        }
                        .frame(height: 110)
                    }
                    .padding(16)
                }
            }
            .inspector(isPresented: $showInspector) {
                Text("Inspector Panel")
                    .padding(12)
            }
            .fullScreenCover(isPresented: $showCover) {
                VStack(spacing: 8) {
                    Text("Full Screen Cover Body")
                    Button("Close Cover") { showCover = false }
                        .keyboardShortcut(.cancelAction)
                }
                .padding(16)
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.plainText]) { _ in }
        }
    }
}

/// Long lists: rows are built as they scroll into view.
public struct TepLongListsDemoView: View {
    @State private var opened = "none"
    @State private var filtered = false
    @State private var switched = true

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Opened: \(opened)")
                Button("Filter") { filtered.toggle() }
            }
            HStack(spacing: 16) {
                List {
                    Text("Before the section")
                    Section("Long section") {
                        ForEach(0..<(filtered ? 70 : 1000)) { row in
                            Button {
                                opened = "\(row)"
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("List row \(row)")
                                    if row % 3 == 0 || row % 50 < 10 { Text("Some rows are taller") }
                                }
                            }
                        }
                    }
                }
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(0..<1000) { row in
                            Text("Stack row \(row)")
                            Divider()
                        }
                    }
                }
                List {
                    Section("Short section") {
                        Button("Button row") {}
                        HStack {
                            Text("Plain row")
                            Spacer()
                            Text("End")
                        }
                        Toggle("Switch in a list", isOn: $switched)
                        Text("Inset row").listRowInsets(EdgeInsets(top: 0, leading: 40, bottom: 0, trailing: 0))
                    }
                    Section {
                        Text("Row under a header view")
                    } header: {
                        Text("Header view")
                    }
                    ForEach(0..<50) { row in Text("Short row \(row)") }
                }
            }
        }
        .padding(12)
    }
}

/// Three columns whose detail has a title too long for the row it shares with its toolbar.
public struct TepLongTitleDemoView: View {
    @State private var showsPage = true

    public init() {}

    public var body: some View {
        NavigationSplitView {
            List { Text("Sidebar") }.navigationSplitViewColumnWidth(110)
        } content: {
            List { Text("Content") }.navigationSplitViewColumnWidth(110)
        } detail: {
            // toolbar.page: the page's own item, beside the ones every page has.
            Group {
                if showsPage {
                    Text("Detail")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .toolbar { ToolbarItem(placement: .primaryAction) { Button("Own") {} } }
                } else {
                    Text("Other page")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
                .navigationTitle("A page title much too long for the row it shares with a toolbar in a window")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) { Button("First") { showsPage.toggle() } }
                    ToolbarItem(placement: .primaryAction) { Button("Second") {} }
                }
        }
    }
}

@_cdecl("tepui_demo_create_winui_longtitle_session")
public func tepui_demo_create_winui_longtitle_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepLongTitleDemoView()
        }
    } ?? 0
}

/// Views that take all the space they are offered, held to an aspect ratio.
public struct TepAspectRatioDemoView: View {
    public init() {}

    private func canvas() -> some View {
        Canvas { context, size in
            context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: size.height)), with: .color(.blue))
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                // layout.aspect-ratio.spacer: the spacer has what the view leaves.
                VStack(spacing: 0) {
                    GeometryReader { _ in Color.red }
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityIdentifier("reader over spacer")
                    Text("Below")
                    Spacer(minLength: 0)
                }
                .frame(width: 120, height: 200)
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        canvas()
                            .aspectRatio(1, contentMode: .fit)
                            .accessibilityIdentifier("nested")
                            .overlay { Text("Over") }
                        Text("Caption")
                    }
                    Spacer(minLength: 0)
                }
                .frame(width: 120, height: 200)
                // layout.aspect-ratio.share: a view without a ratio still gets its share.
                VStack(spacing: 0) {
                    Color.green
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityIdentifier("beside color")
                    Color.orange.accessibilityIdentifier("color")
                }
                .frame(width: 120, height: 200)
            }
            HStack(alignment: .top, spacing: 8) {
                HStack(spacing: 0) {
                    canvas()
                        .aspectRatio(2, contentMode: .fit)
                        .accessibilityIdentifier("canvas beside spacer")
                    Spacer(minLength: 0)
                }
                .frame(width: 200, height: 60)
                HStack(spacing: 0) {
                    GeometryReader { _ in Color.red }
                        .aspectRatio(2, contentMode: .fit)
                        .accessibilityIdentifier("reader beside spacer")
                    Spacer(minLength: 0)
                }
                .frame(width: 200, height: 60)
                // layout.aspect-ratio.frame: centered in a frame of another ratio.
                Color.red
                    .aspectRatio(1, contentMode: .fit)
                    .accessibilityIdentifier("in frame")
                    .frame(width: 120, height: 60)
                Color.red
                    .aspectRatio(1, contentMode: .fill)
                    .accessibilityIdentifier("fill")
                    .frame(width: 120, height: 60)
            }
            HStack(alignment: .top, spacing: 8) {
                // layout.aspect-ratio.scroll: the unlimited side follows from the other.
                ScrollView {
                    canvas()
                        .aspectRatio(2, contentMode: .fit)
                        .accessibilityIdentifier("unlimited height")
                }
                .frame(width: 120, height: 40)
                ScrollView(.horizontal) {
                    GeometryReader { _ in Color.red }
                        .aspectRatio(2, contentMode: .fit)
                        .accessibilityIdentifier("unlimited width")
                }
                .frame(width: 60, height: 40)
                ZStack {
                    Color.red
                        .aspectRatio(2, contentMode: .fit)
                        .accessibilityIdentifier("capped")
                        .frame(minWidth: 40, maxWidth: 100)
                }
                .frame(width: 120, height: 100)
                VStack(spacing: 0) {
                    Color.red
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityIdentifier("padded")
                        .padding(10)
                }
                .frame(width: 120, height: 140)
            }
        }
        .padding()
    }
}

/// layout.overlay.*: a view alone decides the size, and what is over or behind it gets that size.
public struct TepOverlaySizesDemoView: View {
    @State private var isNarrow = false
    public init() {}

    private func meter() -> some View {
        VStack(spacing: 2) {
            Text("M")
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    Rectangle().fill(.gray).frame(height: geometry.size.height * 0.25)
                    Rectangle().fill(.blue).frame(height: geometry.size.height * 0.75).accessibilityIdentifier("level")
                }
            }
            .accessibilityIdentifier("meter").frame(width: 20)
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                // layout.overlay.fits: a meter hangs off a square that the width limits.
                VStack(spacing: 0) {
                    Button("Top") { isNarrow.toggle() }.buttonStyle(.plain)
                    GeometryReader { geometry in
                        ZStack {
                            Canvas { context, size in
                                context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: size.height)), with: .color(.red))
                                context.fill(Path(CGRect(x: 0, y: 0, width: size.width / 4, height: size.height / 4)), with: .color(.green))
                            }
                            .accessibilityIdentifier("drawing")
                            Color.clear.frame(width: geometry.size.width, height: geometry.size.height).accessibilityIdentifier("inside")
                        }
                    }
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityIdentifier("square")
                        .overlay { Color.clear }
                        .overlay(alignment: .leading) { meter().fixedSize(horizontal: true, vertical: false).offset(x: -30) }
                    Text("Bottom")
                }
                .frame(width: isNarrow ? 60 : 120, height: 240)
                .padding(.leading, 30)
                // The same with a height that limits it.
                HStack(spacing: 0) {
                    Color.red
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityIdentifier("low square")
                        .background { GeometryReader { _ in Color.blue }.accessibilityIdentifier("back").padding(-5) }
                    Text("After")
                }
                .frame(width: 240, height: 80)
            }
            HStack(alignment: .top, spacing: 40) {
                // layout.overlay.larger: it reaches past the view and moves nothing.
                Color.red.frame(width: 40, height: 20).accessibilityIdentifier("small")
                    .overlay { Color.green.frame(width: 60, height: 60).accessibilityIdentifier("large") }
                Color.red.frame(width: 40, height: 20).accessibilityIdentifier("cornered")
                    .overlay(alignment: .topTrailing) { Color.green.frame(width: 60, height: 60).accessibilityIdentifier("large corner") }
                Color.red.frame(width: 40, height: 40)
                    .overlay(alignment: .bottomTrailing) { HStack(spacing: 0) { Color.green.frame(width: 35, height: 10); Color.blue.frame(width: 35, height: 10) }.accessibilityIdentifier("wide row") }
                Text("Row").accessibilityIdentifier("row end")
            }
            .padding(30)
            HStack(alignment: .top, spacing: 16) {
                // layout.overlay.text: text over a view wraps at the view's width; behind a text it is as large as that.
                Color.red.frame(width: 80, height: 60).overlay { Text("Several words here") }
                Text("Behind this").background { Color.yellow.accessibilityIdentifier("behind") }
                    .padding(10).background(Color.gray).accessibilityIdentifier("card")
                Color.red.frame(maxWidth: .infinity).frame(height: 30).accessibilityIdentifier("greedy")
                    .overlay(alignment: .trailing) { GeometryReader { _ in Color.green }.accessibilityIdentifier("over greedy") }
            }
            .frame(width: 400, height: 80, alignment: .top)
        }
        .padding()
    }
}

/// layout.frame.padding: padding inside a frame takes its room from the frame.
public struct TepPaddedFramesDemoView: View {
    @State private var count = 0
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(spacing: 0) { Color.red.accessibilityIdentifier("in stack") }
                    .padding(.leading, 30).frame(width: 150, height: 60)
                ZStack { Color.red.accessibilityIdentifier("in layers") }
                    .padding(10).frame(width: 100, height: 60)
                Color.red.accessibilityIdentifier("color").padding(10).frame(width: 100, height: 60)
                Text("End")
            }
            HStack(alignment: .top, spacing: 10) {
                HStack(spacing: 0) { Color.red.accessibilityIdentifier("in row") }
                    .padding(10).frame(width: 100, height: 60).background(Color.gray)
                VStack(spacing: 0) { Text("Wide enough") }
                    .padding(20).frame(minWidth: 200, minHeight: 80).background(Color.gray)
                Button("Add \(count)") { count += 1 }.padding(10).frame(width: 120, height: 60)
                Text("End 2")
            }
            HStack(alignment: .top, spacing: 10) {
                Text("A").frame(width: 40, height: 20).padding(2).background(Color.gray)
                Color.red.accessibilityIdentifier("padded color").frame(width: 40, height: 20).padding(2).background(Color.gray)
                VStack(spacing: 0) { Color.red.accessibilityIdentifier("in padded stack") }
                    .frame(width: 40, height: 20).padding(5).background(Color.gray)
                VStack(spacing: 0) { Text("B") }
                    .frame(minWidth: 60, minHeight: 20).padding(5).background(Color.gray)
                Text("End 3")
            }
            // Only the padding around a button shows the background, whatever the button's width.
            HStack(alignment: .top, spacing: 10) {
                Button("Go") {}.buttonStyle(.borderedProminent).padding(10).background(Color.gray)
                VStack(spacing: 0) {
                    Button { } label: { Text("Go wide").frame(maxWidth: .infinity) }
                        .buttonStyle(.borderedProminent).padding(10).background(Color.gray)
                }
                .frame(width: 200)
                // Its text alone would make it lower than the others.
                Button { } label: { Text("Go small").font(.caption) }
                    .buttonStyle(.borderedProminent).padding(10).background(Color.gray)
            }
        }
        .padding()
    }
}

/// layout.frame.stack: in a frame wider than it needs, a stack's children stay lined up with each other,
/// and the frame's alignment places them as one block. A view with its background or overlay, and layers, are such a block too.
public struct TepStackFramesDemoView: View {
    @State private var isTurned = false

    public init() {}

    private func lines(_ name: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.red.frame(width: 40, height: 20).accessibilityIdentifier("\(name) short")
            Color.blue.frame(width: 80, height: 20).accessibilityIdentifier("\(name) long")
        }
    }

    private func backed(_ name: String) -> some View {
        Color.red.frame(width: 40, height: 20).accessibilityIdentifier("\(name) view")
            .background(RoundedRectangle(cornerRadius: 4).fill(Color.blue).accessibilityIdentifier("\(name) ground"))
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Color.gray.frame(width: 10, height: 40).accessibilityIdentifier("start")
                lines("centered").frame(width: 200)
                lines("trailing").frame(width: 200, alignment: .trailing)
                lines("corner").frame(width: 200, height: 60, alignment: .topLeading)
            }
            HStack(alignment: .top, spacing: 10) {
                HStack(alignment: .top, spacing: 0) {
                    Color.red.frame(width: 20, height: 20).accessibilityIdentifier("row short")
                    Color.blue.frame(width: 20, height: 40).accessibilityIdentifier("row long")
                }
                .frame(height: 100)
                VStack(alignment: .leading, spacing: 0) {
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("filled short")
                    Color.blue.frame(height: 20).accessibilityIdentifier("filled long")
                }
                .frame(width: 200)
                lines("widest").frame(maxWidth: .infinity)
            }
            .frame(width: 650)
            HStack(alignment: .top, spacing: 10) {
                backed("least").frame(minWidth: 200, alignment: .leading)
                Color.red.frame(width: 40, height: 20).accessibilityIdentifier("under view")
                    .overlay(alignment: .topLeading) { Color.green.frame(width: 10, height: 10).accessibilityIdentifier("under mark") }
                    .frame(width: 200, height: 60, alignment: .bottomTrailing)
                ZStack(alignment: .leading) {
                    Color.blue.frame(width: 80, height: 20).accessibilityIdentifier("layers long")
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("layers short")
                }
                .frame(width: 200, alignment: .trailing)
            }
            backed("most").frame(maxWidth: .infinity, alignment: .trailing).frame(width: 650)
            HStack(alignment: .top, spacing: 10) {
                ZStack(alignment: .topLeading) {
                    Color.blue.accessibilityIdentifier("filling ground")
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("filling mark")
                }
                .frame(width: 200, height: 40, alignment: .bottomTrailing)
                ZStack(alignment: .leading) {
                    Color.blue.frame(width: 80, height: 20).accessibilityIdentifier("moved long")
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("moved short").offset(x: 10)
                }
                .frame(width: 200, alignment: .trailing)
                ZStack(alignment: .topLeading) {
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("placed view").position(x: 50, y: 10)
                    Color.blue.frame(width: 20, height: 20).accessibilityIdentifier("placed mark")
                }
                .frame(width: 200, height: 40, alignment: .bottomTrailing)
            }
            HStack(alignment: .top, spacing: 10) {
                ZStack(alignment: .leading) {
                    Color.blue.frame(width: 80, height: 20).accessibilityIdentifier("mirrored long")
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("mirrored short")
                }
                .frame(width: 200, alignment: .trailing)
                .environment(\.layoutDirection, .rightToLeft)
                ZStack(alignment: .leading) {
                    Color.blue.frame(width: 80, height: 20).accessibilityIdentifier("turned long")
                    if isTurned { Color.green.frame(width: 120, height: 20).accessibilityIdentifier("turned longest") }
                    Color.red.frame(width: 40, height: 20).accessibilityIdentifier("turned short")
                }
                .frame(width: 200, alignment: isTurned ? .trailing : .center)
                Button("Turn") { isTurned.toggle() }
            }
        }
        .padding()
    }
}

/// layout.fixed-size.stack: in a row that is too narrow, a view with .fixedSize() keeps its width.
/// Cells that are only drawn, and what else a screen reader can do with a view.
public struct TepSpokenActionsDemoView: View {
    @State private var last = "nothing"

    public init() {}

    private func cells(_ row: Int, isPressable: Bool) -> some View {
        HStack(spacing: 0) {
            ForEach(1..<4) { column in
                let cell = Color.teal.opacity(Double(column) / 4).frame(width: 40, height: 40).padding(2)
                    .accessibilityElement()
                    .accessibilityLabel("Cell \(row).\(column)")
                    .accessibilityIdentifier("cell\(row).\(column)")
                    .accessibilityHint("Marks it")
                if isPressable {
                    cell.accessibilityAction { last = "marked \(column)" }
                        .accessibilityAction(named: Text("Clear")) { last = "cleared \(column)" }
                } else {
                    cell
                }
            }
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last: \(last)")
            cells(1, isPressable: false)
            cells(2, isPressable: true)
            Text("A picture").frame(width: 200, height: 30)
                .accessibilityAction { last = "text" }
            Text("A row")
                .accessibilityActions {
                    Button("Delete") { last = "deleted" }
                    Button("Archive") { last = "archived" }
                }
            HStack { Text("Rating") }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Rating")
                .accessibilityAdjustableAction { last = $0 == .increment ? "more" : "less" }
            HStack { Text("Open") }
                .onTapGesture { last = "tapped" }
                .accessibilityAction { last = "opened" }
            Button("Options") { last = "pressed" }
                .accessibilityAction(named: Text("Pin")) { last = "pinned" }
        }
        .padding(16)
    }
}

/// The phases that the window has had, and how often the app was told that it became active.
public struct TepScenePhaseDemoView: View {
    @Environment(\.scenePhase) private var phase
    @State private var phases: [String] = []
    @State private var activations = 0

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Now \(phase.rawValue)")
            Text("Had \(phases.joined(separator: " "))")
            Text("Activated \(activations)")
        }
        .padding(16)
        .onChange(of: phase) { _, new in phases.append(new.rawValue) }
        #if !os(macOS)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in activations += 1 }
        #endif
    }
}

public struct TepFixedSizeDemoView: View {
    @State private var isLarge = true
    @State private var isOn = false

    public init() {}

    /// controls.title-font: titles that a control has itself, and texts to compare them with.
    private var titles: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Button("Large title") { isLarge.toggle() }.font(isLarge ? .title : nil)
                Button {} label: { Text("Large text").font(.title) }
                Button("Plain title") {}
            }
            HStack {
                Button("Small button") {}
                Button("Small prominent") {}.buttonStyle(.borderedProminent)
                Menu("Small menu") { Button("One") {} }
                Toggle("Small box", isOn: $isOn).toggleStyle(.checkbox)
                Toggle("Small toggle", isOn: $isOn).toggleStyle(.button)
                Toggle("Small switch", isOn: $isOn)
                Text("Small text")
            }
            .font(.caption.bold().italic())
        }
    }

    private var buttons: some View {
        HStack(spacing: 6) {
            Menu { Button("One") {} } label: { Label("Bring in", systemImage: "square.and.arrow.down") }
            Menu { Button("Two") {} } label: { Label("More", systemImage: "ellipsis.circle") }
            Button {} label: { Label("Send", systemImage: "square.and.arrow.up") }
        }
        .labelStyle(.iconOnly)
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityIdentifier("buttons")
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            buttons
            HStack(spacing: 8) {
                Text("A rather long title that gives way").lineLimit(1).accessibilityIdentifier("title")
                Spacer(minLength: 8)
                Group { buttons }.accessibilityIdentifier("row buttons")
            }
            .frame(width: 280)
            titles
        }
        .padding()
    }
}

/// drawing.canvas-paint: gradients on outlines, around a point and in an ellipse, and holes.
public struct TepPaintDemoView: View {
    public init() {}

    private let quarters = AngularGradient(stops: [
        .init(color: .red, location: 0), .init(color: .red, location: 0.25), .init(color: .blue, location: 0.25), .init(color: .blue, location: 0.5),
        .init(color: .green, location: 0.5), .init(color: .green, location: 0.75), .init(color: .yellow, location: 0.75), .init(color: .yellow, location: 1),
    ], center: .center, startAngle: .degrees(0), endAngle: .degrees(360))

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Circle().inset(by: 10).stroke(LinearGradient(colors: [.red, .blue], startPoint: .leading, endPoint: .trailing), lineWidth: 12)
                    .frame(width: 100, height: 100).accessibilityIdentifier("linear outline")
                Rectangle().inset(by: 10).stroke(quarters, lineWidth: 12)
                    .frame(width: 100, height: 100).accessibilityIdentifier("angular outline")
                Circle().fill(quarters)
                    .frame(width: 100, height: 100).accessibilityIdentifier("angular fill")
            }
            HStack(spacing: 12) {
                Rectangle().fill(EllipticalGradient(colors: [.red, .blue]))
                    .frame(width: 160, height: 60).accessibilityIdentifier("ellipse")
                Path { path in
                    path.addRect(CGRect(x: 0, y: 0, width: 80, height: 60))
                    path.addRect(CGRect(x: 20, y: 20, width: 40, height: 20))
                }
                .fill(Color.red, style: FillStyle(eoFill: true))
                .frame(width: 80, height: 60).accessibilityIdentifier("hole")
            }
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_paint_session")
public func tepui_demo_create_winui_paint_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepPaintDemoView()
        }
    } ?? 0
}

/// scenes.window-tabs: documents as tabs in the window's title bar.
public struct TepWindowTabsDemoView: View {
    @State private var notes = ["Alpha", "Beta", "Gamma"]
    @State private var selected = "Alpha"
    @State private var hasTabs = true
    @State private var tornOff = "nothing"
    public init() {}

    public var body: some View {
        let page = VStack(alignment: .leading, spacing: 12) {
            Text("Tore off \(tornOff)")
            Text("Shows \(selected)")
            Text("Order \(notes.joined(separator: " "))")
            Button("Tabs") { hasTabs.toggle() }
        }
        .padding()
        if hasTabs {
            page.windowTabs(
                // A pinned tab, and one that the app won't choose.
                (notes + ["Locked"]).map { WindowTab(id: $0, title: $0, isClosable: $0 != "Alpha") },
                selection: Binding(get: { selected }, set: { if $0 != "Locked" { selected = $0 } }),
                add: { notes.append("Note \(notes.count + 1)"); selected = notes.last! },
                close: { note in
                    notes.removeAll { $0 == note }
                    if selected == note { selected = notes.last! }
                },
                move: { note, index in
                    notes.removeAll { $0 == note }
                    notes.insert(note, at: min(index, notes.count))
                },
                // An app opens a window for it. This one keeps the pinned tab.
                tearOff: { note in
                    tornOff = note
                    guard note != "Alpha" else { return }
                    notes.removeAll { $0 == note }
                    if selected == note { selected = notes.last! }
                },
                // Made anew each time, and nothing for one of them.
                menu: { note in
                    if note != "Locked" {
                        Button("Copy \(note) of \(notes.count)") { notes.append("\(note) Copy") }
                    }
                }
            )
        } else {
            page
        }
    }
}

#if !os(macOS)
/// Keeps the screen on while a switch is on, shares words, a link and a picture, and asks before the app quits.
public struct TepAppServicesDemoView: View {
    private final class Delegate: NSObject, NSApplicationDelegate {
        var asks: () -> Void = {}
        func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
            asks()
            return .terminateCancel
        }
    }

    /// Its picture is made when it is shared.
    private struct Card: Transferable {
        let title: String
        static var transferRepresentation: some TransferRepresentation {
            DataRepresentation(exportedContentType: .png) { _ in
                Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAIAAAA8r+mnAAAAEklEQVR4nGP4z8CAFWEXJUsCAFpeH+EeQoQoAAAAAElFTkSuQmCC")!
            }
            .suggestedFileName { $0.title }
        }
    }

    @State private var keepsOn = false
    @State private var asked = 0
    @State private var delegate = Delegate()
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Screen \(keepsOn ? "stays on" : "may turn off")")
            Button(keepsOn ? "Release" : "Keep On") { keepsOn.toggle() }
            Text("Asked to quit \(asked) times")
            ShareLink("Share", items: ["Words to share", "https://example.com/page"])
            ShareLink("Share Card", item: Card(title: "Rose: 1/2"), message: Text(verbatim: "A card"))
        }
        .padding()
        .onChange(of: keepsOn) { UIApplication.shared.isIdleTimerDisabled = keepsOn }
        .onAppear {
            delegate.asks = { asked += 1 }
            NSApplication.shared.delegate = delegate
        }
        .onDisappear { NSApplication.shared.delegate = nil }
    }
}
#endif

@_cdecl("tepui_demo_create_winui_appservices_session")
public func tepui_demo_create_winui_appservices_session() -> UInt64 {
    #if os(macOS)
    0
    #else
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepAppServicesDemoView() }
    } ?? 0
    #endif
}

@_cdecl("tepui_demo_create_winui_windowtabs_session")
public func tepui_demo_create_winui_windowtabs_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepWindowTabsDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_overlaysizes_session")
public func tepui_demo_create_winui_overlaysizes_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepOverlaySizesDemoView() }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_paddedframes_session")
public func tepui_demo_create_winui_paddedframes_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepPaddedFramesDemoView() }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_stackframes_session")
public func tepui_demo_create_winui_stackframes_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepStackFramesDemoView() }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_spokenactions_session")
public func tepui_demo_create_winui_spokenactions_session() -> UInt64 {
    MainActor.assumeIsolated {
        TepWinUISessionRegistry.shared.createSession { TepSpokenActionsDemoView() }
    }
}

/// Rows that are dragged to other places: buttons, as a list with a selection has them, and plain texts.
/// A list of rows to go through with the keyboard, and a view around it that opens the selected one.
private struct TepListKeysDemoView: View {
    @State private var many: Set<Int> = []
    @State private var opened = 0
    @State private var one: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            List(selection: $many) {
                ForEach(1...30, id: \.self) { number in
                    HStack { Text("Row \(number)"); Spacer(); Button("Info \(number)") {} }
                }
            }
            .frame(height: 160)
            .onKeyPress(.return) {
                guard many.count == 1, let row = many.first else { return .ignored }
                opened = row
                return .handled
            }
            List(selection: $one) {
                ForEach(1...3, id: \.self) { Text("Single \($0)") }
            }
            .contextMenu(forSelectionType: Int.self) { _ in
                Button("Open") {}
            } primaryAction: { rows in
                opened = 100 + (rows.first ?? 0)
            }
            .frame(height: 120)
            Text(verbatim: "Many \(many.sorted().map(String.init).joined(separator: " ")), one \(one ?? 0), opened \(opened)")
        }
    }
}

/// Rows in sections that can be closed, and more of them than are built at first.
private struct TepListKeysLongDemoView: View {
    @State private var many: Set<String> = []
    @State private var isOpen = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            List(selection: $many) {
                section("A", rows: 30)
                section("B", rows: 5)
                section("C", rows: 1000)
            }
            .frame(height: 320)
            Text(verbatim: "Many \(many.count), \(many.count == 1 ? many.first ?? "" : "")")
        }
    }

    private func section(_ name: String, rows: Int) -> some View {
        Section(name, isExpanded: $isOpen) {
            ForEach((1...rows).map { "\(name)\($0)" }, id: \.self) { row in
                HStack { Text(row); Spacer(); Text("Detail") }.selectionDisabled(row == "B2")
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_listkeyslong_session")
public func tepui_demo_create_winui_listkeyslong_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepListKeysLongDemoView() } } ?? 0
}

@_cdecl("tepui_demo_create_winui_listkeys_session")
public func tepui_demo_create_winui_listkeys_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepListKeysDemoView() } } ?? 0
}

public struct TepMovingRowsDemoView: View {
    @State private var chosen: String?
    @State private var tasks = ["One", "Two", "Three", "Four"]
    @State private var notes = ["Red", "Green", "Blue"]
    @State private var buttons = ["Left", "Right"]
    @State private var many: Set<Int> = []
    @State private var opened = 0
    @State private var isOver = false
    @State private var spot = ""

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            List(selection: $chosen) {
                ForEach(tasks, id: \.self) { Text($0) }.onMove { tasks.move(fromOffsets: $0, toOffset: $1) }
            }
            .frame(height: 130)
            List {
                ForEach(notes, id: \.self) { Text($0) }.onMove { notes.move(fromOffsets: $0, toOffset: $1) }
            }
            .frame(height: 100)
            List {
                ForEach(buttons, id: \.self) { name in Button(name) { chosen = name } }
                    .onMove { buttons.move(fromOffsets: $0, toOffset: $1) }
            }
            .frame(height: 90)
            List(selection: $many) {
                ForEach([7], id: \.self) { _ in
                    Section {
                        ForEach([1, 2], id: \.self) { number in
                            HStack { Text("Number \(number)"); Spacer(); Button("Info \(number)") { chosen = "info \(number)" } }
                                .onTapGesture(count: 2) { opened += 1 }
                                .contextMenu { Button("Copy") {} }
                        }
                    }
                }
                Text("Tagged").tag(3)
            }
            .frame(height: 130)
            // An app that takes longer over a click than two clicks take.
            .onChange(of: many) { Thread.sleep(forTimeInterval: 0.6) }
            HStack {
                Text("Spot").onHover { isOver = $0 }
                    .onTapGesture { point in spot = "tapped \(Int(point.x.rounded()))" }
                Text("Field").onContinuousHover { phase in
                    if case .active(let point) = phase { spot = "moved \(Int(point.x.rounded()))" } else { spot = "left" }
                }
                Text("Pointer \(isOver ? "over" : "away") \(spot)")
                Text("Opened \(opened)")
            }
            Text("Many \(many.sorted().map(String.init).joined(separator: " "))")
            Text("Buttons \(buttons.joined(separator: " "))")
            Text("Tasks \(tasks.joined(separator: " "))")
            Text("Notes \(notes.joined(separator: " "))")
            Text("Chosen \(chosen ?? "none")")
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_movingrows_session")
public func tepui_demo_create_winui_movingrows_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepMovingRowsDemoView() }
    } ?? 0
}

/// Items of the app's own type that are dragged, two of them together.
public struct TepDragItemsDemoView: View {
    private struct Card: Codable, Identifiable, Transferable {
        var id: Int
        static var transferRepresentation: some TransferRepresentation { CodableRepresentation(contentType: .json) }
    }

    @State private var got = "nothing"
    @State private var place = "nowhere"
    @State private var drag = "none"
    @State private var began = 0
    @State private var over = "nowhere"
    @State private var refused = 0

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                ForEach(1..<4) { Text("Card \($0)").frame(width: 90, height: 40).draggable(containerItemID: $0) }
            }
            .dragContainer(for: Card.self) { (ids: [Int]) in ids.filter { $0 != 2 }.map { Card(id: $0) } }
            .dragContainerSelection([1, 3])
            .onDragSessionUpdated { session in
                if session.phase == .initial { began += 1 }
                drag = "\(session.phase)".contains("cancel") ? "cancelled" : "\(session.phase)"
            }
            Text("Drop here").frame(width: 300, height: 60).border(.secondary)
                .dropDestination(for: Card.self) { items, session in
                    got = items.map { "\($0.id)" }.joined(separator: " and ")
                    place = "\(Int(session.location.x.rounded())) \(Int(session.location.y.rounded()))"
                }
                .onDropSessionUpdated { if $0.phase == .active { over = "\(Int($0.location.x.rounded())) \(Int($0.location.y.rounded()))" } }
            Text("Not here").frame(width: 300, height: 60).border(.secondary)
                .dropDestination(for: Card.self) { _, _ in refused += 1 }
                .dropConfiguration { _ in DropConfiguration(operation: .forbidden) }
            Text("Got \(got) at \(place)")
            Text("Over \(over)")
            Text("Drag \(began) \(drag)")
            Text("Refused \(refused)")
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_dragitems_session")
public func tepui_demo_create_winui_dragitems_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepDragItemsDemoView() }
    } ?? 0
}

/// Drops between the rows of a list and on those of a table, and a view over another one that lets clicks through.
public struct TepRowDropsDemoView: View {
    private struct Plank: Identifiable { let id: String }

    @State private var got = "nothing"
    @State private var presses = 0

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Got \(got)")
            Text("Presses \(presses)")
            HStack {
                Text("Chip").frame(width: 100, height: 32).border(.secondary).draggable("chip")
                Text("Move me").frame(width: 100, height: 32).border(.secondary).gesture(WindowDragGesture())
                Text("Pictured").frame(width: 100, height: 32).border(.secondary).draggable("pictured") {
                    Color.red.frame(width: 120, height: 40).padding(10)
                }
                Button("Hold here") { presses += 1 }.springLoadingBehavior(.enabled)
            }
            List {
                ForEach(["Row one", "Row two"], id: \.self) { Text($0).frame(height: 40) }
                    .dropDestination(for: String.self) { items, index in got = "\(items.joined()) at \(index)" }
            }
            .frame(height: 120)
            Table(of: Plank.self) {
                TableColumn("Name") { Text($0.id) }
            } rows: {
                TableRow(Plank(id: "Plank one")).dropDestination(for: String.self) { items in got = "\(items.joined()) on it" }
                TableRow(Plank(id: "Plank two"))
            }
            .frame(height: 110)
            ArrangementView {
                VStack { Text("In front"); Spacer() }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } secondary: {
                Button { presses += 1 } label: { Text("Behind").frame(maxWidth: .infinity, maxHeight: .infinity) }
            }
            .arrangementViewStyle(.overlay)
            .frame(width: 300, height: 120)
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_rowdrops_session")
public func tepui_demo_create_winui_rowdrops_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepRowDropsDemoView() }
    } ?? 0
}

/// Sliders with ticks, a neutral value and enabled bounds, one without a step and one without a thumb.
public struct TepSlidersDemoView: View {
    @State private var level = 5.0
    @State private var balance = 25.0
    @State private var part = 0.5
    @State private var log = ""

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Slider(value: $level, in: 0...10, step: 1, enabledBounds: 2...8, label: { Text("Level") }, tick: { value in
                value.truncatingRemainder(dividingBy: 5) == 0 ? SliderTick(value) { Text("At \(Int(value))") } : nil
            }, onEditingChanged: { log += $0 ? "(" : ")" })
            Slider(value: $balance, in: 0...100, neutralValue: 50, label: { Text("Balance") })
            Slider(value: $part, onEditingChanged: { log += $0 ? "[" : "]" }).accessibilityLabel("Part")
            Slider(value: $part).sliderThumbVisibility(.hidden).accessibilityLabel("Bare")
            Text("Level \(Int(level))")
            Text("Held \(log)")
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_sliders_session")
public func tepui_demo_create_winui_sliders_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepSlidersDemoView() }
    } ?? 0
}

/// Pages with and without dots, and a plain text editor.
public struct TepPagesDemoView: View {
    @State private var page = 0
    @State private var bare = 1
    @State private var note = "A plain note"
    @State private var framed = "A framed note"
    @State private var bared = "A bare note"

    public init() {}

    private func filled(_ text: String, _ color: Color) -> some View {
        Text(text).frame(maxWidth: .infinity, maxHeight: .infinity).background(color.opacity(0.2))
    }

    public var body: some View {
        VStack(spacing: 12) {
            TabView(selection: $page) {
                filled("Page one", .red).tag(0)
                filled("Page two", .green).tag(1)
                filled("Page three", .blue).tag(2)
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            TabView(selection: $bare) {
                filled("Bare one", .orange).tag(0)
                filled("Bare two", .purple).tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            HStack {
                Text("On page \(page)")
                Button("Last page") { page = 2 }
                Button("Other bare page") { bare = 1 - bare }
            }
            HStack {
                TextEditor(text: $note).textEditorStyle(.plain)
                TextEditor(text: $framed)
                TextEditor(text: $bared).scrollContentBackground(page == 2 ? .visible : .hidden).background(Color.yellow.opacity(0.3))
            }
            .frame(height: 70)
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_pages_session")
public func tepui_demo_create_winui_pages_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepPagesDemoView() }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_scenephase_session")
public func tepui_demo_create_winui_scenephase_session() -> UInt64 {
    MainActor.assumeIsolated {
        TepWinUISessionRegistry.shared.createSession { TepScenePhaseDemoView() }
    }
}

@_cdecl("tepui_demo_create_winui_fixedsize_session")
public func tepui_demo_create_winui_fixedsize_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepFixedSizeDemoView() }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_aspectratio_session")
public func tepui_demo_create_winui_aspectratio_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepAspectRatioDemoView()
        }
    } ?? 0
}

/// Spacers beside views that take all the space they are offered.
private enum TepColonGuide: AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat { context[HorizontalAlignment.leading] }
}

/// Gets another fixed size by itself, and then none.
private struct TepPlacedGrower: View {
    @State private var step = 0

    var body: some View {
        Button("G\(step)") { step += 1 }
            .frame(width: step == 0 ? 36 : step == 1 ? 60 : nil, height: step < 2 ? 32 : nil)
            .accessibilityIdentifier("grower")
    }
}

/// Where views are, in the window and in a space of the app's (`geometry.position.*`).
private struct TepPlacedCounter: View {
    @State private var count = 0
    var body: some View {
        Button("Count \(count)") { count += 1 }.frame(width: 90, height: 30).accessibilityIdentifier("counter")
    }
}

/// Wider and higher with each press, by itself.
private struct TepShiftedGrower: View {
    @State private var step = 0

    var body: some View {
        Button("S\(step)") { step += 1 }
            .frame(width: 50 + 30 * CGFloat(step), height: 34 + 10 * CGFloat(step))
            .accessibilityIdentifier("shifted grower")
            .padding(6)
    }
}

public struct TepPositionsDemoView: View {
    @State private var top = 0.0
    @State private var isLower = false

    public init() {}

    private var colon: HorizontalAlignment { HorizontalAlignment(TepColonGuide.self) }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Text(label)
            HStack(spacing: 0) {
                Text(value).alignmentGuide(HorizontalAlignment(TepColonGuide.self)) { $0[.leading] }
            }
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isLower { Color.gray.frame(width: 50, height: 30) }
            VStack(alignment: .leading, spacing: 0) {
                Color.blue.frame(width: 40, height: 25)
                GeometryReader { proxy in
                    let own = proxy.frame(in: .named("card")), window = proxy.frame(in: .global)
                    Text("card \(Int(own.minX.rounded())),\(Int(own.minY.rounded())) window \(Int(window.minX.rounded())),\(Int(window.minY.rounded()))")
                        .accessibilityIdentifier("reader")
                }
                .frame(width: 300, height: 30)
                .padding(.leading, 15)
            }
            .coordinateSpace(name: "card")
            VStack(alignment: HorizontalAlignment(TepColonGuide.self), spacing: 4) {
                row("Name", "first value")
                row("A longer name", "second value")
            }
            VStackLayout(alignment: colon, spacing: 4) {
                row("Key", "third value")
                row("Another long key", "fourth value")
            }
            row("Base", "marked")
                .overlay(alignment: Alignment(horizontal: colon, vertical: .bottom)) { Color.red.frame(width: 30, height: 2).accessibilityIdentifier("mark") }
                .background(alignment: Alignment(horizontal: colon, vertical: .top)) {
                    Color.green.frame(width: 10, height: 6).alignmentGuide(colon) { $0.width }.accessibilityIdentifier("behind")
                }
            Text("plain")
                .background(alignment: Alignment(horizontal: colon, vertical: .top)) {
                    Color.green.frame(width: 10, height: 6).alignmentGuide(colon) { $0.width }.accessibilityIdentifier("before")
                }
            Text("framed").alignmentGuide(colon) { _ in -30 }
                .frame(width: 200, height: 40, alignment: Alignment(horizontal: colon, vertical: .bottom))
                .background(Color.gray.opacity(0.3).accessibilityIdentifier("frame"))
            ScrollView {
                VStack(spacing: 0) {
                    Color.green.frame(width: 60, height: 40)
                        .onGeometryChange(for: Double.self, of: { Double($0.frame(in: .named("scroller")).minY) }) { top = $0 }
                    Color.gray.frame(width: 60, height: 600)
                }
            }
            .coordinateSpace(name: "scroller")
            .frame(width: 200, height: 100)
            Text("Scrolled \(Int(-top.rounded()))")
            // geometry.position.placed: a view centered on a point, also once it changed by itself.
            ZStack {
                TepPlacedCounter().position(x: 80, y: 30)
                TepPlacedGrower().position(x: 150, y: 30)
                Color.red.frame(width: 20, height: 10).accessibilityIdentifier("shifted").offset(x: 5, y: 7).position(x: 200, y: 30)
                Text("measured").position(x: 260, y: 30)
                Text("card").padding(4).background(Color.gray, in: RoundedRectangle(cornerRadius: 4)).shadow(radius: 2).position(x: 290, y: 46)
            }
            .frame(width: 320, height: 60)
            .background(Color.gray.opacity(0.3).accessibilityIdentifier("space"))
            Button("Lower") { isLower = true }
            // geometry.position.shift: a view moved by its own size, as it would come in from that edge.
            HStack(alignment: .top, spacing: 0) {
                Color.clear.frame(width: 150, height: 1)
                ZStack(alignment: .topLeading) {
                    Color.gray.opacity(0.3).accessibilityIdentifier("shift space")
                    MoveTransition(edge: .leading).apply(content: TepShiftedGrower(), phase: .willAppear)
                }
                .frame(width: 150, height: 60)
            }
        }
        .padding(20)
    }
}

/// Goes to the next row where the width ends.
private struct TepWrappingLayout: Layout {
    private func places(_ width: CGFloat, _ subviews: Subviews) -> (points: [CGPoint], height: CGFloat) {
        var points: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width { (x, y, row) = (0, y + row + 4, 0) }
            points.append(CGPoint(x: x, y: y))
            x += size.width + 6
            row = max(row, size.height)
        }
        return (points, y + row)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.width ?? 200
        return CGSize(width: width, height: places(width, subviews).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        for (subview, point) in zip(subviews, places(bounds.width, subviews).points) {
            subview.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }
}

/// Texts with a background that move, turn and fade as a whole (`styles.background.moves`).
public struct TepMovedDemoView: View {
    @State private var isPlain = true

    public init() {}

    private func label(_ text: String) -> some View {
        Text(text).lineLimit(1).fixedSize().padding(.horizontal, 6).padding(.vertical, 1)
            .background(Color.orange.opacity(0.4)).clipShape(Capsule())
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TepWrappingLayout {
                label("A first label that is long")
                label("The second label")
                label("Third")
            }
            .frame(width: 240)
            label("Moved").offset(x: 60, y: 10)
            label("Grown").scaleEffect(2)
            label("Faded").opacity(0.4)
            Text("Later").border(Color.green, width: isPlain ? 0 : 1).offset(x: isPlain ? 0 : 80).opacity(isPlain ? 1 : 0.5)
            Button("Change") { isPlain.toggle() }
        }
        .padding(40)
    }
}

public struct TepSpacerPriorityDemoView: View {
    @State private var name = ""

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                VStack(spacing: 0) {
                    Color.red.accessibilityIdentifier("over spacer")
                    Spacer(minLength: 0)
                }
                .frame(width: 40, height: 100)
                VStack(spacing: 0) {
                    Color.red.accessibilityIdentifier("over minimum")
                    Spacer(minLength: 20)
                }
                .frame(width: 40, height: 100)
                VStack(spacing: 0) {
                    Color.red.accessibilityIdentifier("first of two")
                    Color.blue.accessibilityIdentifier("second of two")
                    Spacer(minLength: 0)
                }
                .frame(width: 40, height: 100)
                HStack(spacing: 0) {
                    Color.red.accessibilityIdentifier("beside spacer")
                    Spacer(minLength: 0)
                }
                .frame(width: 100, height: 40)
            }
            HStack(spacing: 0) {
                TextField("Whole row", text: $name)
                Spacer(minLength: 0)
            }
            .frame(width: 200)
            // A view with a maximum leaves the rest to the spacer.
            HStack(spacing: 0) {
                TextField("Capped", text: $name).frame(maxWidth: 120)
                Spacer(minLength: 0)
                Text("End")
            }
            .frame(width: 300)
            HStack(spacing: 0) {
                VStack(alignment: .leading) {
                    Text("Title")
                    TextField("Capped in a stack", text: $name).frame(maxWidth: 120)
                }
                Spacer(minLength: 0)
                Text("Stack end")
            }
            .frame(width: 300)
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_positions_session")
public func tepui_demo_create_winui_positions_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepPositionsDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_moved_session")
public func tepui_demo_create_winui_moved_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepMovedDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_spacerpriority_session")
public func tepui_demo_create_winui_spacerpriority_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepSpacerPriorityDemoView()
        }
    } ?? 0
}

/// What a Canvas can draw besides shapes, and dividers in a row.
/// Draws a text letter by letter.
struct TepLetterRenderer: TextRenderer {
    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout { for run in line { for letter in run { context.draw(letter) } } }
    }
}

public struct TepCanvasDemoView: View {
    public init() {}

    public var body: some View {
        VStack {
            Canvas { context, _ in
                context.draw(context.resolve(Image("tepui-styled")), in: CGRect(x: 0, y: 0, width: 20, height: 20))
                var clipped = context
                clipped.clip(to: Path(CGRect(x: 30, y: 0, width: 10, height: 20)))
                clipped.fill(Path(CGRect(x: 30, y: 0, width: 20, height: 20)), with: .color(Color(red: 1, green: 0, blue: 0)))
                var moved = context
                moved.translateBy(x: 60, y: 0)
                moved.scaleBy(x: 2, y: 2)
                moved.fill(Path(CGRect(x: 0, y: 0, width: 10, height: 10)), with: .color(Color(red: 1, green: 0, blue: 0)))
                context.fill(Path(CGRect(x: 0, y: 30, width: 40, height: 20)), with: .linearGradient(
                    Gradient(colors: [Color(red: 1, green: 0, blue: 0), Color(red: 0, green: 0, blue: 1)]),
                    startPoint: CGPoint(x: 0, y: 30), endPoint: CGPoint(x: 40, y: 30)))
                context.draw(Text("Corner").bold().foregroundColor(Color(red: 1, green: 0, blue: 0)), at: CGPoint(x: 120, y: 70), anchor: .bottomTrailing)
                context.draw(Text("Theme"), at: CGPoint(x: 60, y: 60), anchor: .topLeading)
                for (row, dash) in [[5.0], [6, 2, 1]].enumerated() {
                    var line = Path()
                    line.move(to: CGPoint(x: 90, y: 5 + 10 * Double(row)))
                    line.addLine(to: CGPoint(x: 120, y: 5 + 10 * Double(row)))
                    context.stroke(line, with: .color(Color(red: 1, green: 0, blue: 0)), style: StrokeStyle(lineWidth: 2, dash: dash.map { CGFloat($0) }))
                }
            }
            .frame(width: 120, height: 80)
            Canvas { context, _ in
                let lines = context.resolve(Text(verbatim: "Will all of it fit").font(.system(size: 16)))
                let size = lines.measure(in: CGSize(width: 60, height: 100))
                context.draw(lines, in: CGRect(x: 0, y: 0, width: 60, height: 100))
                context.draw(Text(verbatim: "\(size.width) \(size.height)"), at: CGPoint(x: 0, y: 50), anchor: .topLeading)
                let styled = Text(verbatim: "a ") + Text(verbatim: "Big").font(.system(size: 24)).italic().underline()
                    .foregroundColor(Color(red: 1, green: 0, blue: 0))
                context.draw(styled, at: CGPoint(x: 200, y: 80), anchor: .bottomTrailing)
            }
            .frame(width: 200, height: 80)
            Text(verbatim: "Wimple").font(.system(size: 20)).textRenderer(TepLetterRenderer())
            HStack(spacing: 4) {
                Text("One")
                Divider().frame(height: 20).padding(.horizontal, 4)
                Text("Two")
                Divider()
                ScrollView(.horizontal) { Text("Three") }
            }
            .frame(height: 40)
            Divider()
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_canvas_session")
public func tepui_demo_create_winui_canvas_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepCanvasDemoView()
        }
    } ?? 0
}

/// What a canvas does to a part of its picture as a whole.
public struct TepCanvasLayersDemoView: View {
    typealias Draw = @MainActor (inout GraphicsContext) -> Void
    static let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1)
    static let half = Path(CGRect(x: 0, y: 0, width: 50, height: 100)), box = Path(CGRect(x: 30, y: 30, width: 40, height: 40))
    static let cases: [(name: String, draw: Draw)] = [
        ("blur", {
            $0.addFilter(.blur(radius: 10)); $0.fill(half, with: .color(blue))
        }),
        ("shadow", {
            $0.addFilter(.shadow(color: red, radius: 0, x: 10, y: 10)); $0.fill(box, with: .color(blue))
        }),
        ("above", {
            $0.addFilter(.shadow(color: red, radius: 0, x: 10, y: 10, options: .shadowAbove)); $0.fill(box, with: .color(blue))
        }),
        ("around", {
            $0.addFilter(.shadow(color: red, radius: 0, x: 10, y: 10, options: .invertsAlpha)); $0.fill(box, with: .color(blue))
        }),
        ("threshold", {
            $0.addFilter(.alphaThreshold(min: 0.5, color: red))
            $0.addFilter(.blur(radius: 10))
            $0.fill(half, with: .color(blue))
        }),
        ("contrast", {
            $0.addFilter(.contrast(3))
            $0.addFilter(.brightness(0.3))
            $0.fill(box, with: .color(Color(red: 0.2, green: 0.4, blue: 0.6)))
        }),
        ("multiply", {
            $0.fill(half, with: .color(Color(red: 1, green: 1, blue: 0)))
            $0.blendMode = .multiply
            $0.fill(box, with: .color(Color(red: 0.5, green: 0.5, blue: 1)))
        }),
        ("layer", {
            $0.opacity = 0.5
            $0.drawLayer { layer in
                layer.fill(half, with: .color(blue))
                layer.fill(box, with: .color(red))
            }
        }),
        ("mask", {
            $0.clipToLayer(opacity: 0.5) { $0.fill(box, with: .color(red)) }
            $0.fill(half, with: .color(blue))
        }),
        ("inverse", {
            $0.clip(to: Path(ellipseIn: CGRect(x: 30, y: 30, width: 40, height: 40)), options: .inverse)
            $0.fill(Path(CGRect(x: 0, y: 0, width: 100, height: 100)), with: .color(blue))
        }),
        ("turned", {
            $0.translateBy(x: 50, y: 50)
            $0.rotate(by: .degrees(90))
            $0.addFilter(.shadow(color: red, radius: 0, x: 20, y: 0))
            $0.fill(Path(CGRect(x: -10, y: -10, width: 20, height: 20)), with: .color(blue))
        }),
        ("both", {
            // Mixed with what is below, but only in the oval, and then on without it.
            $0.fill(half, with: .color(Color(red: 1, green: 1, blue: 0)))
            var clipped = $0
            clipped.clip(to: Path(ellipseIn: CGRect(x: 30, y: 30, width: 40, height: 40)))
            clipped.fill(Path(CGRect(x: 0, y: 0, width: 45, height: 100)), with: .color(red))
            clipped.blendMode = .multiply
            clipped.fill(box, with: .color(Color(red: 0.5, green: 0.5, blue: 1)))
            $0.fill(Path(CGRect(x: 80, y: 80, width: 20, height: 20)), with: .color(blue))
        }),
        ("moved", {
            $0.translateBy(x: 20, y: 20)
            $0.scaleBy(x: 2, y: 2)
            $0.drawLayer { layer in
                layer.addFilter(.shadow(color: red, radius: 0, x: 10, y: 0))
                layer.fill(Path(CGRect(x: 0, y: 0, width: 10, height: 10)), with: .color(blue))
            }
            $0.fill(Path(CGRect(x: 0, y: 30, width: 10, height: 10)), with: .color(blue))
        }),
        ("edge", {
            // What is outside of the canvas reaches into it.
            $0.addFilter(.shadow(color: red, radius: 0, x: 40, y: 0))
            $0.fill(Path(CGRect(x: -40, y: 0, width: 40, height: 100)), with: .color(blue))
        }),
        ("exclusive", {
            $0.fill(half, with: .color(blue))
            $0.blendMode = .xor
            $0.fill(box, with: .color(red))
        }),
    ]

    @State private var isLarge = false

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(Self.cases.indices.filter { $0 / 5 == row }, id: \.self) { index in
                        Canvas { context, _ in Self.cases[index].draw(&context) }
                            .frame(width: 100, height: 100).background(Color(red: 1, green: 1, blue: 1))
                            .accessibilityIdentifier(Self.cases[index].name)
                    }
                }
            }
            HStack(spacing: 10) {
                Button("Size") { isLarge.toggle() }
                Canvas { context, size in
                    context.addFilter(.blur(radius: 1))
                    context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Self.blue))
                }
                .frame(width: isLarge ? 200 : 60, height: 40).background(Color(red: 1, green: 1, blue: 1)).accessibilityIdentifier("resized")
                Rectangle().fill(Self.blue.shadow(.drop(color: Self.red, radius: 0, x: 15, y: 0))).frame(width: 40, height: 40)
                    .padding(.horizontal, 30).background(Color(red: 1, green: 1, blue: 1)).accessibilityIdentifier("shape")
            }
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_canvas_layers_session")
public func tepui_demo_create_winui_canvas_layers_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepCanvasLayersDemoView()
        }
    } ?? 0
}

/// Pictures in canvases that get another size, one of them in a layer with a filter.
public struct TepCanvasPicturesDemoView: View {
    @State private var side = 40.0

    public init() {}

    private func canvas(_ picture: String, _ name: String, isFiltered: Bool = false) -> some View {
        Canvas { context, _ in
            if isFiltered { context.addFilter(.shadow(color: Color(red: 0, green: 0, blue: 1), radius: 0, x: 4, y: 0)) }
            context.draw(Image(picture), in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        .frame(width: 120, height: 120).background(Color(red: 1, green: 1, blue: 1)).accessibilityIdentifier(name)
    }

    public var body: some View {
        VStack {
            Button("Size") { side = side < 100 ? side + 7 : 40 }
            HStack {
                canvas("tepui-styled", "vector")
                canvas("tepui-pixels", "pixels")
                canvas("tepui-styled", "filtered", isFiltered: true)
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_canvas_pictures_session")
public func tepui_demo_create_winui_canvas_pictures_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepCanvasPicturesDemoView()
        }
    } ?? 0
}

/// Many pictures of a few files, in a canvas that another one takes the place of.
public struct TepManyPicturesDemoView: View {
    @State private var step = 0
    @State private var isOther = false
    @State private var isShown = true
    private static let sides = [40.0, 62, 38, 55, 40, 47, 62, 33, 58, 38, 65, 51, 44, 62, 36, 40, 60, 53, 42, 65]

    public init() {}

    private var canvas: some View {
        let side = Self.sides[step % Self.sides.count]
        return Canvas { context, _ in
            for file in 0..<6 {
                for column in 0..<8 {
                    context.draw(context.resolve(Image("tepui-many-\(file)")), in: CGRect(x: Double(column) * 70, y: Double(file) * 70, width: side, height: side))
                }
            }
            // Tells that the canvas is on the screen; it has moved when it was drawn anew.
            context.fill(Path(CGRect(x: 500, y: step % 2 == 0 ? 430 : 460, width: 40, height: 20)), with: .color(Color(red: 1, green: 0, blue: 0)))
            // As large as the others, in a drawing that is three times as large.
            var enlarged = context
            enlarged.scaleBy(x: 3, y: 3)
            enlarged.draw(context.resolve(Image("tepui-many-0")), in: CGRect(x: 0, y: 140, width: side / 3, height: side / 3))
        }
        .frame(width: 560, height: 490).background(Color(red: 1, green: 1, blue: 1)).accessibilityIdentifier("many")
    }

    public var body: some View {
        VStack {
            HStack {
                Button("Size") { step += 1 }
                Button("Other") { step += 1; isOther.toggle() }
                Button("Hide") { isShown.toggle() }
            }
            if isShown {
                if isOther { HStack { canvas } } else { canvas }
            }
            Canvas { context, _ in
                context.draw(context.resolve(Image("tepui-many-0")), in: CGRect(x: 0, y: 0, width: 40.0 / 3, height: 40.0 / 3))
            }
            .frame(width: 20, height: 14).accessibilityIdentifier("effect").scaleEffect(3, anchor: .topLeading)
        }
    }
}

@_cdecl("tepui_demo_create_winui_many_pictures_session")
public func tepui_demo_create_winui_many_pictures_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepManyPicturesDemoView()
        }
    } ?? 0
}

/// What had the focus goes away, or can't be used for a while.
public struct TepLostFocusDemoView: View {
    @State private var first = ""
    @State private var last = ""
    @State private var isBusy = false
    @State private var isShown = true
    @State private var isWide = false
    @State private var isLocked = false
    @State private var isOver = false
    @FocusState private var isFirstFocused: Bool
    @FocusState private var isHeldFocused: Bool
    @State private var count = 1
    @State private var size = "S"
    @FocusState private var part: String?

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: isFirstFocused ? "First has the focus" : "First has no focus")
            Text(verbatim: isHeldFocused ? "Held has the focus" : "Held has no focus")
            TextField("First", text: $first).focused($isFirstFocused).disabled(isLocked)
            Button("Search") {
                isBusy = true
                Task {
                    try? await Task.sleep(nanoseconds: 700_000_000)
                    isBusy = false
                }
            }
            .disabled(isBusy)
            Button("Next") {}
            if isShown { Button("Goes away") { isShown = false } }
            Button("Turn") { isWide.toggle() }
            // Its place in the tree is another one, so it is made anew.
            if isWide { HStack { Button("Placed") {} } } else { VStack { Button("Placed") {} } }
            TextField("Last", text: $last).disabled(isLocked)
            Button("Held") {}.focused($isHeldFocused).disabled(isLocked)
            Button("Hold") { isHeldFocused = true }
            Button("Lock") { isLocked.toggle() }
            Button("Start over") {
                isOver = true
                isFirstFocused = true
            }
            .disabled(isOver)
            Text(verbatim: "Focus in \(part ?? "none")")
            Stepper("Count", value: $count).focused($part, equals: "count").disabled(isLocked)
            Picker("Size", selection: $size) { ForEach(["S", "M"], id: \.self) { Text($0) } }.focused($part, equals: "size").disabled(isLocked)
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_lost_focus_session")
public func tepui_demo_create_winui_lost_focus_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepLostFocusDemoView()
        }
    } ?? 0
}

/// Menus whose content is made when they open.
public struct TepMenusWhenOpenedDemoView: View {
    @State private var chosen = "nothing"
    @State private var level = 0.5
    @State private var suffix = "one"

    public init() {}

    @MainActor private static var made = 0

    private struct Items: View {
        let name: String
        let choose: (String) -> Void

        var body: some View {
            TepMenusWhenOpenedDemoView.made += 1
            return Button("Choose \(name)") { choose(name) }.keyboardShortcut("k", modifiers: [.command, .shift])
        }
    }

    private struct Nothing: View {
        var body: some View { if false { Text("Never") } }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Chosen: \(chosen)")
            Button("Count") { chosen = "\(Self.made) made" }
            Button("Rename") { suffix = "two" }
            ForEach(0..<20, id: \.self) { row in
                Button("Row \(row)") {}.contextMenu { Items(name: "\(row) \(suffix)") { chosen = $0 } }
            }
            Button("Swiped") {}.swipeActions { Items(name: "swipe") { chosen = $0 } }
            Button("Both") {}
                .swipeActions(edge: .leading) { Items(name: "leading") { chosen = $0 } }
                .contextMenu { Items(name: "menu") { chosen = $0 } }
                .swipeActions { Items(name: "trailing") { chosen = $0 } }
            Button("Empty") {}.contextMenu { Nothing() }
            Button("Slides") {}.contextMenu { Slider(value: $level) }
        }
        .padding()
    }
}

@_cdecl("tepui_demo_create_winui_menus_when_opened_session")
public func tepui_demo_create_winui_menus_when_opened_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepMenusWhenOpenedDemoView()
        }
    } ?? 0
}

/// Many short sections, whose far rows are made as they come near the view.
public struct TepShortSectionsDemoView: View {
    private static let counts = [33, 9, 2] + (0..<17).map { 1 + $0 % 6 }

    public init() {}

    public var body: some View {
        List {
            ForEach(Self.counts.indices, id: \.self) { section in
                Section("Section \(section)") {
                    ForEach(0..<Self.counts[section], id: \.self) { row in
                        VStack(alignment: .leading) {
                            Text(verbatim: "Row \(section).\(row)")
                            // Not all as tall as the first one, by which the others are estimated.
                            if row % 3 == 2 { Text("More about it") }
                        }
                    }
                }
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_short_sections_session")
public func tepui_demo_create_winui_short_sections_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepShortSectionsDemoView()
        }
    } ?? 0
}

/// A list and a form beside a number that changes, and a row that changes too.
public struct TepKeptRowsDemoView: View {
    @State private var count = 0
    @State private var stars = 0
    @State private var tagged: Set<Int> = []

    public init() {}

    public var body: some View {
        VStack {
            Text("Count: \(count)")
            Button("Count") { count += 1 }
            List {
                Button {} label: { Text("Labelled") }
                Group { Button("Pushed") {}.buttonStyle(.bordered) }
                    .contextMenu { Button("More") {} }
                Button("Stars: \(stars)") { stars += 1 }
            }
            List(selection: $tagged) {
                Text("Tagged with a menu").tag(1).contextMenu { Button("More") {} }
                Text("And with actions").tag(2).contextMenu { Button("More") {} }.swipeActions { Button("Pin") {} }
                Text("Tagged alone").tag(3)
            }
            Form {
                Button("In a form") {}
                    .contextMenu { Button("More") {} }
            }
        }
    }
}

@_cdecl("tepui_demo_create_winui_kept_rows_session")
public func tepui_demo_create_winui_kept_rows_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepKeptRowsDemoView()
        }
    } ?? 0
}

/// Copies to and pastes from the system's clipboard.
public struct TepClipboardDemoView: View {
    @Environment(\.clipboard) private var clipboard
    @State private var pasted = "Nothing pasted"

    public init() {}

    public var body: some View {
        VStack {
            Button("Copy") { clipboard.setString("From the app") }
            Button("Copy a secret") {
                UIPasteboard.general.setItems([["public.plain-text": "Secret"]], options: [.localOnly: true, .expirationDate: Date.now.addingTimeInterval(6)])
            }
            Button("Paste from environment") { pasted = "Environment: " + (clipboard.getString() ?? "nothing") }
            Button("Paste from pasteboard") { pasted = "Pasteboard: " + (UIPasteboard.general.string ?? "nothing") }
            Text(pasted)
        }
    }
}

@_cdecl("tepui_demo_create_winui_clipboard_session")
public func tepui_demo_create_winui_clipboard_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepClipboardDemoView()
        }
    } ?? 0
}

/// Opens and saves text files with the system's dialogs.
public struct TepFilesDemoView: View {
    private struct Note: FileDocument {
        static let readableContentTypes = [UTType.plainText]
        var text: String

        init(text: String) { self.text = text }
        init(configuration: ReadConfiguration) throws {
            text = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self)
        }
        func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
            FileWrapper(regularFileWithContents: Data(text.utf8))
        }
    }

    @State private var opensOne = false
    @State private var opensMany = false
    @State private var saves = false
    @State private var moves = false
    @State private var chosen: URL?
    @State private var status = "Nothing chosen"

    public init() {}

    public var body: some View {
        VStack {
            Button("Open one") { opensOne = true }
                .fileImporter(isPresented: $opensOne, allowedContentTypes: [.plainText]) { result in
                    chosen = try? result.get()
                    status = switch result {
                    case .success(let url): "Read " + ((try? String(contentsOf: url, encoding: .utf8)) ?? "nothing")
                    case .failure(let error): "Failed: \(error)"
                    }
                }
                .fileDialogMessage("Pick a note")
                .fileDialogConfirmationLabel("Use it")
            Button("Open many") { opensMany = true }
                .fileImporter(isPresented: $opensMany, allowedContentTypes: [.plainText], allowsMultipleSelection: true) { result in
                    status = switch result {
                    case .success(let urls): "Chose " + urls.map(\.lastPathComponent).sorted().joined(separator: " and ")
                    case .failure(let error): "Failed: \(error)"
                    }
                }
            Button("Save") { saves = true }
                .fileExporter(isPresented: $saves, document: Note(text: "Saved text"), contentType: .plainText, defaultFilename: "A: note") { result in
                    status = switch result {
                    case .success(let url): "Saved \(url.lastPathComponent)"
                    case .failure(let error): "Failed: \(error)"
                    }
                }
            Button("Move") { moves = true }
                .fileMover(isPresented: $moves, file: chosen) { result in
                    status = switch result {
                    case .success(let url): "Moved \(url.lastPathComponent) to \(url.deletingLastPathComponent().lastPathComponent)"
                    case .failure(let error): "Failed: \(error)"
                    }
                } onCancellation: {
                    status = "Not moved"
                }
            Text(status)
        }
    }
}

@_cdecl("tepui_demo_create_winui_files_session")
public func tepui_demo_create_winui_files_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepFilesDemoView()
        }
    } ?? 0
}

/// Modifiers that come and go on views that stay, disabled controls, shortcuts, and an editor.
public struct TepModifierChangesDemoView: View {
    @State private var on = false
    @State private var text = "One"
    @State private var query = ""
    @State private var flag = true

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Switch") { on.toggle() }
            Text("Changing text")
                .font(on ? .title : nil)
                .foregroundColor(on ? .red : nil)
                .lineLimit(on ? 1 : nil)
            Text("Framed text").frame(width: on ? 300 : nil)
            VStack { Text("In a stack") }
                .frame(minWidth: on ? 320 : nil, maxWidth: on ? 340 : nil, minHeight: on ? 60 : nil)
            Toggle("Switch row", isOn: $flag).disabled(on)
            HStack {
                Button("Settings") {}.keyboardShortcut(on ? KeyboardShortcut(",") : nil)
                Button("Tab three") {}.keyboardShortcut("3")
                Button("Default") {}.keyboardShortcut(.defaultAction)
                Button("Back out") {}.keyboardShortcut(.cancelAction)
                Button("Erase") {}.keyboardShortcut(.delete, modifiers: [])
            }
            TextEditor(text: $text).frame(height: 70)
            Text("Lines: \(text.split(separator: "\n", omittingEmptySubsequences: false).count)")
            List { Text("A row") }.searchable(text: $query).disabled(on)
        }
        .padding(12)
    }
}

/// scrollTo and scrollPosition: near and far rows of a long list, a new row, and an edge.
public struct TepScrollToDemoView: View {
    @State private var count = 1000
    @State private var position = ScrollPosition()
    @State private var messages = 50

    public init() {}

    public var body: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Button("Row 600 to the top") { proxy.scrollTo(600, anchor: .top) }
                    Button("Show row 603") { proxy.scrollTo(603) }
                    Button("Show row 300") { proxy.scrollTo(300) }
                }
                HStack {
                    Button("Add a row") {
                        count += 1
                        proxy.scrollTo(count - 1, anchor: .bottom)
                    }
                    Button("Center a line") { withAnimation { proxy.scrollTo("line-40", anchor: .center) } }
                    Button("Other end") { position.scrollTo(edge: .bottom) }
                    Button("New message") { messages += 1 }
                    Button("End, then line 10") {
                        proxy.scrollTo("line-79", anchor: .bottom)
                        proxy.scrollTo("line-10", anchor: .top)
                    }
                    Button("Show column 1") {
                        proxy.scrollTo("right-1")
                        proxy.scrollTo("inner-1")
                    }
                    Button("Show column 20") {
                        proxy.scrollTo("right-20")
                        proxy.scrollTo("inner-20")
                    }
                }
                // From right to left: the whole view, and only what is in it.
                ScrollView(.horizontal) {
                    HStack { ForEach(0..<40, id: \.self) { Text("Right \($0)").id("right-\($0)") } }
                }
                .environment(\.layoutDirection, .rightToLeft)
                ScrollView(.horizontal) {
                    HStack { ForEach(0..<40, id: \.self) { Text("Inner \($0)").id("inner-\($0)") } }
                        .environment(\.layoutDirection, .rightToLeft)
                }
                HStack {
                    List {
                        ForEach(0..<count, id: \.self) { row in
                            VStack(alignment: .leading) {
                                Text("Row \(row)")
                                if row % 4 == 0 { Text("A taller row") }
                            }
                        }
                    }
                    ScrollView {
                        VStack(alignment: .leading) {
                            ForEach(0..<80, id: \.self) { Text("Line \($0)").id("line-\($0)") }
                        }
                    }
                    ScrollView {
                        VStack(alignment: .leading) {
                            ForEach(0..<60, id: \.self) { Text("Item \($0)").id("item-\($0)") }
                        }
                    }
                    .scrollPosition($position)
                    List(0..<(messages * 4), id: \.self) { Text("Entry \($0)") }
                        .defaultScrollAnchor(.bottom)
                    ScrollView {
                        VStack(alignment: .leading) {
                            ForEach(0..<messages, id: \.self) { Text("Message \($0)") }
                        }
                    }
                    .defaultScrollAnchor(.bottom)
                    // A scroll view in another one.
                    ScrollView {
                        VStack(alignment: .leading) {
                            ForEach(0..<20, id: \.self) { Text("Outer \($0)").id("outer-\($0)") }
                            ScrollView {
                                VStack(alignment: .leading) { ForEach(0..<40, id: \.self) { Text("Nested \($0)").id("nested-\($0)") } }
                            }
                            .frame(height: 100)
                            ForEach(20..<60, id: \.self) { Text("Outer \($0)") }
                        }
                    }
                }
            }
            .padding(12)
            .onAppear {
                proxy.scrollTo("nested-30", anchor: .top)
                proxy.scrollTo("outer-8", anchor: .top)
                proxy.scrollTo("line-60", anchor: .top)
                proxy.scrollTo("line-45", anchor: .top)
            }
        }
    }
}

/// Where scroll views start, stay and put content that fits, one by one (`scroll.roles`), and that a
/// page is where it was scrolled to after another was shown over it (`scroll.kept`).
public struct TepScrollAnchorsDemoView: View {
    @State private var count = 2

    public init() {}

    private func lines(_ name: String, _ count: Int) -> some View {
        VStack(alignment: .leading) { ForEach(0..<count, id: \.self) { Text("\(name) \($0)") } }
    }

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Button("Add") { count += 30 }
                    NavigationLink("Next page") { Text("The next page") }
                }
                HStack {
                    ScrollView { lines("Chat", count) }
                        .defaultScrollAnchor(.bottom, for: .sizeChanges)
                        .defaultScrollAnchor(.bottom, for: .alignment)
                    ScrollView { lines("Follow", count + 48) }
                        .defaultScrollAnchor(.bottom, for: .sizeChanges)
                    ScrollView { lines("Start", count + 48) }
                        .defaultScrollAnchor(.bottom, for: .initialOffset)
                        .defaultScrollAnchor(.top, for: .sizeChanges)
                    ScrollView { lines("Middle", 2) }
                        .defaultScrollAnchor(.center, for: .alignment)
                    List(0..<300, id: \.self) { Text("Row \($0)") }
                }
                ScrollView(.horizontal) { Text("At the end") }
                    .defaultScrollAnchor(.trailing, for: .alignment)
            }
            .padding(12)
            .navigationTitle("First page")
        }
    }
}

@_cdecl("tepui_demo_create_winui_scrollanchors_session")
public func tepui_demo_create_winui_scrollanchors_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepScrollAnchorsDemoView() }
    } ?? 0
}

/// Stops every 70 points, which no behavior of the framework does.
private struct TepEverySeventyBehavior: ScrollTargetBehavior {
    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        target.rect.origin.y = (target.rect.minY / 70).rounded() * 70
    }
}

/// Scroll views that stop at pages or views, and bars that show when asked.
public struct TepScrollStopsDemoView: View {
    @State private var flashes = 0
    @State private var place = 0
    @State private var isTall = false
    @State private var position = ScrollPosition(idType: Int.self)
    @State private var shown: [Int] = []
    @State private var isFirstShown = false
    @State private var phases = ""

    public init() {}

    private func rows(_ name: String) -> some View {
        VStack(spacing: 0) { ForEach(0..<40, id: \.self) { Text("\(name) \($0)").frame(height: 50) } }.scrollTargetLayout()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button("Flash") { flashes += 1 }
                Button("Taller") { isTall.toggle() }
                Text("Own at \(place)")
                Button("To 500") { position.scrollTo(y: 500) }
                Text("At row \(position.viewID(type: Int.self) ?? -1)")
                Text("Showing \(shown.first ?? -1) to \(shown.last ?? -1)")
                Text(verbatim: "Phases\(phases)")
                Text(isFirstShown ? "The first shows" : "The first is away")
            }
            HStack {
                ScrollView { rows("Page") }.scrollTargetBehavior(.paging)
                ScrollView { rows("View") }.scrollTargetBehavior(.viewAligned)
                ScrollView { rows("Center") }.scrollTargetBehavior(.viewAligned(anchor: .center))
                ScrollView { rows("One") }.scrollTargetBehavior(.viewAligned(limitBehavior: .alwaysByOne))
                ScrollView { rows("Own") }.scrollTargetBehavior(TepEverySeventyBehavior())
                    .onScrollGeometryChange(for: Int.self, of: { Int($0.contentOffset.y.rounded()) }) { _, new in place = new }
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(0..<2000, id: \.self) { Text("Lazy \($0)").frame(height: 50) }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
            .frame(height: isTall ? 260 : 220)
            HStack {
                ScrollView { rows("Flashed") }.scrollIndicatorsFlash(trigger: flashes)
                ScrollView { rows("Quiet") }
                ScrollView { rows("Followed") }.scrollPosition($position)
                    .onScrollTargetVisibilityChange(idType: Int.self) { shown = $0 }
                    .onScrollPhaseChange { _, new in phases += " \(new)" }
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(0..<40, id: \.self) { row in
                            Text("Faded \(row)").frame(height: 50)
                                .scrollTransition { effect, phase in effect.opacity(phase.isIdentity ? 1 : 0.2) }
                                .onScrollVisibilityChange { if row == 0 { isFirstShown = $0 } }
                        }
                    }
                }
                ScrollView([.horizontal, .vertical]) { Text("Both ways").frame(width: 2000, height: 2000) }
                ScrollView([.horizontal, .vertical]) { Text("One way").frame(width: 2000, height: 2000) }
                    .scrollGestureAxisLock(.directional)
            }
            .frame(height: 150)
        }
        .padding(12)
    }
}

@_cdecl("tepui_demo_create_winui_scrollstops_session")
public func tepui_demo_create_winui_scrollstops_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepScrollStopsDemoView() }
    } ?? 0
}

/// A page of the app that is written in C# (`CustomerPage.cs` in the harness).
private struct CustomerPage: TepNativeViewRepresentable {
    let name: String
    let save: @MainActor (String) -> Void

    var nativeViewData: [String: String] { ["name": name] }
    func nativeViewSent(_ message: String, context: TepNativeViewContext<Void>) { save(message) }

    func makeNativeView(context: TepNativeViewContext<Void>) -> TepConformanceNativeHandle { TepConformanceNativeHandle() }
    func updateNativeView(_ nativeView: TepConformanceNativeHandle, context: TepNativeViewContext<Void>) {}
}

/// A Swift screen around a page in C#: it gets data, keeps its own state, and answers.
public struct TepNativePageDemoView: View {
    private let customers = ["Ada", "Grace"]
    @State private var index = 0
    @State private var showsPage = true
    @State private var saved = "Nothing saved"

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Button("Next customer") { index = (index + 1) % customers.count }
                Button(showsPage ? "Close page" : "Open page") { showsPage.toggle() }
                Text(saved)
            }
            if showsPage {
                CustomerPage(name: customers[index]) { saved = "Saved for \(customers[index]): \($0)" }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_nativepage_session")
public func tepui_demo_create_winui_nativepage_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepNativePageDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_scrollto_session")
public func tepui_demo_create_winui_scrollto_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepScrollToDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_changes_session")
public func tepui_demo_create_winui_changes_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepModifierChangesDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_longlists_session")
public func tepui_demo_create_winui_longlists_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepLongListsDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_winui_containers_session")
public func tepui_demo_create_winui_containers_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepContainersDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_android_containers_session")
public func tepui_demo_create_android_containers_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepContainersDemoView()
        }
    } ?? 0
}

// MARK: - Scenes, Media, Animators & Escape Hatch Conformance (`scenes.*`)

private struct TepConformanceTextDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.plainText]
    var text: String = "Hello Document"
    init(text: String = "Hello Document") { self.text = text }
    init(configuration: FileDocumentReadConfiguration) throws {
        self.text = configuration.file.regularFileContents.flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }
    func fileWrapper(configuration: FileDocumentWriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

private final class TepConformanceNativeHandle: NSObject {}

private struct TepConformanceNativeHost: TepNativeViewRepresentable {
    var nativeViewTypeName: String { "ConformanceHost" }
    func makeNativeView(context: TepNativeViewContext<Void>) -> TepConformanceNativeHandle {
        TepConformanceNativeHandle()
    }
    func updateNativeView(_ nativeView: TepConformanceNativeHandle, context: TepNativeViewContext<Void>) {}
}

/// App scenes, media, animators, materials & native representable conformance (`scenes.*`).
public struct TepScenesAndMediaDemoView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedDates: Set<DateComponents> = []
    @State private var renamedCount = 0
    @State private var pastedText = "none"
    @State private var animatorPulse = false

    public init() {}

    public var body: some View {
        let auxWindow = Window("Inspector Window", id: "conformance-aux") { Text("Aux Window") }
        let _ = Settings { Text("App Settings") }
        let docScene = DocumentGroup(newDocument: { TepConformanceTextDocument() }) { _ in Text("Doc Editor") }
        let menuExtra = MenuBarExtra("Status", systemImage: "star") { Text("Status Menu") }
        let sidebarCmds = SidebarCommands()._asCommandDescriptors()
        let renderer = ImageRenderer(content: Text("Rendered Snapshot"))
        let assetResolved = TepAssetCatalog.resolveColor(named: "BrandAccent") != nil

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Scenes & Media Conformance")
                    .font(.headline)

                Text("Phase: \(scenePhase.rawValue) | Scenes: \(auxWindow.id),\(TepSceneIDs.settings),\(docScene.title),\(menuExtra.title)")
                Text("SidebarCmds: \(sidebarCmds.count) | RendererScale: \(Int(renderer.scale)) | Asset: \(assetResolved ? "found" : "fallback")")

                HStack(spacing: 10) {
                    PasteButton(payloadType: String.self) { items in
                        pastedText = items.first ?? "empty"
                    }
                    RenameButton()
                        .renameAction { renamedCount += 1 }
                    Text("Renamed: \(renamedCount) | Pasted: \(pastedText)")
                }

                MultiDatePicker("Milestone Dates", selection: $selectedDates)

                AsyncImage(url: nil) { phase in
                    switch phase {
                    case .empty:
                        Text("Async Placeholder")
                    case .success(let image):
                        image
                    case .failure:
                        Text("Async Failed")
                    }
                }

                HStack(spacing: 10) {
                    PhaseAnimator([false, true], trigger: animatorPulse) { active in
                        Text(active ? "Phase Active" : "Phase Ready")
                            .opacity(active ? 0.9 : 1.0)
                    }
                    KeyframeAnimator(initialValue: 1.0, trigger: animatorPulse) { scale in
                        Text("Keyframe \(Int(scale * 100))%")
                    } keyframes: { _ in
                        KeyframeTrack {
                            LinearKeyframe(1.0, duration: 0.1)
                        }
                    }
                }

                HStack(spacing: 10) {
                    Text("Visual Effect")
                        .visualEffect { effect, _ in effect.opacity(0.95) }
                    Text("Scroll Transition")
                        .scrollTransition { effect, _ in effect.opacity(1.0) }
                    Text("Material Card")
                        .padding(8)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                }

                TepConformanceNativeHost()
                    .frame(width: 140, height: 32)
            }
            .padding(16)
        }
    }
}

@_cdecl("tepui_demo_create_winui_scenes_session")
public func tepui_demo_create_winui_scenes_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepScenesAndMediaDemoView()
        }
    } ?? 0
}

@_cdecl("tepui_demo_create_android_scenes_session")
public func tepui_demo_create_android_scenes_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepAndroidSessionRegistry.shared.createSession {
            TepScenesAndMediaDemoView()
        }
    } ?? 0
}

// With names that a Mac has in AppKit.
#if !os(macOS)
/// An image goes to the system's clipboard and comes back from there.
public struct TepClipboardImagesDemoView: View {
    @State private var found = "nothing"
    @State private var pasted: Image?

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Found \(found)")
            Button("Copy image") {
                // Eight by four, red at the left and blue at the right.
                UIPasteboard.general.image = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAgAAAAECAIAAAA8r+mnAAAAEklEQVR4nGP4z8CAFWEXJUsCAFpeH+EeQoQoAAAAAElFTkSuQmCC").flatMap { UIImage(data: $0) }
            }
            Button("Copy text") { UIPasteboard.general.string = "words" }
            Button("Look") {
                let clipboard = UIPasteboard.general
                let size = clipboard.image.map { "\(Int($0.size.width)) by \(Int($0.size.height))" }
                found = "\(size ?? "no image"), \(clipboard.hasImages), \(clipboard.string ?? "no text")"
            }
            PasteButton(payloadType: Image.self) { pasted = $0.first }
            if let pasted {
                pasted.resizable().frame(width: 80, height: 40).accessibilityLabel("Pasted image")
            }
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_clipboard_images_session")
public func tepui_demo_create_winui_clipboard_images_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession { TepClipboardImagesDemoView() }
    } ?? 0
}

/// An alert that code shows while a sheet is open.
struct TepAppAlertsDemoApp: App {
    private struct Page: View {
        @State private var hasSheet = false
        @State private var asksOutside = false
        @State private var answer = "Not asked"

        var body: some View {
            Button("Show sheet") { hasSheet = true }
                .padding(20)
                .sheet(isPresented: $hasSheet) {
                    VStack(spacing: 12) {
                        Text(answer)
                        Button("Ask") {
                            let alert = NSAlert()
                            alert.messageText = "Replace the file?"
                            alert.addButton(withTitle: "Replace")
                            alert.addButton(withTitle: "Cancel")
                            alert.beginSheetModal(for: nil) { answer = $0 == .alertFirstButtonReturn ? "Replaced" : "Kept" }
                        }
                        Button("Ask outside") { asksOutside = true }
                        Button("Done") { hasSheet = false }
                    }
                    .padding(20)
                }
                .alert("From the window", isPresented: $asksOutside) { Button("OK") {} }
        }
    }

    var body: some Scene { WindowGroup("Alerts") { Page() } }
}

@_cdecl("tepui_demo_create_winui_appalerts_session")
public func tepui_demo_create_winui_appalerts_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createAppSession(TepAppAlertsDemoApp()) } ?? 0
}
#endif

// MARK: - Pictures of views

#if !os(macOS) // where Apple's draws them
/// What ImageRenderer draws, looked at pixel by pixel. The first pictures are drawn before a window is open.
@MainActor
struct TepViewPicturesDemoView: View {
    @State private var results: [String]
    @State private var clicks = 0
    @State private var order: [String] = []
    @State private var pressed: [String] = []

    init() { _results = State(initialValue: Self.look(at: "before the window")) }

    private static let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1)

    private struct Sized: View {
        var body: some View {
            HStack(spacing: 0) {
                TepViewPicturesDemoView.red
                GeometryReader { Color(red: 0, green: $0.size.width == 60 ? 1 : 0, blue: 1) }
            }
            .frame(width: 120, height: 60)
        }
    }

    private static func symbols() -> some View {
        Canvas { context, size in
            if let color = context.resolveSymbol(id: "color") { context.draw(color, in: CGRect(x: 0, y: 0, width: 10, height: 10)) }
            if let box = context.resolveSymbol(id: "box") { context.draw(box, at: CGPoint(x: 50, y: 30)) }
            if let circle = context.resolveSymbol(id: "circle") { context.draw(circle, in: CGRect(x: 80, y: 0, width: 20, height: 20)) }
        } symbols: {
            red.tag("color")
            red.frame(width: 20, height: 10).tag("box")
            Circle().fill(blue).tag("circle")
        }
        .frame(width: 100, height: 60)
    }

    /// Each finding that is wrong, or that all is as it should be.
    static func look(at when: String) -> [String] {
        var wrong: [String] = []
        func draw(_ name: String, _ view: some View, scale: CGFloat = 1, size: ProposedViewSize = .unspecified) -> CGImage? {
            let renderer = ImageRenderer(content: view)
            (renderer.scale, renderer.proposedSize) = (scale, size)
            let image = renderer.cgImage
            if image == nil { wrong.append("\(name): no picture") }
            return image
        }
        func check(_ name: String, _ image: CGImage?, _ width: Int, _ height: Int, _ pixels: [(Int, Int, [Int])]) {
            guard let image else { return }
            if image.width != width || image.height != height { return wrong.append("\(name): \(image.width) x \(image.height)") }
            for (x, y, color) in pixels {
                let at = (y * width + x) * 4, seen = image.rgbaData[at..<(at + 4)].map(Int.init)
                if seen != color { wrong.append("\(name) at \(x), \(y): \(seen)") }
            }
        }
        let isRed = [255, 0, 0, 255], isBlue = [0, 0, 255, 255], isClear = [0, 0, 0, 0]
        let shapes = HStack(spacing: 0) {
            red.frame(width: 20, height: 10)
            Circle().fill(blue).frame(width: 30, height: 10)
        }
        for scale in [1, 2, 3] {
            check("shapes at \(scale)", draw("shapes", shapes, scale: CGFloat(scale)), 50 * scale, 10 * scale, [
                (5 * scale, 5 * scale, isRed), (35 * scale, 5 * scale, isBlue), (22 * scale, 5 * scale, isClear), (49 * scale, 5 * scale, isClear),
            ])
        }
        check("half", draw("half", red.opacity(0.5).frame(width: 10, height: 10)), 10, 10, [(5, 5, [255, 0, 0, 128])])
        check("sized", draw("sized", Sized()), 120, 60, [(30, 30, isRed), (90, 30, [0, 255, 255, 255])])
        check("filling", draw("filling", red), 10, 10, [(9, 9, isRed)])
        check("filled", draw("filled", red, size: ProposedViewSize(width: 40, height: 30)), 40, 30, [(0, 0, isRed), (39, 29, isRed)])
        let wide = HStack(spacing: 0) { red.frame(width: 30, height: 20); blue.frame(width: 30, height: 20) }.padding(5)
        check("wider", draw("wider", wide, size: ProposedViewSize(width: 40, height: 10)), 70, 30, [(6, 6, isRed), (63, 23, isBlue), (2, 2, isClear)])
        let cut = VStack(spacing: 0) {
            red.frame(width: 60, height: 10).frame(width: 20, height: 10).clipped()
            blue.frame(height: 10)
        }
        check("cut", draw("cut", cut, size: ProposedViewSize(width: 40, height: 20)), 40, 20, [(20, 5, isRed), (5, 5, isClear), (1, 15, isBlue), (38, 15, isBlue)])
        check("light", draw("light", Color.primary.frame(width: 10, height: 10).environment(\.colorScheme, .dark).background(red)), 10, 10, [(5, 5, [255, 255, 255, 255])])
        check("symbols", draw("symbols", symbols()), 100, 60, [
            (1, 1, isRed), (41, 26, isRed), (58, 33, isRed), (38, 30, isClear), (90, 10, isBlue), (81, 1, isClear),
        ])
        let renderer = ImageRenderer(content: red.frame(width: 20, height: 20))
        if let data = renderer.pngData, let image = UIImage(data: data) {
            check("an image", draw("an image", Image(uiImage: image).resizable().frame(width: 40, height: 40)), 40, 40, [(20, 20, isRed)])
            let template = Image(uiImage: image).renderingMode(.template)
            check("a template", draw("a template", template.foregroundStyle(Color(red: 0, green: 0, blue: 1))), 20, 20, [(10, 10, isBlue)])
            check("tiles", draw("tiles", Image(uiImage: image).resizable(resizingMode: .tile).frame(width: 30, height: 30)), 30, 30, [(2, 2, isRed), (28, 28, isRed)])
        } else {
            wrong.append("no file")
        }
        for scale in [1.0, 4.0] {
            guard let text = draw("text", Text(verbatim: "Hello").foregroundStyle(red), scale: scale) else { continue }
            let points = (Double(text.width) / scale, Double(text.height) / scale)
            if points.0 < 20 || points.0 > 60 || points.1 < 12 || points.1 > 30 { wrong.append("text: \(points)") }
            let alphas = (0..<text.width * text.height).map { text.rgbaData[$0 * 4 + 3] }
            let solid = alphas.filter { $0 == 255 }.count, soft = alphas.filter { $0 > 0 && $0 < 255 }.count
            // Enlarged from fewer pixels it would be soft all over.
            if scale == 4, solid < soft { wrong.append("text: \(solid) solid pixels and \(soft) soft ones") }
        }
        if ImageRenderer(content: EmptyView()).cgImage != nil { wrong.append("nothing has a picture") }
        return wrong.isEmpty ? ["All as it should be \(when)"] : wrong.map { "Wrong \(when): \($0)" }
    }

    private func drawOne() {
        let image = ImageRenderer(content: Self.red.frame(width: 10, height: 10)).cgImage
        pressed.append(image.map { Array($0.rgbaData.prefix(4)) == [255, 0, 0, 255] } == true ? "drawn" : "nothing")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(results, id: \.self) { Text(verbatim: $0) }
            Button("Draw") {
                Task { order.append("task") }
                let before = clicks
                let found = Self.look(at: "in a click")
                order.append(clicks == before ? "drawn" : "interrupted")
                results += found
            }
            Button("Draw later") { Task { results += Self.look(at: "in a task") } }
            // Pressed for real: XAML is still handling the key or the mouse then.
            HStack {
                Button("Press") { drawOne() }
                Button("Shortcut") { drawOne() }.keyboardShortcut("d", modifiers: [.command, .shift])
                Text("Tap").onTapGesture { drawOne() }
                Text("Keys").focusable().onKeyPress("k") { drawOne(); return .handled }
                Menu("Menu") { Button("In the menu") { drawOne() } }
                Toggle("Switch", isOn: Binding { false } set: { _ in drawOne() })
            }
            Text(verbatim: "Pressed: \(pressed.joined(separator: ", "))")
            Button("Count") { clicks += 1 }
            Text(verbatim: "Counted \(clicks), \(order.joined(separator: " then "))")
            Self.symbols()
        }
        .padding(16)
    }
}

@_cdecl("tepui_demo_create_winui_view_pictures_session")
public func tepui_demo_create_winui_view_pictures_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepViewPicturesDemoView()
        }
    } ?? 0
}
#endif

// MARK: - Real presses

/// Notes each value that a control writes, for checks with the real mouse and keyboard.
@MainActor
struct TepRealPressesDemoView: View {
    @State private var written: [String] = []
    @State private var tab = "one"
    @State private var row: String? = "first"
    @State private var part = "left"
    @State private var menu = "small"
    @State private var isOn = false
    @State private var count = 0
    @State private var opened: String?

    private func noting<Value>(_ name: String, _ value: Binding<Value>) -> Binding<Value> {
        Binding {
            value.wrappedValue
        } set: {
            written.append("\(name) \(($0 as? String?).map { $0 ?? "nothing" } ?? "\($0)")")
            value.wrappedValue = $0
        }
    }

    private func isOpen(_ name: String) -> Binding<Bool> {
        Binding { opened == name } set: { opened = $0 ? name : nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Written: \(written.joined(separator: ", "))")
            HStack {
                TabView(selection: noting("tab", $tab)) {
                    Text("Page one").tabItem { Text("Tab one") }.tag("one")
                    Text("Page two").tabItem { Text("Tab two") }.tag("two")
                }
                List(selection: noting("row", $row)) {
                    Text("First row").tag("first")
                    Text("Second row").tag("second")
                }
                .frame(width: 200)
            }
            .frame(height: 170)
            Picker("Part", selection: noting("part", $part)) {
                Text("Left part").tag("left")
                Text("Right part").tag("right")
            }
            .pickerStyle(.segmented)
            Picker("Size", selection: noting("size", $menu)) {
                Text("Small size").tag("small")
                Text("Large size").tag("large")
            }
            Toggle("Switch", isOn: noting("switch", $isOn))
            Stepper("Count", value: noting("count", $count))
            HStack {
                Button("Open alert") { opened = "alert" }
                Button("Open choices") { opened = "choices" }
                Button("Open warning") { opened = "warning" }
                Button("Open sheet") { opened = "sheet" }
                Button("Open popover") { opened = "popover" }
                    .popover(isPresented: isOpen("popover")) {
                        Button("In popover") { written.append("in popover") }.padding()
                    }
                Menu("Open menu") { Button("In menu") { written.append("in menu") } }
            }
        }
        .padding(16)
        .alert("Remove it?", isPresented: isOpen("alert")) {
            Button("Remove", role: .destructive) { written.append("removed") }
            Button("Keep", role: .cancel) { written.append("kept") }
        }
        .alert("Erase all?", isPresented: isOpen("warning")) {
            Button("Erase", role: .destructive) { written.append("erased") }
        }
        .confirmationDialog("Which one?", isPresented: isOpen("choices"), titleVisibility: .visible) {
            Button("The first") { written.append("chose first") }
            Button("The last") { written.append("chose last") }
        }
        .sheet(isPresented: isOpen("sheet"), onDismiss: { written.append("sheet closed") }) {
            Text("Only words here").padding(40)
        }
    }
}

@_cdecl("tepui_demo_create_winui_real_presses_session")
public func tepui_demo_create_winui_real_presses_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createSession {
            TepRealPressesDemoView()
        }
    } ?? 0
}
