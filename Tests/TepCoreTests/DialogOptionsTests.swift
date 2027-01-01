import Foundation
import Testing
@testable import TepCore
@testable import TepWinUI

@Suite("Dialog options") @MainActor
struct DialogOptionsTests {
    private func mounted(_ view: some View, window: TepHostWindow? = nil) -> (MockBackend, Reconciler) {
        let backend = MockBackend(autoFlush: true)
        var environment = EnvironmentValues()
        environment.hostWindow = window
        environment.viewportHeight = 800
        let reconciler = Reconciler(backend: backend, environment: environment)
        reconciler.mount(view)
        return (backend, reconciler)
    }

    @Test("An alert gets an icon, or a warning sign, and a box to tick that leaves it open")
    func alert() throws {
        var isSuppressed = false, isShown = true
        let suppressed = Binding(get: { isSuppressed }, set: { isSuppressed = $0 })
        let shown = Binding(get: { isShown }, set: { isShown = $0 })
        let (backend, reconciler) = mounted(
            Text("x").alert("Delete?", isPresented: shown) { Button("Delete") {} }
                .dialogSeverity(.critical).dialogSuppressionToggle("Never ask", isSuppressed: suppressed))
        try withExtendedLifetime(reconciler) {
            #expect(backend.findFirst(kind: .alert)?.descriptor.properties.systemImage == "exclamationmark.triangle.fill")
            let toggle = try #require(backend.findFirst(kind: .toggle))
            #expect(toggle.descriptor.properties.title == "Never ask")
            backend.setToggle(toggle.handle, isOn: true)
            #expect(isSuppressed && isShown)
        }
        let (other, second) = mounted(Text("x").alert("A", isPresented: .constant(true)) {}.dialogSeverity(.critical).dialogIcon(Image(systemName: "trash")))
        withExtendedLifetime(second) { #expect(other.findFirst(kind: .alert)?.descriptor.properties.systemImage == "trash") }
    }

    #if !os(Linux)
    @Test("A picture is a dialog's icon where symbols are, and stands beside what else it has")
    func picture() throws {
        for isAlert in [true, false] {
            let page = Text("x"), icon = TepCore.Image(uiImage: UIImage(data: FocusAndCommandsTests.png)!)
            let (backend, reconciler) = isAlert
                ? mounted(page.alert("A", isPresented: .constant(true)) { Button("B") {} }.dialogIcon(icon))
                : mounted(page.confirmationDialog("A", isPresented: .constant(true)) { Button("B") {} }.dialogIcon(icon))
            try withExtendedLifetime(reconciler) {
                let dialog = try #require(backend.findFirst(kind: isAlert ? .alert : .confirmationDialog))
                let picture = try #require(backend.findFirst(kind: .image))
                #expect(dialog.children.contains(picture.handle) && dialog.descriptor.properties.systemImage == nil)
                #expect(backend.findFirst(kind: .toggle) == nil)
            }
        }
    }
    #endif

    private struct Tall: CustomPresentationDetent {
        static func height(in context: Context) -> CGFloat? { context.maxDetentValue / 4 }
    }
    private struct Never: CustomPresentationDetent {
        static func height(in context: Context) -> CGFloat? { nil }
    }
    private struct Wide: PresentationSizing {
        func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize {
            ProposedViewSize(width: root.sizeThatFits(.unspecified).width * 2, height: nil)
        }
    }

    @Test("Sheets have heights and sizes that an app computes")
    func sheets() throws {
        let (backend, reconciler) = mounted(Text("content").presentationDetents([.custom(Tall.self), .custom(Never.self), .large]).presentationSizing(Wide()))
        try withExtendedLifetime(reconciler) {
            let properties = try #require(backend.findFirst(kind: .text)).descriptor.properties
            #expect(properties.presentationDetents == [.height(200), .large])
            #expect(properties.presentationSizing == PresentationSize(width: 1040, height: nil))
        }
        #expect(PagePresentationSizing.page.fitted(horizontal: false, vertical: true).resolved == PresentationSize(width: 840, height: nil))
    }

    @Test("A window asks before it closes, and closes with a button that isn't for cancelling")
    func closing() throws {
        let window = TepHostWindow(setTitle: { _ in }, present: {})
        defer { window.didClose() }
        var hasClosed = false, hasSaved = false
        func root(_ asks: Bool) -> some View {
            Text("x").dismissalConfirmationDialog(Text(verbatim: "Save?"), shouldPresent: asks) {
                Button("Save") { hasSaved = true }
                Button("Stay", role: .cancel) {}
            }
        }
        let (backend, reconciler) = mounted(root(true), window: window)
        func press(_ title: String) throws {
            reconciler.flushIfNeeded()
            #expect(backend.findFirst(kind: .confirmationDialog)?.descriptor.properties.isPresented == true)
            backend.tap(try #require(backend.findWidgets { $0.descriptor.kind == .button && $0.descriptor.properties.title == title }.first).handle)
            reconciler.flushIfNeeded()
        }
        #expect(!window.canClose { hasClosed = true })
        try press("Stay")
        #expect(!hasClosed && !hasSaved)
        #expect(!window.canClose { hasClosed = true })
        try press("Save")
        #expect(hasClosed && hasSaved)
        let quiet = TepHostWindow(setTitle: { _ in }, present: {})
        defer { quiet.didClose() }
        let (_, second) = mounted(root(false), window: quiet)
        withExtendedLifetime(second) { #expect(quiet.canClose {}) }
    }

    @Test("A sheet asks before user dismissal, keeps open on cancel, and closes on confirm")
    func sheetClosing() throws {
        let window = TepHostWindow(setTitle: { _ in }, present: {})
        defer { window.didClose() }
        var isPresented = true, asks = true, discarded = false, dismissedCount = 0
        let shown = Binding(get: { isPresented }, set: { isPresented = $0 })
        let discard = { @MainActor in discarded = true }
        let (backend, reconciler) = mounted(
            Text("Base").sheet(isPresented: shown, onDismiss: { dismissedCount += 1 }) {
                Text("Draft").dismissalConfirmationDialog(Text(verbatim: "Discard draft?"), shouldPresent: asks) {
                    Button("Discard", role: .destructive, action: discard)
                    Button("Keep Editing", role: .cancel) {}
                }
            },
            window: window
        )
        try withExtendedLifetime(reconciler) {
            reconciler.flushIfNeeded()
            let sheet = try #require(backend.findFirst(kind: .sheet))
            #expect(sheet.descriptor.properties.isPresented == true)
            #expect(sheet.descriptor.properties.confirmsDismissal == true)
            let android = try wired(sheet.descriptor)
            #expect(android.confirmsDismissal == true && WinUIWidgetPayload(descriptor: sheet.descriptor).confirmsDismissal == true)
            // The guard belongs to the sheet, not the outer window.
            #expect(window.canClose {})

            // Native user dismissal asks instead of closing the sheet.
            backend.tap(sheet.handle)
            reconciler.flushIfNeeded()
            #expect(isPresented)
            #expect(backend.findFirst(kind: .confirmationDialog)?.descriptor.properties.isPresented == true)

            // Cancelling leaves the sheet open.
            let keepBtn = try #require(backend.findWidgets { $0.descriptor.kind == .button && $0.descriptor.properties.title == "Keep Editing" }.first)
            backend.tap(keepBtn.handle)
            reconciler.flushIfNeeded()
            #expect(isPresented && !discarded && dismissedCount == 0)

            // Attempting to dismiss again and confirming runs the action and closes the sheet.
            backend.tap(sheet.handle)
            reconciler.flushIfNeeded()
            let discardBtn = try #require(backend.findWidgets { $0.descriptor.kind == .button && $0.descriptor.properties.title == "Discard" }.first)
            backend.tap(discardBtn.handle)
            reconciler.flushIfNeeded()
            #expect(!isPresented && discarded && dismissedCount == 1)
        }

        // With shouldPresent == false, user dismissal closes the sheet immediately.
        struct DraftItem: Identifiable { let id: Int }
        var item: DraftItem? = DraftItem(id: 1)
        let itemBinding = Binding(get: { item }, set: { item = $0 })
        let (backend2, reconciler2) = mounted(
            Text("Base").sheet(item: itemBinding) { _ in
                Text("Clean").dismissalConfirmationDialog(Text(verbatim: "Discard?"), shouldPresent: false) {
                    Button("Discard") {}
                }
            },
            window: window
        )
        try withExtendedLifetime(reconciler2) {
            reconciler2.flushIfNeeded()
            let sheet = try #require(backend2.findFirst(kind: .sheet))
            #expect(sheet.descriptor.properties.confirmsDismissal != true)
            backend2.tap(sheet.handle)
            reconciler2.flushIfNeeded()
            #expect(item == nil)
        }
    }

    @Test("On Windows the host asks a window's session, and is told when it can close after all")
    func closingOnWindows() throws {
        let registry = TepWinUISessionRegistry.shared
        func commands() -> [String] {
            var found: [String] = []
            while let command = registry.popWindowCommandJSON() { found.append(command) }
            return found
        }
        let id = registry.createSession {
            Text("x").dismissalConfirmationDialog(Text(verbatim: "Save?"), shouldPresent: true) { Button("Save") {} }
        }
        let quiet = registry.createSession { Text("x") }
        defer { registry.destroySession(id: quiet) }
        let windows = TepHostWindow.open.count
        _ = commands()
        #expect(registry.canClose(sessionID: quiet))
        #expect(!registry.canClose(sessionID: id))
        let shown = try #require(registry.drainBatchJSON(sessionID: id))
        #expect(shown.contains("Save?"))
        #expect(!commands().contains { $0.contains("\"close\"") })
        let mutations = try #require((JSONSerialization.jsonObject(with: Data(shown.utf8)) as? [String: Any])?["mutations"] as? [[String: Any]])
        let button = try #require(mutations.first { ($0["widget"] as? [String: Any])?["kind"] as? String == "button" }?["handle"] as? Int)
        _ = registry.dispatchEventJSON(sessionID: id, eventJSON: #"{"type":"click","handle":\#(button)}"#)
        #expect(commands().contains { $0.contains("\"close\"") && $0.contains("\"sessionID\":\(id)") })
        registry.destroySession(id: id)
        #expect(TepHostWindow.open.count == windows - 1)
        #expect(registry.canClose(sessionID: id)) // one that is gone doesn't hold its window
    }

    private final class Folders: FileDialogHandler {
        var folder: URL?
        var asked: FileDialogRequest?
        var movesIntoFolders = true
        func present(_ request: FileDialogRequest, completion: @escaping @MainActor (Result<[URL], any Error>) -> Void) {
            asked = request
            completion(folder.map { .success([request.mode == .save ? $0.appendingPathComponent(request.defaultFilename ?? "") : $0]) } ?? .failure(FileDialogError.cancelled))
        }
    }

    @Test("Files are moved into the folder that is chosen, or one by one", arguments: [true, false])
    func mover(intoFolder: Bool) throws {
        let place = FileManager.default.temporaryDirectory.appendingPathComponent("tep-mover-\(UUID().uuidString)")
        let target = place.appendingPathComponent("target")
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: place) }
        let files = ["a.txt", "b.txt"].map { place.appendingPathComponent($0) }
        for file in files { try Data(file.lastPathComponent.utf8).write(to: file) }
        let handler = Folders()
        handler.movesIntoFolders = intoFolder
        func ask() -> (moved: [URL]?, cancelled: Bool) {
            var moved: [URL]?, cancelled = false
            var environment = EnvironmentValues()
            environment.fileDialogHandler = handler
            let reconciler = Reconciler(backend: MockBackend(autoFlush: true), environment: environment)
            reconciler.mount(Text("x").fileMover(isPresented: .constant(true), files: files, onCompletion: { moved = try? $0.get() }, onCancellation: { cancelled = true })
                .fileDialogDefaultDirectory(place).fileDialogCustomizationID("m"))
            reconciler.unmount()
            return (moved, cancelled)
        }
        #expect(ask() == (nil, true))
        #expect(FileManager.default.fileExists(atPath: files[0].path))
        handler.folder = target
        #expect(ask().moved?.map(\.lastPathComponent) == ["a.txt", "b.txt"])
        #expect(try FileManager.default.contentsOfDirectory(atPath: target.path).sorted() == ["a.txt", "b.txt"])
        #expect(!FileManager.default.fileExists(atPath: files[1].path))
        #expect(!intoFolder || (handler.asked?.directory == place && handler.asked?.customizationID == "m"))
    }

    private struct Note: FileDocument {
        static let readableContentTypes = [UTType.plainText]
        let name: String?, text: String
        init(_ name: String?, _ text: String) { (self.name, self.text) = (name, text) }
        init(configuration: ReadConfiguration) throws { self.init(nil, "") }
        func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
            let file = FileWrapper(regularFileWithContents: Data(text.utf8))
            if let name { file.preferredFilename = name }
            return file
        }
    }

    @Test("Several documents are saved in the folder that is chosen, and never over a file", arguments: [true, false])
    func exporter(intoFolder: Bool) async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("tep-exporter-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        if intoFolder { try Data("old".utf8).write(to: folder.appendingPathComponent("a.txt")) }
        let handler = Folders()
        handler.movesIntoFolders = intoFolder
        func ask() async throws -> (saved: [URL]?, cancelled: Bool) {
            var saved: [URL]?, cancelled = false, isDone = false
            var environment = EnvironmentValues()
            environment.fileDialogHandler = handler
            let reconciler = Reconciler(backend: MockBackend(autoFlush: true), environment: environment)
            reconciler.mount(Text("x").fileExporter(
                isPresented: .constant(true), documents: [Note("a.txt", "one"), Note("../b", "two"), Note(nil, "three")], contentTypes: [.plainText],
                onCompletion: { (saved, isDone) = (try? $0.get(), true) }, onCancellation: { (cancelled, isDone) = (true, true) }))
            for _ in 0..<200 where !isDone { try await Task.sleep(for: .milliseconds(5)) }
            reconciler.unmount()
            return (saved, cancelled)
        }
        let first = try await ask()
        #expect(first.saved == nil && first.cancelled)
        handler.folder = folder
        guard intoFolder else {
            #expect(try await ask().saved?.count == 3)
            return
        }
        #expect(try await ask().saved?.map(\.lastPathComponent) == ["a 2.txt", "b.txt", "Untitled.txt"])
        #expect(try String(contentsOf: folder.appendingPathComponent("a.txt"), encoding: .utf8) == "old")
        #expect(try String(contentsOf: folder.appendingPathComponent("b.txt"), encoding: .utf8) == "two")
    }

    @Test("An action sheet is a confirmation dialog")
    func actionSheet() throws {
        var pressed = 0
        let (backend, reconciler) = mounted(Text("x").actionSheet(isPresented: .constant(true)) {
            ActionSheet(title: Text("Pick"), message: Text("one"), buttons: [.default(Text("First")) { pressed += 1 }, .cancel()])
        })
        try withExtendedLifetime(reconciler) {
            #expect(backend.findFirst(kind: .confirmationDialog)?.descriptor.properties.alertTitle == "Pick")
            let buttons = backend.findWidgets { $0.descriptor.kind == .button }
            #expect(buttons.count == 2 && buttons.contains { $0.descriptor.properties.buttonRole == "cancel" })
            backend.tap(try #require(buttons.first { $0.descriptor.properties.buttonRole == nil }).handle)
            #expect(pressed == 1)
        }
    }
}
