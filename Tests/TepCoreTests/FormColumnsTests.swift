import Testing
@testable import TepCore

@Suite("formStyle(.columns)") @MainActor
struct FormColumnsTests {
    private struct Settings: View {
        var style = _FormStyleDescriptor.columns
        var body: some View {
            Form {
                TextField("Name", text: .constant("Ada"))
                TextField("Mail", text: .constant(""), prompt: Text("you@example.com")).disabled(true)
                Section("Look") {
                    Picker("Color", selection: .constant("red")) { Text("red").tag("red") }
                    LabeledContent("Version", value: "1.2")
                    Toggle("Sounds", isOn: .constant(true))
                }
                ForEach([1, 2], id: \.self) { Text("note \($0)") }
                HStack { TextField("Inside", text: .constant("")) }
            }
            .formStyle(style)
        }
    }

    /// The rows as "label | control".
    private func rows(_ backend: MockBackend) -> [String] {
        func describe(_ handle: WidgetHandle) -> String {
            guard let widget = backend.widgets[handle] else { return "?" }
            let p = widget.descriptor.properties
            if widget.descriptor.kind == .text { return p.text ?? "" }
            let inside = widget.children.map(describe).joined(separator: " ")
            return "\(widget.descriptor.kind)" + (p.labelsHidden == true ? "" : "(\(p.title ?? p.placeholder ?? ""))") + (inside.isEmpty ? "" : "[\(inside)]")
        }
        let grid = backend.widgets.values.first { $0.descriptor.kind == .grid }
        return (grid?.children ?? []).map { row in backend.widgets[row]!.children.map(describe).joined(separator: " | ") }
    }

    @Test("Controls are in a column after their labels, and other views in it too")
    func columns() throws {
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Settings())
        #expect(backend.widgets.values.allSatisfy { $0.descriptor.kind != .form && $0.descriptor.kind != .section })
        #expect(rows(backend) == [
            "Name | textField", "Mail | textField", " | Look", "Color | picker", "Version | 1.2",
            " | toggle(Sounds)", " | note 1", " | note 2", " | hStack()[textField(Inside)]",
        ], "\(rows(backend))")
        let fields = backend.widgets.values.map(\.descriptor).filter { $0.kind == .textField }.map(\.properties)
        let name = try #require(fields.first { $0.text == "Ada" })
        #expect(name.accessibilityLabel == "Name" && (name.placeholder ?? "").isEmpty)
        #expect(fields.contains { $0.placeholder == "you@example.com" && $0.isDisabled == true && $0.accessibilityLabel == "Mail" })
        withExtendedLifetime(reconciler) {}
    }

    @Test("Other forms are grouped")
    func grouped() {
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(Settings(style: .grouped))
        #expect(backend.findFirst(kind: .form) != nil && backend.findFirst(kind: .grid) == nil)
        withExtendedLifetime(reconciler) {}
    }

    @Test("Text fields after a label in a grouped form have one width where a field has a box")
    func labeledFields() {
        struct Fields: View {
            var body: some View {
                LabeledContent("Name") { TextField("alone", text: .constant("")).disabled(false) }
                LabeledContent("Password") { SecureField("secret", text: .constant("")) }
                LabeledContent("Year") { TextField("own", text: .constant("")).frame(width: 60) }
                LabeledContent("Path") { HStack { TextField("inside", text: .constant("")); Text("...") } }
                TextField("no label", text: .constant(""))
            }
        }
        func widths<V: View>(_ view: V) -> [String: Double?] {
            let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
            reconciler.mount(view)
            defer { reconciler.unmount() }
            let fields = backend.widgets.values.map(\.descriptor).filter { $0.kind == .textField || $0.kind == .secureField }
            return Dictionary(uniqueKeysWithValues: fields.map { ($0.properties.placeholder ?? "", $0.properties.frame?.maxWidth ?? $0.properties.frame?.width) })
        }
        let usual = _LabeledFields.width
        defer { _LabeledFields.width = usual }
        _LabeledFields.width = 200
        #expect(widths(Form { Fields() }) == ["alone": 200, "secret": 200, "own": 60, "inside": nil, "no label": nil])
        #expect(widths(VStack { Fields() }) == ["alone": nil, "secret": nil, "own": 60, "inside": nil, "no label": nil])
        _LabeledFields.width = nil
        #expect(widths(Form { Fields() }) == ["alone": nil, "secret": nil, "own": 60, "inside": nil, "no label": nil])
    }

    @Test("A field with a prompt keeps its title: for assistive technologies, and before it as a row of a grouped form")
    func titlesOfFieldsWithPrompts() throws {
        struct Fields: View {
            @State private var hidden = false
            var body: some View {
                Section("Names") {
                    TextField("First", text: .constant("Ada"), prompt: Text("your first name")).disabled(true)
                        .listRowBackground(Color.red).listRowInsets(EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
                    SecureField("Code", text: .constant(""), prompt: Text("six letters"))
                }
                TextField("Mail", text: .constant(""), prompt: Text("you@example.com")).accessibilityLabel("Your mail")
                HStack { TextField("Inside", text: .constant(""), prompt: Text("in a row")) }
                TextField("City", text: .constant(""), prompt: Text("where")).labelsHidden()
                TextField("Plain", text: .constant(""))
                TextField("", text: .constant(""), prompt: Text("untitled"))
                TextField("Later", text: .constant(""), prompt: Text("when")).labelsVisibility(hidden ? .hidden : .visible)
                LabeledContent("Year") { TextField("Number", text: .constant(""), prompt: Text("2000")) }
                Button("Hide") { hidden.toggle() }
            }
        }
        func shown(_ backend: MockBackend) -> (texts: Set<String>, names: [String: String?]) {
            let widgets = backend.widgets.values.map(\.descriptor)
            let fields = widgets.filter { $0.kind == .textField || $0.kind == .secureField }.map(\.properties)
            return (Set(widgets.filter { $0.kind == .text }.compactMap(\.properties.text)),
                    Dictionary(uniqueKeysWithValues: fields.map { ($0.placeholder ?? "", $0.accessibilityLabel) }))
        }
        let names = [
            "your first name": "First", "six letters": "Code", "you@example.com": "Your mail", "in a row": "Inside",
            "where": "City", "Plain": nil, "untitled": nil, "when": "Later", "2000": "Number",
        ]
        let usual = _LabeledFields.width
        defer { _LabeledFields.width = usual }
        for width in [nil, 200.0] {
            _LabeledFields.width = width
            let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
            reconciler.mount(Form { Fields() })
            #expect(shown(backend).names == names)
            #expect(shown(backend).texts == (width == nil ? ["Year"] : ["First", "Code", "Mail", "Later", "Year"]))
            let first = try #require(backend.widgets.values.first { $0.descriptor.properties.placeholder == "your first name" })
            #expect(first.descriptor.properties.isDisabled == true && first.descriptor.properties.text == "Ada")
            #expect(first.descriptor.properties.frame?.maxWidth == width)
            // What is about the row is on the row.
            let section = try #require(backend.widgets.values.first { $0.descriptor.kind == .section })
            let row = try #require(section.children.first.flatMap { backend.widgets[$0] }).descriptor
            #expect(row.kind == (width == nil ? .textField : .hStack))
            #expect(row.properties.listRowBackground != nil && row.properties.listRowInsets?.trailing == 4)
            #expect(width == nil || (first.descriptor.properties.listRowBackground == nil && first.descriptor.properties.listRowInsets == nil))
            let hide = try #require(backend.widgets.first { $0.value.descriptor.kind == .button }?.key)
            backend.tap(hide)
            #expect(shown(backend).names == names && !shown(backend).texts.contains("Later"))
            backend.tap(hide)
            #expect(shown(backend).names == names && shown(backend).texts.contains("Later") == (width != nil))
            // A field without a title is as it was, and so are all in a form that hides labels.
            let untitled = try #require(backend.widgets.values.first { $0.descriptor.properties.placeholder == "untitled" })
            #expect(untitled.descriptor.properties.frame?.maxWidth == nil)
            reconciler.unmount()
            let other = MockBackend(autoFlush: true), hiding = Reconciler(backend: other)
            hiding.mount(Form { Fields() }.labelsHidden())
            #expect(shown(other).names == names && shown(other).texts == (width == nil ? ["Year"] : ["Later", "Year"]))
            hiding.unmount()
        }
        _LabeledFields.width = 200
        let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
        reconciler.mount(VStack { Fields() })
        #expect(shown(backend).names == names)
        #expect(shown(backend).texts == ["Names", "Year"]) // the section's heading is a text there
        reconciler.unmount()
    }

    @Test("Pickers in a grouped form can have their titles at the start of the row, and keep them as names")
    func titlesOfPickers() throws {
        struct Rows: View {
            var body: some View {
                Picker("Units", selection: .constant(1)) { Text("Metric").tag(1) }
                Picker("Inline", selection: .constant(1)) { Text("One").tag(1) }.pickerStyle(.inline)
                Picker("Hidden", selection: .constant(1)) { Text("Two").tag(1) }.labelsHidden()
                HStack { Picker("Inside", selection: .constant(1)) { Text("Three").tag(1) } }
                DatePicker("Day", selection: .constant(Date(timeIntervalSince1970: 0)))
                DatePicker("Month", selection: .constant(Date(timeIntervalSince1970: 0))).datePickerStyle(.graphical)
                Stepper("Count", value: .constant(1), in: 0...5)
            }
        }
        func texts(_ root: some View) -> Set<String> {
            let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
            reconciler.mount(root)
            defer { reconciler.unmount() }
            return Set(backend.widgets.values.map(\.descriptor).filter { $0.kind == .text }.compactMap(\.properties.text))
        }
        let usual = _LabeledFields.areTitlesBeforeControls
        defer { _LabeledFields.areTitlesBeforeControls = usual }
        _LabeledFields.areTitlesBeforeControls = false
        #expect(texts(Form { Rows() }).isDisjoint(with: ["Units", "Day", "Count"]))
        _LabeledFields.areTitlesBeforeControls = true
        #expect(texts(Form { Rows() }).intersection(["Units", "Inline", "Hidden", "Inside", "Day", "Month", "Count"]) == ["Units", "Day", "Count"])
        #expect(texts(VStack { Rows() }).isDisjoint(with: ["Units", "Day", "Count"]))
        let backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
        reconciler.mount(Form { Rows() })
        let units = try #require(backend.widgets.values.first { $0.descriptor.kind == .picker && $0.descriptor.properties.title == "Units" })
        #expect(units.descriptor.properties.labelsHidden == true && units.descriptor.properties.accessibilityLabel == "Units")
        reconciler.unmount()
    }
}
