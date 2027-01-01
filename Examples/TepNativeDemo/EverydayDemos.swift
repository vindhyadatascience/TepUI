#if os(Windows)
import Foundation
import TepCore
import TepWinUI

// Ordinary pages, whose look was compared with Apple's.

struct TepEverydayItem: Identifiable { let id: Int; var name: String }
struct TepEverydayListDemoView: View {
    @State private var items = (1...3).map { TepEverydayItem(id: $0, name: "Item \($0)") }; @State private var find = ""; @State private var open = true
    var body: some View {
        NavigationStack {
            List {
                Section("Rows") {
                    ForEach(items) { item in Text(item.name) }.onDelete { _ in }
                    HStack { Image(systemName: "folder"); Text("Row with a stack"); Spacer(); Text("12").foregroundStyle(.secondary) }
                    Label("A label", systemImage: "star")
                    VStack(alignment: .leading, spacing: 4) { Text("Headline").font(.headline); Text("A longer description of this row that needs more than one line to be read").font(.subheadline).foregroundStyle(.secondary) }
                }
                Section {
                    Text("No separator").listRowSeparator(.hidden)
                    Text("Own color").listRowBackground(Color.yellow)
                    Text("Own insets").listRowInsets(EdgeInsets(top: 0, leading: 40, bottom: 0, trailing: 0))
                    HStack { Circle().fill(.blue).frame(width: 30, height: 30); VStack(alignment: .leading) { Text("Avatar"); Text("sub").font(.caption) }; Spacer(); Image(systemName: "chevron.right") }
                } footer: { Text("Footer") }
                Section("Outline") {
                    DisclosureGroup("Group", isExpanded: $open) { Text("Child 1"); Text("Child 2") }
                    NavigationLink("Next", value: 1)
                }
            }
            .navigationTitle("Lists").navigationBarTitleDisplayMode(.inline)
            .searchable(text: $find, prompt: "Find items")
            .toolbar { ToolbarItem(placement: .topBarLeading) { EditButton() }; ToolbarItem(placement: .topBarTrailing) { Button { } label: { Label("Add", systemImage: "plus") } }; ToolbarItem(placement: .bottomBar) { Text("3 items") } }
        }
    }
}

@_cdecl("tepui_demo_create_winui_everydaylists_session")
public func tepui_demo_create_winui_everydaylists_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepEverydayListDemoView() } } ?? 0
}

struct TepEverydayPagesDemoView: View {
    @State private var tab = 0; @State private var path = [1]
    var body: some View {
        TabView(selection: $tab) {
            NavigationStack(path: $path) {
                List(1..<4) { NavigationLink("Row \($0)", value: $0) }
                    .navigationTitle("Home")
                    .navigationDestination(for: Int.self) { n in
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Detail \(n)").font(.title).accessibilityIdentifier("page above")
                            Text("Body text of the page that is long enough to go over to a second line here.")
                            Spacer()
                            Button("Continue") {}.buttonStyle(.borderedProminent).frame(maxWidth: .infinity).accessibilityIdentifier("page below")
                        }
                        .padding()
                        .navigationTitle("Detail").navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .primaryAction) { Button("Save") {} }
                            ToolbarItem(placement: .topBarTrailing) { Menu { Button("One") {} } label: { Image(systemName: "ellipsis.circle") } }
                        }
                    }
            }
            .tabItem { Label("Home", systemImage: "house") }.tag(0).badge(3)
            VStack {
                Text("Above").accessibilityIdentifier("tab above")
                Spacer()
                Text("Below").accessibilityIdentifier("tab below")
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }.tag(1)
            Text("Three").tabItem { Label("Settings", systemImage: "gear") }.tag(2)
        }
    }
}

@_cdecl("tepui_demo_create_winui_everydaynav_session")
public func tepui_demo_create_winui_everydaynav_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepEverydayPagesDemoView() } } ?? 0
}

struct TepEverydayControlsDemoView: View {
    @State private var on = true; @State private var name = ""; @State private var pick = 1; @State private var v = 0.4; @State private var open = true; @State private var long = "Some text to edit"
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack { Button("Plain") {}.buttonStyle(.plain); Button("Default") {}; Button("Bordered") {}.buttonStyle(.bordered); Button("Prominent") {}.buttonStyle(.borderedProminent) }
            HStack { Button("Delete", role: .destructive) {}.buttonStyle(.bordered); Button {} label: { Image(systemName: "plus") }.buttonStyle(.bordered); Button {} label: { Label("Add", systemImage: "plus") }.buttonStyle(.borderedProminent).tint(.green); Button("Off") {}.buttonStyle(.bordered).disabled(true) }
            HStack { Button("mini") {}.controlSize(.mini); Button("small") {}.controlSize(.small); Button("large") {}.controlSize(.large); Button("capsule") {}.buttonBorderShape(.capsule) }.buttonStyle(.bordered)
            HStack { TextField("Plain", text: $name); TextField("Rounded", text: $name).textFieldStyle(.roundedBorder); SecureField("Secret", text: $name).textFieldStyle(.roundedBorder) }
            Picker("Seg", selection: $pick) { Text("One").tag(1); Text("Two").tag(2); Text("Three").tag(3) }.pickerStyle(.segmented)
            HStack { Picker("Menu", selection: $pick) { Text("One").tag(1); Text("Two").tag(2) }; Menu("Actions") { Button("A") {} }; Link("Link", destination: URL(string: "https://example.com")!); Toggle("T", isOn: $on).toggleStyle(.button); Toggle("S", isOn: $on).fixedSize() }
            HStack { ProgressView(); ProgressView("Loading"); ProgressView(value: 0.5) { Text("Label") } currentValueLabel: { Text("50 %") } }
            HStack { Gauge(value: 0.4) { Text("Gauge") }; Gauge(value: 0.4) { Text("km") } currentValueLabel: { Text("40") }.gaugeStyle(.accessoryCircular) }
            Slider(value: $v) { Text("Vol") } minimumValueLabel: { Text("0") } maximumValueLabel: { Text("10") }
            GroupBox("Group") { Text("Inside the box").frame(maxWidth: .infinity, alignment: .leading) }
            DisclosureGroup("Disclosure", isExpanded: $open) { Text("Shown inside") }
            TextEditor(text: $long).frame(height: 50).border(Color.gray)
            HStack { Text("Secondary").foregroundStyle(.secondary); Text("Tertiary").foregroundStyle(.tertiary); Text("Tint").foregroundStyle(.tint); Text("Mono").monospaced(); Text("Head").font(.headline); Text("Cap").font(.caption) }
        }.padding().frame(width: 390, height: 760, alignment: .top).background(Color.white)
    }
}

@_cdecl("tepui_demo_create_winui_everydaycontrols_session")
public func tepui_demo_create_winui_everydaycontrols_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepEverydayControlsDemoView() } } ?? 0
}

struct TepEverydayFormDemoView: View {
    @State private var on = true; @State private var name = ""; @State private var pick = 1; @State private var n = 3; @State private var v = 0.4; @State private var day = Date(timeIntervalSince1970: 1_790_000_000)
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Airplane Mode", isOn: $on)
                    TextField("Name", text: $name)
                    LabeledContent("Version", value: "1.2.3")
                    Picker("Flavor", selection: $pick) { Text("Vanilla").tag(1); Text("Mint").tag(2) }
                    Stepper("Count: \(n)", value: $n)
                } header: { Text("General") } footer: { Text("A footer that explains what the settings above do, over two lines.") }
                Section("More") {
                    Slider(value: $v)
                    NavigationLink("Details") { Text("x") }
                    NavigationLink { Text("x") } label: { Label("Wi-Fi", systemImage: "wifi") }.badge("Home")
                    DatePicker("Day", selection: $day, displayedComponents: .date)
                    Button("Sign Out", role: .destructive) {}
                    Button("Plain action") {}
                    VStack(alignment: .leading) { Text("Title"); Text("Subtitle").font(.caption).foregroundStyle(.secondary) }
                    ProgressView(value: 0.6)
                    Text("Three").badge(3)
                }
            }
            .navigationTitle("Settings")
            .toolbar { ToolbarItem(placement: .primaryAction) { Button("Done") {} } }
        }
    }
}

@_cdecl("tepui_demo_create_winui_everydayforms_session")
public func tepui_demo_create_winui_everydayforms_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepEverydayFormDemoView() } } ?? 0
}
#endif
