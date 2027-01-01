#if os(Linux) && canImport(CGTK4Adwaita)
import Testing
import CGTK4Adwaita
@testable import TepCore
@testable import TepGTK
extension GTK4LiveBackendTests {
    /// A host that takes one widget in such a place would leave the others out.
    @Test("Two views in any place for views are both shown") @MainActor
    func severalViewsInAnyPlace() {
        @ViewBuilder func two() -> some View { TepCore.Text("A"); TepCore.Text("B") }
        func look<V: View>(_ name: String, _ view: V) {
            let backend = GTK4AdwaitaBackend(enableLiveDisplay: true)
            let reconciler = Reconciler(backend: backend)
            reconciler.mount(VStack { view })
            for text in ["A", "B"] {
                let shown = backend.liveWidgets.filter { $0.value.kind == .text && $0.value.properties.text == text }
                #expect(!shown.isEmpty && shown.allSatisfy { widget, _ in backend.nativePointers[widget].map { gtk_widget_get_parent($0) != nil } ?? false }, "\(text) of \(name)")
            }
            // The place alone isn't enough: a menu has items beside its label.
            let boxes = backend.liveWidgets.filter { $0.value.kind == .text && ["A", "B"].contains($0.value.properties.text) }
                .keys.map { backend.nativePointers[$0].map { gtk_widget_get_parent($0) } ?? nil }
            if name.hasSuffix("label") { #expect(Set(boxes).count == 1, "A and B of \(name) are apart") }
            _ = reconciler
        }
        let on = Binding.constant(true)
        look("button label", Button(action: {}) { two() })
        look("toggle label", Toggle(isOn: on) { two() })
        look("link label", Link(destination: URL(string: "https://a.b")!) { two() })
        look("navlink label", NavigationStack { NavigationLink { TepCore.Text("d") } label: { two() } })
        look("menu label", Menu { Button("x") {} } label: { two() })
        look("stepper label", Stepper(value: .constant(1)) { two() })
        look("slider label", Slider(value: .constant(0.5)) { two() })
        look("progress label", ProgressView(value: 0.5) { two() })
        look("gauge label", Gauge(value: 0.5) { two() })
        look("labeled content", LabeledContent { two() } label: { TepCore.Text("l") })
        look("labeled label", LabeledContent { TepCore.Text("c") } label: { two() })
        look("label title", TepCore.Label { two() } icon: { TepCore.Image(systemName: "star") })
        look("section header", List { Section { TepCore.Text("r") } header: { two() } })
        look("section footer", List { Section { TepCore.Text("r") } footer: { two() } })
        look("form section header", Form { Section { TepCore.Text("r") } header: { two() } })
        look("form section", Form { Section("s") { two() } })
        look("list", List { two() })
        look("list section", List { Section { two() } })
        look("scroll", ScrollView { two() })
        look("scroll h", ScrollView(.horizontal) { two() })
        look("group", Group { two() })
        look("control group", ControlGroup { Button("x") {}; two() })
        look("overlay", Color.red.overlay { two() })
        look("background", Color.red.background { two() })
        look("inset", Color.red.safeAreaInset(edge: .bottom) { two() })
        look("sheet", Color.red.sheet(isPresented: on) { two() })
        look("popover", Button("p") {}.popover(isPresented: on) { two() })
        look("navstack", NavigationStack { two() })
        look("split", NavigationSplitView { two() } detail: { TepCore.Text("d") })
        look("split detail", NavigationSplitView { TepCore.Text("d") } detail: { two() })
        look("tab", TabView { Tab("t", systemImage: "star") { two() } })
        look("toolbar item", NavigationStack { TepCore.Text("x").toolbar { ToolbarItem { two() } } })
        look("toolbar title", NavigationStack { TepCore.Text("x").toolbar { ToolbarItem(placement: .principal) { two() } } })
        look("unavailable", ContentUnavailableView { two() } description: { TepCore.Text("d") } actions: { Button("x") {} })
        look("unavailable actions", ContentUnavailableView { TepCore.Text("t") } description: { TepCore.Text("d") } actions: { two() })
        look("hsplit", HSplitView { two() })
        look("inspector", TepCore.Text("x").inspector(isPresented: on) { two() })
        look("viewthatfits", ViewThatFits { HStack { two() } })
        look("grid", Grid { GridRow { two() } })
        look("lazyvgrid", LazyVGrid(columns: [GridItem()]) { two() })
        look("geometry", GeometryReader { _ in two() })
        look("anyview", AnyView(two()))
    }
}
#endif
