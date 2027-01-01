import Foundation
import Testing
@testable import TepCore
#if canImport(UniformTypeIdentifiers)
import UniformTypeIdentifiers
#endif

private struct Letter: FileDocument {
    static let readableContentTypes: [UTType] = [.plainText]
    var text = "New"
    init() {}
    init(configuration: ReadConfiguration) throws {
        text = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self)
        if text == "broken" { throw CocoaError(.fileReadCorruptFile) }
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: Data(text.utf8)) }
}

/// Knows where files came from, and can be forbidden to write there.
@MainActor
private final class Places: FileDialogHandler {
    var origins: [String: String] = [:]
    var canWrite = true
    var answer: URL?
    var saves = 0
    func present(_ request: FileDialogRequest) -> Result<URL, any Error> {
        if request.mode == .save { saves += 1 }
        return answer.map { .success($0) } ?? .failure(FileDialogError.cancelled)
    }
    func write(_ data: Data, to url: URL, completion: @escaping @MainActor (Result<Void, any Error>) -> Void) {
        completion(Result { if canWrite || url == answer { try data.write(to: url) } else { throw CocoaError(.fileWriteNoPermission) } })
    }
    func _origin(of url: URL) -> String? { origins[url.path] }
    func _setOrigin(_ origin: String, of url: URL) { origins[url.path] = origin }
}

@Suite("Unsaved documents outlive the end of the app", .serialized, .ownWindows)
@MainActor
final class DocumentDraftTests {
    let folder: URL

    init() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("tepui-drafts-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    deinit { try? FileManager.default.removeItem(at: folder) }

    private var draftFolder: URL { folder.appendingPathComponent("drafts") }
    private var draftCount: Int { ((try? FileManager.default.contentsOfDirectory(atPath: draftFolder.path)) ?? []).count }

    /// One run of the app.
    @MainActor private final class Run {
        let backend = MockBackend(), dialogs = Places()
        let reconciler: Reconciler

        init(_ drafts: _DocumentDrafts, showing scene: _SceneToShow? = nil, window: TepHostWindow? = nil, values: InMemoryPreferencesStore = .init()) {
            var environment = EnvironmentValues()
            environment.sceneStorageStore = values
            environment._sceneToShow = scene
            environment.hostWindow = window
            environment.fileDialogHandler = dialogs
            environment._documentDrafts = drafts
            reconciler = Reconciler(backend: backend, environment: environment)
            if window == nil { reconciler.mount(Self.letters.makeRootView()) } else { reconciler.mount(AppSceneView(Letters())) }
            backend.drainFlushes()
        }

        struct Letters: App { var body: some Scene { letters } }

        static var letters: DocumentGroup<Letter, some View> {
            DocumentGroup(newDocument: Letter()) { file in
                VStack {
                    Text("\(file.fileURL?.lastPathComponent ?? "none"): \(file.document.text)")
                    Button("Write") { file.$document.wrappedValue.text += "!" }
                }
            }
        }

        func write() throws {
            backend.tap(try #require(backend.widgets.first { $0.value.descriptor.properties.title == "Write" }?.key))
            backend.drainFlushes()
        }
        func press(_ title: String) {
            guard let button = backend.widgets.first(where: { $0.value.descriptor.properties.title == title })?.key else {
                Issue.record("no \(title)")
                return
            }
            backend.tap(button)
            backend.drainFlushes()
        }
        func phase(_ phase: ScenePhase) { reconciler.setScenePhase(phase); backend.drainFlushes() }
        func command(_ command: KeyPath<TepDocumentCommandBridge, (@MainActor () -> Void)?>) {
            TepDocumentCommandBridge.shared[keyPath: command]?()
            backend.drainFlushes()
        }
        func shows(_ text: String) -> Bool { backend.widgets.values.contains { $0.descriptor.properties.text == text } }
        func end() { reconciler.unmount() }
    }

    @Test("A new document with changes is there again, still unsaved")
    func unsaved() throws {
        let first = Run(_DocumentDrafts(folder: draftFolder))
        first.phase(.background)
        #expect(draftCount == 0, "nothing was changed")
        first.phase(.active)
        try first.write()
        first.phase(.background)
        #expect(draftCount == 1)
        first.end()

        let second = Run(_DocumentDrafts(folder: draftFolder))
        #expect(second.shows("none: New!"))
        second.phase(.background)
        #expect(draftCount == 1, "it still isn't saved")
        second.phase(.active)
        second.dialogs.answer = folder.appendingPathComponent("a.txt")
        second.command(\.onSave)
        #expect(draftCount == 0)
        second.end()
        let third = Run(_DocumentDrafts(folder: draftFolder))
        #expect(third.shows("none: New"))
        third.end()
    }

    @Test("Each window of an app on Android has a document, and gets it back after the app was ended")
    func windows() async throws {
        let manager = TepPlatformWindowManager.shared
        var asked: [_SceneToShow] = []
        manager.onOpenScene = { id, value, _ in asked.append(_SceneToShow(id: id, value: value)); return true }
        defer { manager.reset() }
        func window() -> TepHostWindow { TepHostWindow(setTitle: { _ in }, present: {}) }
        let file = folder.appendingPathComponent("c.txt"), plain = folder.appendingPathComponent("d.txt")
        for file in [file, plain] { try Data("Hello".utf8).write(to: file) }
        let values = (0..<4).map { _ in InMemoryPreferencesStore() }

        var drafts = _DocumentDrafts(folder: draftFolder)
        let first = Run(drafts, window: window(), values: values[0])
        try first.write()
        func open(_ url: URL, _ store: InMemoryPreferencesStore) throws -> Run {
            first.dialogs.answer = url
            first.press("Open...")
            return Run(drafts, showing: asked.last, window: window(), values: store)
        }
        let second = try open(file, values[1]), third = try open(plain, values[2])
        #expect(second.shows("c.txt: Hello") && third.shows("d.txt: Hello") && first.shows("none: New!"))
        first.press("New")
        let fourth = Run(drafts, showing: asked.last, window: window(), values: values[3])
        #expect(asked.count == 3 && fourth.shows("none: New"))
        first.press("Open...")
        #expect(asked.count == 3, "it is open already")
        try second.write()
        for run in [first, second, third, fourth] { run.phase(.background); run.end() }
        #expect(draftCount == 2)

        // Android shows the windows again in any order, and opens none by itself.
        drafts = _DocumentDrafts(folder: draftFolder)
        let scenes = [nil] + asked
        let texts = ["none: New!", "c.txt: Hello!", "d.txt: Hello", "none: New"]
        var runs: [Run] = []
        for index in [3, 0, 2, 1] {
            runs.append(Run(drafts, showing: scenes[index], window: window(), values: values[index]))
            #expect(runs.last?.shows(texts[index]) == true, "window \(index)")
        }
        for _ in 0..<20 { await Task.yield() }
        #expect(asked.count == 3)
        for run in runs { run.phase(.background); run.end() }

        // Without the windows, the app opens one for each document that has changes.
        drafts = _DocumentDrafts(folder: draftFolder)
        let fresh = Run(drafts, window: window())
        for _ in 0..<200 where asked.count < 4 { await Task.yield() }
        #expect(asked.count == 4)
        let other = Run(drafts, showing: asked.last, window: window())
        #expect(Set([fresh, other].flatMap { run in texts.prefix(2).filter { run.shows($0) } }).count == 2)
        for window in TepHostWindow.open { window.didClose() }
        fresh.end()
        other.end()
    }

    @Test("A document from a file keeps its place")
    func place() throws {
        let file = folder.appendingPathComponent("b.txt")
        try Data("Hello".utf8).write(to: file)
        let first = Run(_DocumentDrafts(folder: draftFolder))
        (first.dialogs.answer, first.dialogs.origins[file.path]) = (file, "content://b")
        first.command(\.onOpen)
        try first.write()
        first.phase(.background)
        first.end()

        let second = Run(_DocumentDrafts(folder: draftFolder))
        #expect(second.shows("b.txt: Hello!") && second.dialogs.origins[file.path] == "content://b")
        second.command(\.onSave)
        #expect(try Data(contentsOf: file) == Data("Hello!".utf8))
        #expect(second.dialogs.saves == 0 && draftCount == 0)
        second.end()
    }

    @Test("Changes are kept as soon as the window isn't in front any more")
    func keptEarly() throws {
        let first = Run(_DocumentDrafts(folder: draftFolder))
        first.phase(.active)
        try first.write()
        #expect(draftCount == 0)
        first.phase(.inactive)
        #expect(draftCount > 0)
        first.end()
        let second = Run(_DocumentDrafts(folder: draftFolder))
        #expect(second.shows("none: New!"))
        second.end()
    }

    @Test("Where apps aren't ended in the background, the host says when to keep the changes, and drops them if they aren't wanted")
    func endOfSession() throws {
        var watched = 0
        let drafts = _DocumentDrafts(folder: draftFolder, keepsInBackground: false)
        drafts.onFirstWindow = { watched += 1 }
        let first = Run(drafts)
        #expect(watched == 1)
        try first.write()
        first.phase(.background)
        #expect(draftCount == 0)
        drafts.keepAll()
        #expect(draftCount == 1)
        first.end()
        drafts.keepAll()
        #expect(draftCount == 1, "a window that is gone has nothing to keep")

        let second = Run(_DocumentDrafts(folder: draftFolder, keepsInBackground: false))
        #expect(second.shows("none: New!"))
        let closes = TepHostWindow.shared.canClose(orLater: {})
        #expect(!closes)
        second.backend.drainFlushes()
        second.backend.tap(try #require(second.backend.widgets.first { $0.value.descriptor.properties.title == "Don't Save" }?.key))
        second.backend.drainFlushes()
        #expect(draftCount == 0)
        second.end()
    }

    @Test("It asks for another place if the first can't be written any more")
    func lostPlace() throws {
        let file = folder.appendingPathComponent("c.txt"), other = folder.appendingPathComponent("d.txt")
        try Data("Hello".utf8).write(to: file)
        let first = Run(_DocumentDrafts(folder: draftFolder))
        first.dialogs.answer = file
        first.command(\.onOpen)
        try first.write()
        first.phase(.background)
        first.end()
        let second = Run(_DocumentDrafts(folder: draftFolder))
        (second.dialogs.canWrite, second.dialogs.answer) = (false, other)
        second.command(\.onSave)
        #expect(second.dialogs.saves == 1 && draftCount == 0)
        #expect(try Data(contentsOf: other) == Data("Hello!".utf8))
        second.end()
    }

    @Test("Each window has its own draft, and one that can't be read goes")
    func several() throws {
        let drafts = _DocumentDrafts(folder: draftFolder)
        let details = _DocumentDrafts.Details(name: "x.txt", type: UTType.plainText.identifier, place: .init())
        let mine = drafts.newID()
        try drafts.keep(Data("mine".utf8), details, as: mine)
        #expect(drafts.take() == nil, "a window has it")
        drafts.release(mine)
        #expect(drafts.take()?.id == mine && drafts.take() == nil)
        try drafts.keep(Data("broken".utf8), details, as: mine)
        let run = Run(_DocumentDrafts(folder: draftFolder))
        #expect(run.shows("none: New") && draftCount == 0)
        run.end()
    }
}
