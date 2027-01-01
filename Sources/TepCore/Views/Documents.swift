import Foundation
#if (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)) && canImport(UniformTypeIdentifiers)
import UniformTypeIdentifiers
#else
@_exported import TepUniformTypeIdentifiers
#endif

/// Whether what a closure is told comes at once, while its caller still runs.
@MainActor
private final class _Moment {
    var isNow: Bool
    init(isNow: Bool = true) { self.isNow = isNow }
}

/// A document kept as an object, for `DocumentGroup` and `.fileExporter`.
@preconcurrency
public protocol ReferenceFileDocument: ObservableObject, Sendable {
    associatedtype Snapshot
    typealias ReadConfiguration = FileDocumentReadConfiguration
    typealias WriteConfiguration = FileDocumentWriteConfiguration

    static var readableContentTypes: [UTType] { get }
    static var writableContentTypes: [UTType] { get }
    init(configuration: ReadConfiguration) throws
    func snapshot(contentType: UTType) throws -> Snapshot
    func fileWrapper(snapshot: Snapshot, configuration: WriteConfiguration) throws -> FileWrapper
}

public extension ReferenceFileDocument {
    static var writableContentTypes: [UTType] { readableContentTypes }
}

@MainActor
public struct FileDocumentConfiguration<Document> {
    @Binding public var document: Document
    public let fileURL: URL?
    public let isEditable: Bool

    public init(document: Binding<Document>, fileURL: URL? = nil, isEditable: Bool = true) {
        self._document = document
        self.fileURL = fileURL
        self.isEditable = isEditable
    }
}

@MainActor
public struct ReferenceFileDocumentConfiguration<Document: ReferenceFileDocument> {
    @ObservedObject public var document: Document
    public let fileURL: URL?
    public let isEditable: Bool
}

/// A window that edits one document, with New, Open, Save and Save As commands.
public struct DocumentGroup<Document, Content: View>: Scene {
    public typealias Body = Never
    public var body: Never { fatalError("DocumentGroup is a primitive scene") }

    public let id: String
    public let title: String
    private let isEditable: Bool
    private let canCreate: Bool
    private let makeRoot: @MainActor () -> AnyView
    /// For a window beside the first one.
    private let makeAnother: @MainActor () -> AnyView

    nonisolated public init(
        newDocument: @autoclosure @escaping @Sendable () -> Document,
        @ViewBuilder editor: @escaping @MainActor (FileDocumentConfiguration<Document>) -> Content
    ) where Document: FileDocument {
        self.init(kind: "group", access: .values(newDocument), editor: Self.valueEditor(editor, isEditable: true))
    }

    @_disfavoredOverload
    nonisolated public init(
        newDocument: @escaping @Sendable () -> Document,
        @ViewBuilder editor: @escaping @MainActor (FileDocumentConfiguration<Document>) -> Content
    ) where Document: FileDocument {
        self.init(kind: "group", access: .values(newDocument), editor: Self.valueEditor(editor, isEditable: true))
    }

    nonisolated public init(
        viewing documentType: Document.Type,
        @ViewBuilder viewer: @escaping @MainActor (FileDocumentConfiguration<Document>) -> Content
    ) where Document: FileDocument {
        self.init(kind: "viewer", access: .values(nil), editor: Self.valueEditor(viewer, isEditable: false))
    }

    nonisolated public init(
        newDocument: @escaping @Sendable () -> Document,
        @ViewBuilder editor: @escaping @MainActor (ReferenceFileDocumentConfiguration<Document>) -> Content
    ) where Document: ReferenceFileDocument {
        self.init(kind: "group", access: .objects(newDocument), editor: Self.objectEditor(editor, isEditable: true))
    }

    nonisolated public init(
        viewing documentType: Document.Type,
        @ViewBuilder viewer: @escaping @MainActor (ReferenceFileDocumentConfiguration<Document>) -> Content
    ) where Document: ReferenceFileDocument {
        self.init(kind: "viewer", access: .objects(nil), editor: Self.objectEditor(viewer, isEditable: false))
    }

    #if compiler(>=6.4)
    /// `makeDocument` may take its time, and ask the person something. A `CancellationError` leaves the window without a document.
    @available(macOS 27, iOS 27, tvOS 27, watchOS 27, visionOS 27, *)
    nonisolated public init(
        allowCreating: Bool = true, @ViewBuilder editor: @escaping @MainActor (_ document: Document) -> Content,
        makeDocument: @escaping @MainActor (
            _ configuration: URLDocumentConfiguration, _ context: DocumentCreationContext
        ) async throws -> Document
    ) where Document: Observable & TepCore.Document, Document.Reader.Source == URL, Document.Writer.Destination == URL {
        self.init(kind: "group", access: .editing(allowCreating: allowCreating, makeDocument)) { document, _ in
            AnyView(editor(document.wrappedValue))
        }
    }

    @available(macOS 27, iOS 27, tvOS 27, watchOS 27, visionOS 27, *)
    nonisolated public init(
        @ViewBuilder viewer: @escaping @MainActor (_ document: Document) -> Content,
        makeReadableDocument: @escaping @MainActor (
            _ configuration: URLDocumentConfiguration, _ context: DocumentCreationContext
        ) async throws -> Document
    ) where Document: Observable & ReadableDocument, Document.Reader.Source == URL {
        self.init(kind: "viewer", access: .making(makeReadableDocument)) { document, _ in AnyView(viewer(document.wrappedValue)) }
    }
    #endif

    nonisolated private init(
        kind: String, access: _DocumentAccess<Document>,
        editor: @escaping @MainActor (Binding<Document>, URL?) -> AnyView
    ) {
        id = "document-\(kind)-\(String(describing: Document.self))"
        title = String(describing: Document.self)
        isEditable = kind == "group"
        canCreate = access.make != nil
        let scene = _AuxiliarySceneRegistration.unnamed + id
        let make: @MainActor @Sendable (Bool) -> AnyView = { [isEditable] in
            AnyView(_DocumentGroupHostView(isFirst: $0, scene: scene, isEditable: isEditable, access: access, editor: editor))
        }
        makeRoot = { make(true) }
        makeAnother = { make(false) }
    }

    nonisolated private static func valueEditor(
        _ editor: @escaping @MainActor (FileDocumentConfiguration<Document>) -> Content, isEditable: Bool
    ) -> @MainActor (Binding<Document>, URL?) -> AnyView where Document: FileDocument {
        { AnyView(editor(FileDocumentConfiguration(document: $0, fileURL: $1, isEditable: isEditable))) }
    }

    nonisolated private static func objectEditor(
        _ editor: @escaping @MainActor (ReferenceFileDocumentConfiguration<Document>) -> Content, isEditable: Bool
    ) -> @MainActor (Binding<Document>, URL?) -> AnyView where Document: ReferenceFileDocument {
        { AnyView(_ObjectDocumentView(document: $0.wrappedValue, fileURL: $1, isEditable: isEditable, editor: editor)) }
    }

    @MainActor
    package func makeRootView() -> AnyView {
        makeRoot()
    }
}

extension DocumentGroup: _SceneContentProvider, _PrimaryWindowScene, _SceneTitleProvider {
    func _extractPrimarySceneView() -> AnyView? {
        makeRoot()
    }

    func _extractPrimarySceneTitle() -> String? {
        title.isEmpty ? nil : title
    }

    func _collectScenes(into collected: inout _CollectedScenes) {
        var menus = [_DocumentMenuItems(items: _DocumentMenuItems.opening(canCreate: canCreate)).asDescriptor(.newItem)]
        if isEditable { menus.append(_DocumentMenuItems(items: _DocumentMenuItems.saving).asDescriptor(.saveItem)) }
        guard TepPlatformWindowManager.shared.onOpenScene != nil else {
            collected.offer(rank: 2, title: title) { makeRoot() }
            collected.primaryCommandMenus += menus
            return
        }
        // Another window has to find the scene.
        let id = _AuxiliarySceneRegistration.unnamed + id
        collected.offer(rank: 2, id: id, title: title) { makeRoot() }
        collected.primaryCommandMenus += menus
        collected.auxiliaryByID[id] = _AuxiliarySceneRegistration(
            id: id, title: title, kind: "windowGroup", defaultWidth: nil, defaultHeight: nil, makeView: makeRoot, menus: menus,
            valueType: _DocumentToShow.self,
            makeViewForValue: { [makeAnother] in ($0.base as? _DocumentToShow)?.take() ?? makeAnother() },
            isUnlisted: true
        )
    }
}

/// Commands for the document of the window that the menu is in.
struct _DocumentMenuItems: View {
    typealias Item = (title: String, key: Character, modifiers: EventModifiers, run: @MainActor (TepDocumentCommandBridge) -> Void)
    let items: [Item]
    @Environment(\.hostWindow) private var hostWindow

    static func opening(canCreate: Bool) -> [Item] {
        var items: [Item] = [("Open...", "o", .command, { $0.onOpen?() })]
        if canCreate { items.insert(("New", "n", .command, { $0.onNew?() }), at: 0) }
        return items
    }

    static var saving: [Item] {
        [("Save", "s", .command, { $0.onSave?() }), ("Save As...", "s", [.command, .shift], { $0.onSaveAs?() })]
    }

    func asDescriptor(_ placement: CommandGroupPlacement) -> _CommandMenuDescriptor {
        _CommandMenuDescriptor(
            title: placement.menuTitle,
            items: items.map {
                MenuCommandItem(title: $0.title, shortcut: KeyboardShortcutDescriptor(key: String($0.key), modifiers: $0.modifiers))
            },
            placement: placement, content: AnyView(self), isStandard: true)
    }

    var body: some View {
        let commands = (hostWindow ?? .shared).documentCommands
        VStack {
            ForEach(items, id: \.title) { item in
                Button(item.title) { item.run(commands) }
                    .keyboardShortcut(KeyEquivalent(item.key), modifiers: item.modifiers)
            }
        }
    }
}

/// Undo and Redo for the window that the menu is in.
struct _UndoMenuItems: View {
    @Environment(\.hostWindow) private var hostWindow

    static var descriptor: _CommandMenuDescriptor {
        let items = [("Undo", EventModifiers.command), ("Redo", [.command, .shift])].map {
            MenuCommandItem(title: $0.0, shortcut: KeyboardShortcutDescriptor(key: "z", modifiers: $0.1))
        }
        return _CommandMenuDescriptor(
            title: CommandGroupPlacement.undoRedo.menuTitle, items: items, placement: .undoRedo, content: AnyView(Self()), isStandard: true)
    }

    var body: some View {
        let undo = (hostWindow ?? .shared).documentCommands.undo
        VStack {
            Button(undo.undoTitle) { undo.manager.undo() }
                .keyboardShortcut("z", modifiers: .command)
                .disabled(!undo.canUndo)
            Button(undo.redoTitle) { undo.manager.redo() }
                .keyboardShortcut("z", modifiers: [.command, .shift])
                .disabled(!undo.canRedo)
        }
    }
}

/// Connects a menu's commands to the document in its window.
@MainActor
final class TepDocumentCommandBridge {
    static var shared: TepDocumentCommandBridge { TepHostWindow.shared.documentCommands }
    var onNew: (@MainActor () -> Void)?
    var onOpen: (@MainActor () -> Void)?
    var onSave: (@MainActor () -> Void)?
    var onSaveAs: (@MainActor () -> Void)?
    let undo = _DocumentUndo()

    func reset() {
        (onNew, onOpen, onSave, onSaveAs) = (nil, nil, nil, nil)
        undo.manager.removeAllActions()
    }
}

/// How a kind of document is made, read and written. Each answers when it is done, which may be at once.
struct _DocumentAccess<Document>: Sendable {
    typealias Done<Value> = @MainActor (Result<Value, any Error>) -> Void

    var readable: @Sendable () -> [UTType]
    var writable: @Sendable () -> [UTType]
    var read: @MainActor @Sendable (URL, UTType, @escaping Done<(Document, URLDocumentConfiguration)>) -> Void
    var write: @MainActor @Sendable (Document, UTType, FileWrapper?, @escaping Done<Data>) -> Void
    /// Nil if the app makes no new ones.
    var make: (@MainActor @Sendable (DocumentCreationSource?, @escaping Done<(Document, URLDocumentConfiguration)>) -> Void)?

    fileprivate static func atOnce(
        _ readable: @escaping @Sendable () -> [UTType], _ writable: @escaping @Sendable () -> [UTType],
        _ new: (@Sendable () -> Document)?,
        read: @escaping @MainActor @Sendable (FileDocumentReadConfiguration) throws -> Document,
        write: @escaping @MainActor @Sendable (Document, FileDocumentWriteConfiguration) throws -> FileWrapper
    ) -> Self {
        var access = Self(readable: readable, writable: writable, read: { url, type, done in
            done(Result { () throws -> (Document, URLDocumentConfiguration) in
                let file = FileWrapper(regularFileWithContents: try Data(contentsOf: url))
                file.preferredFilename = url.lastPathComponent
                let document = try read(FileDocumentReadConfiguration(contentType: type, file: file))
                return (document, URLDocumentConfiguration(fileURL: url))
            })
        }, write: { document, type, existing, done in
            done(Result { () throws -> Data in
                let file = try write(document, FileDocumentWriteConfiguration(contentType: type, existingFile: existing))
                guard let data = file.regularFileContents else { throw CocoaError(.fileWriteUnknown) }
                return data
            })
        }, make: nil)
        if let new {
            access.make = { source, done in done(.success((new(), URLDocumentConfiguration(creationSource: source)))) }
        }
        return access
    }
}

extension _DocumentAccess where Document: FileDocument {
    static func values(_ new: (@Sendable () -> Document)?) -> Self {
        atOnce({ Document.readableContentTypes }, { Document.writableContentTypes }, new,
               read: { try Document(configuration: $0) }, write: { try $0.fileWrapper(configuration: $1) })
    }
}

extension _DocumentAccess where Document: ReferenceFileDocument {
    static func objects(_ new: (@Sendable () -> Document)?) -> Self {
        atOnce({ Document.readableContentTypes }, { Document.writableContentTypes }, new,
               read: { try Document(configuration: $0) },
               write: { try $0.fileWrapper(snapshot: $0.snapshot(contentType: $1.contentType), configuration: $1) })
    }
}

/// Updates when the document says it changes.
private struct _ObjectDocumentView<Document: ReferenceFileDocument, Content: View>: View {
    @ObservedObject var document: Document
    let fileURL: URL?
    let isEditable: Bool
    let editor: @MainActor (ReferenceFileDocumentConfiguration<Document>) -> Content

    var body: some View {
        editor(ReferenceFileDocumentConfiguration(document: document, fileURL: fileURL, isEditable: isEditable))
    }
}

private struct _DocumentGroupHostView<Document>: View {
    typealias Placed = (document: Document, place: URLDocumentConfiguration)

    /// What the window shows. Kept in one object, so that dialogs that answer later see it as it is then.
    @MainActor
    final class Session {
        var document: Document?
        var place = URLDocumentConfiguration()
        var fileURL: URL? { place.fileURL }
        /// What saving would have written when the document was new, opened or last saved.
        var savedData: Data?
        /// What waits for `savedData`, while it is being written.
        var waiting: [@MainActor () -> Void]?
        /// Goes up with each document, so that the editor starts over.
        var number = 0
        /// What to do once unsaved changes are saved or given up.
        var next: (@MainActor () -> Void)?
        /// The first document is asked for once: making it can take a while, or be cancelled.
        var hasAsked = false
        /// What the window's scene storage has, for when Android ends the app and shows the window again.
        var kept: _DocumentDrafts.Window?
        /// Whether the document has changes from before the app was ended. Its place may not be there any more.
        var isRestored = false
        /// The name of this window's draft, once it can have one.
        var draftID: String?
        /// Goes up when the draft is written or removed: an older one that is ready later doesn't count.
        var draftNumber = 0
    }

    @State private var session = Session()
    @State private var version = 0
    @State private var asksToSave = false
    @State private var failure: String?
    @Environment(\.fileDialogHandler) private var dialogs
    @Environment(\.hostWindow) private var hostWindow
    @Environment(\.openDocumentWindow) private var openDocumentWindow
    @Environment(\._documentDrafts) private var drafts
    @Environment(\.sceneStorageStore) private var sceneStorage
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.documentLaunchPage) private var launchPage
    @Environment(\._documentsHaveBar) private var hasBar
    /// Whether the app starts with this window. Others are opened for a document.
    var isFirst = false
    /// Whether the window is for changes that an earlier run of the app had to leave.
    var isForDraft = false
    /// The ID of its scene.
    let scene: String
    /// The document to start with, instead of a new one.
    var opened: Placed?
    /// Where the wish for the first new document comes from.
    var source: DocumentCreationSource?
    let isEditable: Bool
    let access: _DocumentAccess<Document>
    let editor: @MainActor (Binding<Document>, URL?) -> AnyView

    @ViewBuilder private var window: some View {
        if let document = session.document {
            let page = _UndoSettling(
                undo: undo,
                content: editor(Binding(get: { session.document ?? document }, set: { session.document = $0; version += 1 }), session.fileURL)
            )
                .id(session.number)
                .environment(\.undoManager, isEditable ? undo.manager : nil)
                .environment(\.documentConfiguration, DocumentConfiguration(isEditable: isEditable, fileURL: session.fileURL))
            if hasBar {
                _DocumentPage(
                    title: name,
                    commands: _DocumentMenuItems.opening(canCreate: access.make != nil) + (isEditable ? _DocumentMenuItems.saving : []),
                    editor: page
                )
            } else {
                page
            }
        } else if let firstPage {
            firstPage
        } else {
            ContentUnavailableView {
                Label("No Document", systemImage: "doc")
            } actions: {
                Button("Open...") { open() }
            }
        }
    }

    private var firstPage: _DocumentLaunchPage? {
        guard isFirst, var page = launchPage else { return nil }
        page.open = { open() }
        return page
    }

    private func prepare() {
        _ = version
        guard session.document == nil, !session.hasAsked else { return }
        if let opened {
            start(opened)
        } else if restore() {
        } else if access.make != nil, firstPage == nil {
            session.hasAsked = true
            let now = _Moment()
            make(source) {
                start($0)
                if !now.isNow { version += 1 }
            }
            now.isNow = false
        }
    }

    var body: some View {
        let _ = prepare()
        window
            .onAppear { connect() }
            .onDisappear {
                TepPlatformIncomingURLCenter.shared.removeDocumentWindow(ObjectIdentifier(session))
                drafts?.remove(ObjectIdentifier(session))
                if let id = session.draftID { drafts?.release(id) }
                session.draftID = nil
            }
            // At once when the window is no longer in front: a slow device takes seconds until it says that the app is in the
            // background, and the person can have ended it by then.
            .onChange(of: scenePhase) { if scenePhase != .active, drafts?.keepsInBackground == true { keepDraft() } }
            .alert("Do you want to save the changes to this document?", isPresented: $asksToSave) {
                Button("Save") { save(then: session.next ?? {}) }
                Button("Don't Save", role: .destructive) {
                    removeDraft()
                    session.next?()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your changes will be lost if you don't save them.")
            }
            .alert("The document has a problem", isPresented: hasFailed) {
                Button("OK") {}
            } message: {
                Text(verbatim: failure ?? "")
            }
    }

    /// Shows what the window had when an earlier run of the app ended, or else changes that such a run had to leave.
    /// Whether there is anything.
    private func restore() -> Bool {
        guard let drafts else { return false }
        let kept = drafts.keepsInBackground ? _DocumentDrafts.Window(in: sceneStorage) : nil
        session.kept = kept
        let draft = !isEditable || (kept == nil && !isFirst && !isForDraft) ? nil : drafts.take(kept?.draft, orLatest: kept == nil)
        session.draftID = draft?.id
        guard let place = draft?.draft.details.place ?? kept?.place, let content = draft?.draft.content ?? place.url else { return false }
        session.hasAsked = true
        let now = _Moment()
        let type = draft.map { UTType($0.draft.details.type) } ?? UTType(filenameExtension: content.pathExtension)
        access.read(content, type ?? access.readable().first ?? .data) { result in
            do {
                let new: Placed = try result.get()
                new.place.move(to: place.url)
                if let url = place.url, let origin = place.origin { dialogs?._setOrigin(origin, of: url) }
                start(new, isRestored: draft != nil)
            } catch {
                // It would fail the next time too.
                removeDraft()
                if access.make != nil { make(nil) { start($0); version += 1 } }
                Task { fail(error) }
            }
            if !now.isNow { version += 1 }
        }
        now.isNow = false
        return true
    }

    /// Before the system may end the app.
    private func keepDraft() {
        guard let drafts else { return }
        let url = session.fileURL
        let place = _DocumentDrafts.Place(path: url?.path, origin: url.flatMap { dialogs?._origin(of: $0) })
        if isEditable, session.document != nil, session.draftID == nil { session.draftID = drafts.newID() }
        if drafts.keepsInBackground {
            // Before the changes are looked for, which can take longer than the window's values wait.
            let window = session.document == nil ? nil : _DocumentDrafts.Window(draft: session.draftID, place: place)
            if window != session.kept { _DocumentDrafts.Window.keep(window, in: sceneStorage) }
            session.kept = window
        }
        guard isEditable, let document = session.document else { return }
        session.draftNumber += 1
        let number = session.draftNumber
        checkChanges { hasChanges in
            guard number == session.draftNumber else { return }
            guard hasChanges else { return removeDraft() }
            let type = contentType(for: url)
            access.write(document, type, nil) { result in
                guard number == session.draftNumber, let data = try? result.get(), let id = session.draftID else { return }
                try? drafts.keep(data, _DocumentDrafts.Details(
                    name: url?.lastPathComponent ?? _suggestedFilename(nil, for: type), type: type.identifier, place: place
                ), as: id)
            }
        }
    }

    private func removeDraft() {
        session.draftNumber += 1
        if let id = session.draftID { drafts?.remove(id) }
    }

    private func connect() {
        let window = hostWindow ?? .shared
        let commands = window.documentCommands
        if access.make != nil {
            commands.onNew = { create(from: nil) }
            window.onStartOver = { if firstPage == nil { make(nil) { startOver(with: $0) } } else { startOver(with: nil) } }
        } else {
            commands.onNew = nil
            window.onStartOver = { startOver(with: nil) }
        }
        commands.onOpen = { if hasOwnWindows { open() } else { afterSaving { open() } } }
        commands.onSave = { save() }
        commands.onSaveAs = { save(elsewhere: true) }
        window.onCloses = { proceed in
            let now = _Moment(), answer = _Moment(isNow: false)
            afterSaving { if now.isNow { answer.isNow = true } else { proceed() } }
            now.isNow = false
            return answer.isNow
        }
        drafts?.add(ObjectIdentifier(session)) { keepDraft() }
        // The app had several windows with changes. One that is shown again has its own, as have the others then.
        if isFirst, session.kept == nil, let drafts, hasOwnWindows, drafts.countLeft > 0 {
            // Once this one is there.
            Task { for _ in 0..<drafts.countLeft { _ = showInOwnWindow(nil, isForDraft: true) } }
        }
        TepPlatformIncomingURLCenter.shared.setDocumentWindow(_DocumentWindow(
            id: ObjectIdentifier(session),
            reads: { type in access.readable().contains { type.conforms(to: $0) } },
            open: { url in if hasOwnWindows { show(url) } else { afterSaving { show(url) } } },
            create: { document, source in
                guard let document else {
                    guard access.make != nil else { return false }
                    create(from: source)
                    return true
                }
                guard isEditable, let document = document as? Document else { return false }
                let placed = (document, URLDocumentConfiguration())
                if !showInOwnWindow(placed) { afterSaving { startOver(with: placed) } }
                return true
            }
        ))
    }

    private var undo: _DocumentUndo { (hostWindow ?? .shared).documentCommands.undo }

    private var hasOwnWindows: Bool { hostWindow != nil && openDocumentWindow != nil }

    /// Shows a document, or else a new one, in another window, if there can be more than one.
    private func showInOwnWindow(_ opened: Placed?, source: DocumentCreationSource? = nil, isForDraft: Bool = false) -> Bool {
        guard hasOwnWindows, let openDocumentWindow else { return false }
        return openDocumentWindow(AnyView(_DocumentGroupHostView(
            isForDraft: isForDraft, scene: scene, opened: opened, source: source, isEditable: isEditable, access: access, editor: editor
        )), of: scene)
    }

    private func create(from source: DocumentCreationSource?) {
        if session.document != nil, showInOwnWindow(nil, source: source) { return }
        afterSaving { make(source) { startOver(with: $0) } }
    }

    private func make(_ source: DocumentCreationSource?, _ use: @escaping @MainActor (Placed) -> Void) {
        access.make?(source) { result in
            do {
                use(try result.get())
            } catch is CancellationError {
            } catch {
                fail(error)
            }
        }
    }

    private func startOver(with new: Placed?) {
        if let new {
            start(new)
        } else {
            removeDraft()
            session.document = nil
            session.place = URLDocumentConfiguration()
        }
        version += 1
    }

    private func tellWindow() {
        guard let hostWindow, session.document != nil else { return }
        hostWindow.documentURL = session.fileURL.map(origin)
        hostWindow.title = name
    }

    private var name: String { session.fileURL?.lastPathComponent ?? "Untitled" }

    /// Where a file is, also if the app has only a copy of it, which is another one each time.
    private func origin(of url: URL) -> URL { dialogs?._origin(of: url).flatMap { URL(string: $0) } ?? url.standardizedFileURL }

    private var hasFailed: Binding<Bool> {
        Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })
    }

    private func start(_ new: Placed, isRestored: Bool = false) {
        if !isRestored { removeDraft() }
        session.isRestored = isRestored
        session.document = new.document
        session.place = new.place
        session.number += 1
        session.savedData = nil
        undo.manager.removeAllActions()
        // One that is restored has changes, whatever its file has in it now.
        if isRestored {
            session.waiting = nil
        } else if isEditable {
            let number = session.number
            let earlier = session.waiting ?? []
            session.waiting = earlier
            access.write(new.document, contentType(for: new.place.fileURL), nil) {
                guard number == session.number else { return }
                session.savedData = try? $0.get()
                let waiting = session.waiting ?? []
                session.waiting = nil
                waiting.forEach { $0() }
            }
        }
        tellWindow()
    }

    /// Whether the document has changes that aren't saved.
    private func checkChanges(_ then: @escaping @MainActor (Bool) -> Void) {
        guard isEditable, let document = session.document else { return then(false) }
        guard session.waiting == nil else {
            session.waiting?.append { checkChanges(then) }
            return
        }
        access.write(document, contentType(for: session.fileURL), nil) { then((try? $0.get()) != session.savedData) }
    }

    private func afterSaving(_ next: @escaping @MainActor () -> Void) {
        checkChanges { hasChanges in
            guard hasChanges else { return next() }
            session.next = next
            asksToSave = true
        }
    }

    private func open() {
        guard let dialogs else { return fail(FileDialogError.noHandlerConfigured) }
        dialogs.present(FileDialogRequest(mode: .open, allowedContentTypes: access.readable())) { result in
            do {
                guard let url = try result.get().first else { return }
                show(url)
            } catch {
                fail(error)
            }
        }
    }

    private func show(_ url: URL) {
        if let window = TepHostWindow.open.first(where: { $0.documentURL == origin(of: url) }) {
            return window.present()
        }
        let contentType: UTType? = UTType(filenameExtension: url.pathExtension)
        access.read(url, contentType ?? access.readable().first ?? .data) { result in
            do {
                let opened = try result.get()
                checkChanges { hasChanges in
                    // A new document that nothing was done with gives way to the file.
                    let isUntouched = session.document == nil || (session.fileURL == nil && isEditable && !hasChanges)
                    if !isUntouched, showInOwnWindow(opened) { return }
                    start(opened)
                    version += 1
                }
            } catch is CancellationError {
            } catch {
                fail(error)
            }
        }
    }

    private func save(elsewhere: Bool = false, then next: @escaping @MainActor () -> Void = {}) {
        guard isEditable, let document = session.document else { return }
        guard let dialogs else { return fail(FileDialogError.noHandlerConfigured) }
        if !elsewhere, let url = session.fileURL, access.writable().contains(where: { contentType(for: url).conforms(to: $0) }) {
            let type = contentType(for: url)
            let existing = (try? Data(contentsOf: url)).map { FileWrapper(regularFileWithContents: $0) }
            access.write(document, type, existing) { written in
                access.write(document, type, nil) { saved in
                    guard let data = get(written) else { return }
                    dialogs.write(data, to: url) { result in
                        // After a new start the app may not be allowed to write there any more.
                        if session.isRestored, (try? result.get()) == nil { return save(elsewhere: true, then: next) }
                        guard get(result) != nil else { return }
                        hasSaved(try? saved.get())
                        session.place.move(to: url)
                        next()
                    }
                }
            }
            return
        }
        let type = access.writable().first ?? .data
        access.write(document, type, nil) { written in
            guard let data = get(written) else { return }
            let request = FileDialogRequest(
                mode: .save, allowedContentTypes: access.writable(),
                defaultFilename: _suggestedFilename(session.fileURL?.deletingPathExtension().lastPathComponent, for: type))
            dialogs.save(data, request) { result in
                guard let url = get(result) else { return }
                session.place.move(to: url)
                hasSaved(data)
                tellWindow()
                version += 1
                next()
            }
        }
    }

    private func hasSaved(_ data: Data?) {
        session.savedData = data
        session.isRestored = false
        removeDraft()
    }

    /// The value, or nil after telling the person what went wrong.
    private func get<Value>(_ result: Result<Value, any Error>) -> Value? {
        switch result {
        case .success(let value): return value
        case .failure(let error):
            fail(error)
            return nil
        }
    }

    /// The type to write a file as: its own if the document can be written so.
    private func contentType(for url: URL?) -> UTType {
        let writable = access.writable()
        let own: UTType? = url.flatMap { UTType(filenameExtension: $0.pathExtension) }
        if let own, writable.contains(where: { own.conforms(to: $0) }) { return own }
        return writable.first ?? .data
    }

    private func fail(_ error: any Error) {
        guard !error.isFileDialogCancellation else { return }
        failure = (error as? FileDialogError) == .noHandlerConfigured
            ? "This device has no way to choose a file." : error.localizedDescription
    }
}

/// A window of a `DocumentGroup`, for what comes from elsewhere in the app or from another one.
@MainActor
struct _DocumentWindow {
    let id: ObjectIdentifier
    let reads: (UTType) -> Bool
    let open: (URL) -> Void
    /// A document that the app made, or nil for the group to make one. The answer is whether it can.
    let create: (Any?, DocumentCreationSource?) -> Bool
}
