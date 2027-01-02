import Foundation
import TepCore

package enum TepWinUIABI {
    public static let version: UInt32 = 1
}

/// Manages active WinUI 3 window sessions (each owning a `WinUI3Backend` + `Reconciler`),
/// enabling multi-window `WindowGroup` scenes on Windows 10/11.
@MainActor
public final class TepWinUISessionRegistry {
    public static let shared = TepWinUISessionRegistry()

    package struct Session {
        public let id: UInt64
        package let backend: WinUI3Backend
        package let reconciler: Reconciler
        var fileDialogs: WinUIFileDialogs?
        let hostWindow: TepHostWindow
        /// Where the window's `@SceneStorage` is kept, if the window has one of its own.
        let store: (any PreferencesStore)?
    }

    /// A window's place on the desktop, in pixels as displays are placed, and its size with its frame, in points.
    package struct WindowFrame: Equatable, Sendable {
        public var x, y, width, height: Double
        public var isMaximized: Bool

        public init(x: Double, y: Double, width: Double, height: Double, isMaximized: Bool) {
            (self.x, self.y, self.width, self.height, self.isMaximized) = (x, y, width, height, isMaximized)
        }

        init?(_ text: String) {
            let parts = text.split(separator: " ").compactMap { Double($0) }
            guard parts.count == 5, parts.allSatisfy({ $0.isFinite && abs($0) < 1_000_000 }), parts[2] > 0, parts[3] > 0 else { return nil }
            self.init(x: parts[0], y: parts[1], width: parts[2], height: parts[3], isMaximized: parts[4] == 1)
        }

        var text: String { "\(x) \(y) \(width) \(height) \(isMaximized ? 1 : 0)" }
    }

    private static let frameKey = "tepui.window.frame"

    /// How the person left this window, in this launch of the app or an earlier one.
    package func keptFrame(sessionID: UInt64) -> WindowFrame? {
        guard let session = sessions[sessionID], session.hostWindow.keepsFrame else { return nil }
        return session.store?.string(forKey: Self.frameKey).flatMap { WindowFrame($0) }
    }

    package func keep(_ frame: WindowFrame, sessionID: UInt64) {
        guard let session = sessions[sessionID], session.hostWindow.keepsFrame else { return }
        session.store?.set(frame.text, forKey: Self.frameKey)
    }

    package struct AuxiliaryWindowCommand: Encodable, Sendable {
        public let action: String // "open", "dismiss", "openURL", "copyClipboard", "chooseFiles", "share", "title", "activate", "close", "hide", "show", "announce", "sound", "notification", or "window"
        public let id: String
        public let title: String?
        public let kind: String?
        public let sessionID: UInt64?
        public let width: Double?
        public let height: Double?
        public let url: String?
        public let clipboardText: String?
        /// Whether the text stays on this PC and out of the clipboard's history.
        public let clipboardIsLocal: Bool?
        /// The contents of an image file that is copied, with or without a text.
        public let clipboardImage: Data?
        /// What a screen reader says.
        public let announcement: String?
        package let files: WireWindowsFileRequest?
        public let window: WireWindowState?
        /// Whether the window that opens is another of the main one's scene.
        public let isLikeMain: Bool?
        /// What the window offers to other apps, as texts and links.
        public let shared: [String]?
        package let sound: WireSound?
        package let notification: WireNotificationCommand?

        public init(
            action: String,
            id: String = "",
            title: String? = nil,
            kind: String? = nil,
            sessionID: UInt64? = nil,
            width: Double? = nil,
            height: Double? = nil,
            url: String? = nil,
            clipboardText: String? = nil,
            clipboardIsLocal: Bool? = nil,
            clipboardImage: Data? = nil,
            announcement: String? = nil,
            files: WireWindowsFileRequest? = nil,
            window: WireWindowState? = nil,
            isLikeMain: Bool? = nil,
            shared: [String]? = nil,
            sound: WireSound? = nil,
            notification: WireNotificationCommand? = nil
        ) {
            self.action = action
            self.id = id
            self.title = title
            self.kind = kind
            self.sessionID = sessionID
            self.width = width
            self.height = height
            self.url = url
            self.clipboardText = clipboardText
            self.clipboardIsLocal = clipboardIsLocal
            self.clipboardImage = clipboardImage
            self.announcement = announcement
            self.files = files
            self.window = window
            self.isLikeMain = isLikeMain
            self.shared = shared
            self.sound = sound
            self.notification = notification
        }
    }

    /// What a window lets people do, and how it is.
    package struct WireWindowState: Encodable, Equatable, Sendable {
        var canClose = true
        var canMinimize = true
        var canResize = true
        var staysAboveMainWindow = false
        var movesByBackground = false
        /// "hidden" or "absent", as `TepWindowTraits.TitleBar` has them; nil for the usual one.
        var titleBar: String?
        /// Whether it has the size of its content, if that has only one.
        var fitsContent = false
    }

    @MainActor
    private final class WinUIBridgedClipboard: TepClipboard {
        private weak var registry: TepWinUISessionRegistry?

        init(registry: TepWinUISessionRegistry) {
            self.registry = registry
        }

        func setString(_ value: String) {
            InMemoryClipboard.shared.setString(value)
            registry?.enqueueClipboardCopy(value)
        }

        func getString() -> String? {
            registry.map(\.clipboardText) ?? InMemoryClipboard.shared.getString()
        }

        func setImage(_ data: Data, text: String?) {
            InMemoryClipboard.shared.setImage(data, text: text)
            registry?.enqueueClipboardCopy(image: data, text: text)
        }

        func getImage() -> Data? {
            registry.map(\.clipboardImage) ?? InMemoryClipboard.shared.getImage()
        }
    }

    private var nextID: UInt64 = 1
    private var sessions: [UInt64: Session] = [:]
    var wakeHosts: @MainActor () -> Void = { TepUIThread.wakeHosts() }
    var systemClipboardText: @MainActor () -> String? = {
        #if os(Windows)
        WindowsClipboard.text()
        #else
        InMemoryClipboard.shared.getString()
        #endif
    }
    /// Where a window keeps its `@SceneStorage` between launches.
    var sceneStorage: @MainActor (_ window: String) -> any PreferencesStore = { window in
        #if os(Windows)
        FilePreferencesStore(fileURL: TepWinUISessionRegistry.sceneStorageFile(window: window))
        #else
        InMemoryPreferencesStore()
        #endif
    }
    /// Whether the app is shown in a language that is written from right to left.
    var isRightToLeft: @MainActor () -> Bool = { EnvironmentValues().layoutDirection == .rightToLeft }
    var systemClipboardImage: @MainActor () -> Data? = {
        #if os(Windows)
        WindowsClipboard.image()
        #else
        InMemoryClipboard.shared.getImage()
        #endif
    }
    var systemClipboardHasImage: @MainActor () -> Bool = {
        #if os(Windows)
        WindowsClipboard.hasImage
        #else
        InMemoryClipboard.shared.getImage() != nil
        #endif
    }
    var systemClipboardHTML: @MainActor () -> String? = {
        #if os(Windows)
        WindowsClipboard.html()
        #else
        nil
        #endif
    }
    var systemClipboardFiles: @MainActor () -> [URL] = {
        #if os(Windows)
        WindowsClipboard.files()
        #else
        []
        #endif
    }
    private var isApplication = false
    /// The changes of documents that the person's Windows session ended with.
    private var drafts: _DocumentDrafts?

    /// Before Windows ends the app, which it does without asking.
    func keepDrafts() { drafts?.keepAll() }
    var keepScreenOn: @MainActor (Bool) -> Void = { keepsOn in
        #if os(Windows)
        WindowsScreen.keepsOn = keepsOn
        #endif
    }
    var stayAwake: @MainActor (Bool) -> Void = { staysAwake in
        #if os(Windows)
        WindowsScreen.staysAwake = staysAwake
        #endif
    }
    private var auxiliarySessionByWindowID: [String: UInt64] = [:]
    /// What the app asked for, for each window that isn't its main one.
    private var requests: [UInt64: TepWindowOpenRequest] = [:]
    private var windowStates: [UInt64: WireWindowState] = [:]
    /// Whether the main window that closed took the app with it.
    private var hasEnded = false
    private var accessibility: AccessibilitySettings = []
    private var textSize = DynamicTypeSize.large
    /// The theme that windows start with. Without it a window in the dark theme would build its views twice.
    private var colorScheme: ColorScheme?
    let canvasTexts = HostTextMeasurer()
    fileprivate var textAnswer: String?

    func setTextMeasurer(_ measurer: (@convention(c) (UnsafePointer<CChar>?) -> Void)?) {
        canvasTexts.ask = measurer.map { measurer in
            { [unowned self] text in
                textAnswer = nil
                text.withCString { measurer($0) }
                return textAnswer
            }
        }
    }
    fileprivate var pictureAnswer: _ViewPicture?
    /// The host works on while it draws a picture, but the app is in the middle of something then.
    private var picturesInWork = 0

    /// `drawer` draws a session off screen, and answers with `tepui_winui_answer_picture` before it returns.
    func setPictureDrawer(_ drawer: (@convention(c) (UInt64, Double, Double, Double) -> Void)?) {
        _ViewPictures.draw = drawer.map { drawer in
            { [unowned self] view, size, scale in
                let id = createSession { view }
                previews.insert(id)
                picturesInWork += 1
                pictureAnswer = nil
                defer {
                    pictureAnswer = nil
                    picturesInWork -= 1
                    if previews.contains(id) { destroySession(id: id) }
                }
                drawer(id, Double(size.width ?? -1), Double(size.height ?? -1), scale)
                return pictureAnswer
            }
        }
    }

    private func runTasks() {
        if picturesInWork == 0 { TepUIThread.drainMainQueue() }
    }

    /// Whether the app has been told that it quits.
    private var isTerminating = false
    private var pendingWindowCommands: [AuxiliaryWindowCommand] = []
    private var hostCommandsEnabled: Bool = false
    /// Where Windows reports no share window, a ShareLink stays the menu that needs none.
    var hasShareWindow = false
    private var previews: Set<UInt64> = []

    init() {}

    /// What an app asks of the whole system: that the screen stays on, to quit, and to play a sound.
    func installApplicationHooks() {
        isApplication = true
        TepPlatformScreen.onKeepsOnChanged = { [weak self] in self?.keepScreenOn($0) }
        TepPlatformSleep.onStaysAwakeChanged = { [weak self] in self?.stayAwake($0) }
        #if !os(macOS) // there it is Apple's own
        NSApplication.shared.onTerminate = { [weak self] in self?.quit() }
        #endif
        #if os(Windows)
        TepPlatformSounds.perform = { [weak self] in self?.perform($0) ?? false }
        #endif
    }

    /// Installs `TepPlatformWindowManager`, `TepPlatformURLOpener`, and clipboard host command hooks
    /// so SwiftUI `openWindow(id:)`, `Settings`, `dismissWindow(id:)`, `Link`/`openURL`, clipboard
    /// writes, and file dialogs bridge natively into the WinUI 3 host.
    package func installMultiWindowHooks() {
        hostCommandsEnabled = true
        TepPlatformURLOpener.handler = { [weak self] url in
            self?.enqueueOpenURL(url)
            return true
        }
        UIPasteboard.general.onWriteString = { [weak self] text in
            self?.enqueueClipboardCopy(text ?? "")
        }
        UIPasteboard.general.onWriteLocalString = { [weak self] in self?.enqueueClipboardCopy($0, isLocal: true) }
        UIPasteboard.general.onReadString = { [weak self] in self?.clipboardText }
        UIPasteboard.general.onWriteImage = { [weak self] in self?.enqueueClipboardCopy(image: $0, text: $1) }
        UIPasteboard.general.onReadImage = { [weak self] in self?.clipboardImage }
        UIPasteboard.general.onCheckImage = { [weak self] in
            guard let self, hostCommandsEnabled else { return InMemoryClipboard.shared.getImage() != nil }
            return pendingCopy.map { $0.clipboardImage != nil } ?? systemClipboardHasImage()
        }
        // The app itself copies neither of these.
        UIPasteboard.general.onReadHTML = { [weak self] in
            guard let self, hostCommandsEnabled, pendingCopy == nil else { return nil }
            return systemClipboardHTML()
        }
        let files: @MainActor () -> [URL] = { [weak self] in
            guard let self, hostCommandsEnabled, pendingCopy == nil else { return [] }
            return systemClipboardFiles()
        }
        UIPasteboard.general.onCheckFiles = { !files().isEmpty }
        UIPasteboard.general.onReadFiles = { files() }
        UIAccessibility.onPost = { [weak self] notification, argument in
            if notification == .announcement, let text = argument as? String { self?.enqueueAnnouncement(text) }
        }
        TepPlatformWindowManager.shared.onOpenWindow = { [weak self] request in
            guard let self else { return false }
            if let existingSessionID = self.auxiliarySessionByWindowID[request.id],
               self.sessions[existingSessionID] != nil {
                self.pendingWindowCommands.append(AuxiliaryWindowCommand(
                    action: "open",
                    id: request.id,
                    title: request.title,
                    kind: request.kind,
                    sessionID: existingSessionID,
                    width: request.defaultWidth,
                    height: request.defaultHeight
                ))
                return true
            }
            var environment = EnvironmentValues()
            // Documents have no window of their own that would be the same one next time.
            if request.kind != TepWindowOpenRequest.documentKind { environment.sceneStorageStore = self.sceneStorage("window " + request.id) }
            let sessionID = self.createSession(environment: environment) {
                request.makeRootView()
            }
            self.auxiliarySessionByWindowID[request.id] = sessionID
            self.requests[sessionID] = request
            // What the window said about itself as it was mounted comes after it is opened.
            let said = self.pendingWindowCommands.filter { $0.sessionID == sessionID }
            self.pendingWindowCommands.removeAll { $0.sessionID == sessionID }
            defer { self.pendingWindowCommands += said }
            self.pendingWindowCommands.append(AuxiliaryWindowCommand(
                action: "open",
                id: request.id,
                title: request.title,
                kind: request.kind,
                sessionID: sessionID,
                width: request.defaultWidth,
                height: request.defaultHeight,
                isLikeMain: self.isLikeMain(sessionID, request) ? true : nil
            ))
            return true
        }
        TepPlatformWindowManager.shared.onDismissWindow = { [weak self] id in
            guard let self, let sessionID = self.auxiliarySessionByWindowID[id], let session = self.sessions[sessionID] else {
                return false
            }
            guard TepPlatformWindowManager.shared.dismissesWithoutAsking || self.mayClose(session) else { return false }
            self.pendingWindowCommands.append(AuxiliaryWindowCommand(
                action: "dismiss",
                id: id,
                sessionID: sessionID
            ))
            self.destroySession(id: sessionID)
            return true
        }
    }

    /// Next to the file with the app's settings, too.
    static func draftsFolder(
        application: String = ProcessInfo.processInfo.processName, environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> URL {
        sceneStorageFile(window: "main", application: application, environment: environment)
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("\(application).drafts")
    }

    /// In a folder next to the file with the app's settings.
    static func sceneStorageFile(
        window: String,
        application: String = ProcessInfo.processInfo.processName,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> URL {
        let data = environment["LOCALAPPDATA"].flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0) } ?? FileManager.default.temporaryDirectory
        var name = window.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "window"
        // The name of a file is at most 255 characters long, and a window's may have a whole value in it.
        if name.count > 200 {
            let hash = window.utf8.reduce(0xcbf2_9ce4_8422_2325 as UInt64) { ($0 ^ UInt64($1)) &* 0x100_0000_01b3 }
            name = String(name.prefix(180)) + "-" + String(hash, radix: 16)
        }
        return data.appendingPathComponent("\(application).scenes").appendingPathComponent("\(name).json")
    }

    package func enqueueOpenURL(_ url: URL) {
        guard hostCommandsEnabled else { return }
        pendingWindowCommands.append(AuxiliaryWindowCommand(
            action: "openURL",
            url: url.absoluteString
        ))
    }

    /// An empty text empties the clipboard.
    package func enqueueClipboardCopy(_ text: String, isLocal: Bool = false) {
        guard hostCommandsEnabled else { return }
        copy(AuxiliaryWindowCommand(action: "copyClipboard", clipboardText: text, clipboardIsLocal: isLocal ? true : nil))
    }

    /// What was copied right before would only come into the history of the clipboard, also if it turns out to be a secret now.
    private func copy(_ command: AuxiliaryWindowCommand) {
        pendingWindowCommands.removeAll { $0.action == command.action }
        pendingWindowCommands.append(command)
    }

    package func enqueueClipboardCopy(image: Data, text: String?) {
        guard hostCommandsEnabled else { return }
        copy(AuxiliaryWindowCommand(action: "copyClipboard", clipboardText: text, clipboardImage: image))
    }

    package func enqueueAnnouncement(_ text: String) {
        guard hostCommandsEnabled, !text.isEmpty else { return }
        pendingWindowCommands.append(AuxiliaryWindowCommand(action: "announce", announcement: text))
        wakeHosts() // Often posted outside of any event, such as from a task.
    }

    func perform(_ request: TepSoundRequest) -> Bool {
        let path = WindowsSounds.path(for: request.sound)
        guard hostCommandsEnabled, let path, request.action != .play || FileManager.default.fileExists(atPath: path) else { return false }
        pendingWindowCommands.append(AuxiliaryWindowCommand(action: "sound", sound: WireSound(request, systemPath: path)))
        wakeHosts() // Often outside of any event, such as from a timer.
        return true
    }

    /// How notifications stand, before the first session is made and whenever that changes.
    package func hostTells(notifications access: TepNotificationAccess, isActive: Bool) {
        if TepPlatformNotifications.host == nil {
            // Three months of days: each start of the app plans anew.
            TepPlatformNotifications.host = WireNotifications(access: access, mostDates: 100) { [weak self] command in
                guard let self, hostCommandsEnabled else { return }
                pendingWindowCommands.append(AuxiliaryWindowCommand(action: "notification", notification: command))
                wakeHosts() // Often outside of any event, such as from a task.
            }
        }
        (TepPlatformNotifications.host as? WireNotifications)?.hostTells(access: access, isActive: isActive)
    }

    /// A copy that the host hasn't made yet.
    private var pendingCopy: AuxiliaryWindowCommand? { pendingWindowCommands.last { $0.action == "copyClipboard" } }

    /// What pasting gives: a copy that is on its way, or else what is on the system's clipboard.
    private var clipboardText: String? {
        guard hostCommandsEnabled else { return InMemoryClipboard.shared.getString() }
        if let pendingCopy { return pendingCopy.clipboardText }
        return systemClipboardText()
    }

    private var clipboardImage: Data? {
        guard hostCommandsEnabled else { return InMemoryClipboard.shared.getImage() }
        if let pendingCopy { return pendingCopy.clipboardImage }
        return systemClipboardImage()
    }

    package func popWindowCommandJSON() -> String? {
        guard !pendingWindowCommands.isEmpty else { return nil }
        let cmd = pendingWindowCommands.removeFirst()
        guard let data = try? JSONEncoder().encode(cmd) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    public func createSession<Root: View>(
        environment: EnvironmentValues = EnvironmentValues(),
        @ViewBuilder rootView: () -> Root
    ) -> UInt64 {
        if sessions.isEmpty { (hasEnded, isTerminating) = (false, false) }
        let id = nextID
        nextID += 1
        var env = environment
        var fileDialogs: WinUIFileDialogs?
        // `openURL` stays the default action, which gets to `enqueueOpenURL` too. One with a closure of its own never counts
        // as unchanged, so that every view below an `.environment()` would be evaluated for each size of the window.
        env.clipboard = WinUIBridgedClipboard(registry: self)
        // WinUI goes from left to right unless it is told, whatever the app's language.
        if isRightToLeft() { env.layoutDirection = .rightToLeft }
        // The first window's session comes before its host asks for commands.
        if env.fileDialogHandler == nil {
            fileDialogs = WinUIFileDialogs { [weak self] request in
                guard let self, self.hostCommandsEnabled else { return false }
                self.pendingWindowCommands.append(AuxiliaryWindowCommand(action: "chooseFiles", sessionID: id, files: request))
                self.wakeHosts() // Asked for outside of any event, such as from a task.
                return true
            }
            env.fileDialogHandler = fileDialogs
        }
        if hasShareWindow, env.shareHandler == nil { env.shareHandler = SystemShareHandler(registry: self, sessionID: id) }
        // What a document asks for as it is mounted waits for the host, as its window does.
        let hostWindow = TepHostWindow(
            setTitle: { [weak self] in self?.enqueueWindowCommand("title", sessionID: id, title: $0) },
            present: { [weak self] in self?.enqueueWindowCommand("activate", sessionID: id) }
        )
        hostWindow.close = { [weak self] withoutAsking in
            guard let self, let session = sessions[id] else { return }
            if withoutAsking || mayClose(session) { letGo(id) }
        }
        hostWindow.setHidden = { [weak self] in self?.enqueueWindowCommand($0 ? "hide" : "show", sessionID: id) }
        hostWindow.setFitsContent = { [weak self] fits in self?.changeWindow(id) { $0.fitsContent = fits } }
        hostWindow.onTraitsChange = { [weak self] traits in
            self?.changeWindow(id) {
                $0.canClose = traits.canClose
                $0.canMinimize = traits.canMinimize
                $0.canResize = traits.canResize
                $0.staysAboveMainWindow = traits.staysAboveMainWindow
                $0.movesByBackground = traits.movesByBackground
                $0.titleBar = switch traits.titleBar { case .shown: nil; case .hidden: "hidden"; case .absent: "absent" }
            }
        }
        env.hostWindow = hostWindow
        if env._documentDrafts == nil { env._documentDrafts = drafts }
        // The host reports each phase, from when the window opens.
        env.scenePhase = .inactive
        let backend = WinUI3Backend()
        let reconciler = Reconciler(backend: backend, environment: env)
        reconciler.setAccessibility(accessibility)
        reconciler.setDynamicTypeSize(textSize)
        if let colorScheme { reconciler.setColorScheme(colorScheme) }
        reconciler.mount(rootView())
        sessions[id] = Session(id: id, backend: backend, reconciler: reconciler, fileDialogs: fileDialogs, hostWindow: hostWindow,
            store: environment.sceneStorageStore === InMemoryPreferencesStore.shared ? nil : environment.sceneStorageStore)
        return id
    }

    @MainActor
    private final class SystemShareHandler: ShareHandler {
        private weak var registry: TepWinUISessionRegistry?
        private let sessionID: UInt64
        init(registry: TepWinUISessionRegistry, sessionID: UInt64) { (self.registry, self.sessionID) = (registry, sessionID) }
        var takesFiles: Bool { true }
        func share(_ items: [String]) {
            guard let registry, registry.hostCommandsEnabled, !items.isEmpty else { return }
            registry.pendingWindowCommands.append(AuxiliaryWindowCommand(action: "share", sessionID: sessionID, shared: items))
            registry.wakeHosts()
        }
    }

    private func enqueueWindowCommand(_ action: String, sessionID: UInt64, title: String? = nil) {
        pendingWindowCommands.append(AuxiliaryWindowCommand(action: action, title: title, sessionID: sessionID))
        wakeHosts()
    }

    private func changeWindow(_ sessionID: UInt64, _ change: (inout WireWindowState) -> Void) {
        let old = windowStates[sessionID] ?? WireWindowState()
        var new = old
        change(&new)
        guard new != old else { return }
        windowStates[sessionID] = new
        pendingWindowCommands.append(AuxiliaryWindowCommand(action: "window", sessionID: sessionID, window: new))
        wakeHosts()
    }

    private func isLikeMain(_ id: UInt64, _ request: TepWindowOpenRequest) -> Bool {
        if request.kind == TepWindowOpenRequest.documentKind { return true }
        guard let scene = sessions[id]?.hostWindow.sceneID else { return false }
        return sessions.contains { requests[$0] == nil && $1.hostWindow.sceneID == scene }
    }

    private func letGo(_ id: UInt64) {
        if !shut(id) { enqueueWindowCommand("close", sessionID: id) }
    }

    /// Takes the app's main window off the screen if others keep the app going. The app's state and what opens its
    /// windows are in that one, so it closes with the last of them.
    private func shut(_ id: UInt64) -> Bool {
        guard requests[id] == nil, let window = sessions[id]?.hostWindow, isKeptGoing(without: id, ends: window.endsApp),
              window.shut() else { return false }
        hasEnded = window.endsApp
        return true
    }

    /// Whether the window can go now. If not, its `close` command follows if the person lets it.
    private func mayClose(_ session: Session) -> Bool {
        let id = session.id
        let close: @MainActor () -> Void = { [weak self] in self?.letGo(id) }
        // The app quits with the last window that keeps it going, so then its delegate is asked too.
        let canGo: @MainActor () -> Bool = { [weak self] in
            self?.goesOn(without: id) ?? true || TepAppTermination.canQuit(orLater: close)
        }
        return session.hostWindow.canClose { if canGo() { close() } } && canGo()
    }

    /// The person starts or stops resizing the window.
    package func setResizing(sessionID: UInt64, _ isResizing: Bool) {
        guard let session = sessions[sessionID] else { return }
        runTasks()
        session.hostWindow.isResizing(isResizing)
        wakeHosts()
    }

    /// The size and place that the window's scene wants for it before it is first shown, as far as it says.
    package func placed(
        sessionID: UInt64, default size: CGSize, frame: CGSize, display: DisplayProxy, measure: @escaping @MainActor (ProposedViewSize) -> CGSize
    ) -> (size: CGSize?, x: CGFloat?, y: CGFloat?) {
        sessions[sessionID]?.hostWindow.placed(default: size, frame: frame, display: display, measure: measure) ?? (nil, nil, nil)
    }

    /// The session of the window beside which the scene wants this one, and the side, after `placed`.
    package func placedBeside(sessionID: UInt64) -> (side: Int, sessionID: UInt64)? {
        guard let beside = sessions[sessionID]?.hostWindow.placedBeside,
              let side = ["leading", "trailing", "above", "below", "replacing"].firstIndex(of: beside.side),
              let other = sessions.first(where: { $0.value.hostWindow === beside.window })?.key else { return nil }
        return (side, other)
    }

    /// Whether a window that the person is closing can go. If not, the app is asking about it in the
    /// window, and a `close` command follows if they let it go, or a `hide` command comes in its place.
    package func canClose(sessionID: UInt64) -> Bool {
        guard let session = sessions[sessionID] else { return true }
        runTasks()
        let canClose = mayClose(session) && !shut(sessionID)
        if !canClose { wakeHosts() } // to show the question, or to hide the window
        return canClose
    }

    /// `NSApplication.terminate(_:)`: asks the delegate, then each window, and closes those that can go.
    private func quit() {
        let closeAll: @MainActor () -> Void = { [weak self] in
            guard let self else { return }
            var isAsking = false
            for (id, session) in self.sessions.sorted(by: { $0.key > $1.key }) {
                if !session.hostWindow.canClose(orLater: { [weak self] in self?.letGo(id) }) {
                    isAsking = true
                } else if isAsking {
                    letGo(id) // The one that asks may stay, and needs the app.
                } else {
                    enqueueWindowCommand("close", sessionID: id)
                }
            }
            self.wakeHosts()
        }
        if TepAppTermination.canQuit(orLater: closeAll) { closeAll() }
    }

    /// Creates and mounts a reactive SwiftUI `App` into a new WinUI 3 session.
    public func createAppSession<A: App>(
        _ app: A = A(),
        environment: EnvironmentValues = EnvironmentValues()
    ) -> UInt64 {
        createSession(environment: keepingSceneStorage(environment)) {
            AppSceneView(app)
        }
    }

    /// Creates a WinUI 3 session for the `App` registered via `TepAppLauncher.register(_:)`.
    public func createRegisteredAppSession(
        environment: EnvironmentValues = EnvironmentValues()
    ) -> UInt64 {
        guard let factory = TepAppLauncher.registeredAppFactory else { return 0 }
        return createSession(environment: keepingSceneStorage(environment)) {
            factory()
        }
    }

    private func keepingSceneStorage(_ environment: EnvironmentValues) -> EnvironmentValues {
        if drafts == nil { drafts = _DocumentDrafts(folder: Self.draftsFolder(), keepsInBackground: false) }
        // Unless the caller gave it a store of its own.
        guard environment.sceneStorageStore === InMemoryPreferencesStore.shared else { return environment }
        var environment = environment
        environment.sceneStorageStore = sceneStorage("main")
        return environment
    }

    package func session(id: UInt64) -> Session? {
        sessions[id]
    }

    package func drainBatchJSON(sessionID: UInt64) -> String? {
        guard let session = sessions[sessionID] else { return nil }
        runTasks()
        session.reconciler.flushIfNeeded()
        guard let data = try? session.backend.drainEncodedBatchJSON(),
              let json = String(data: data, encoding: .utf8) else {
            return nil
        }
        return json
    }

    func wantsFrames(sessionID: UInt64) -> Bool { sessions[sessionID]?.backend.showFrame != nil }

    /// What the next frame of the display changes.
    func showFrameJSON(sessionID: UInt64) -> String? {
        sessions[sessionID]?.backend.showFrame?()
        return drainBatchJSON(sessionID: sessionID)
    }

    func copyPixels(sessionID: UInt64, handle: UInt64, number: UInt64, to target: UnsafeMutableBufferPointer<UInt8>) -> Bool {
        sessions[sessionID]?.backend.copyPixels(of: WidgetHandle(rawValue: handle), number: number, to: target) ?? false
    }

    func draggedText(sessionID: UInt64) -> String? { sessions[sessionID]?.backend.draggedText }

    package func dispatchEventJSON(sessionID: UInt64, eventJSON: String) -> String? {
        guard let session = sessions[sessionID],
              let data = eventJSON.data(using: .utf8) else {
            return nil
        }
        do {
            runTasks()
            // For a gesture that this event is for: it moves the window it is in.
            _WindowDragging.begin = hostCommandsEnabled ? { [weak self] in self?.enqueueWindowCommand("move", sessionID: sessionID) } : nil
            defer { _WindowDragging.begin = nil }
            try session.backend.applyInboundEventJSON(data)
            session.reconciler.flushIfNeeded()
            let diffData = try session.backend.drainEncodedBatchJSON()
            // The handler may have changed what another window shows, and only this one is returning.
            if sessions.values.contains(where: { $0.id != sessionID && $0.backend.hasPendingMutations }) { wakeHosts() }
            return String(data: diffData, encoding: .utf8)
        } catch {
            return nil
        }
    }

    /// A link from another program, for every `.onOpenURL`. No window asked for this, so each is
    /// told to collect what the handlers changed.
    package func deliverOpenURL(_ url: URL) {
        TepPlatformIncomingURLCenter.shared.deliver(url)
        wakeHosts()
    }

    /// The host's answer to a `chooseFiles` command. The windows collect what the app did with it.
    package func answerFiles(json: String) {
        guard let answer = try? JSONDecoder().decode(WireWindowsFileAnswer.self, from: Data(json.utf8)) else { return }
        for session in sessions.values where session.fileDialogs?.answer(answer) == true { break }
        wakeHosts()
    }

    /// What the person has set up, for the windows there are and those to come. The host drains each one's changes.
    func setAccessibility(_ settings: AccessibilitySettings, textSize: DynamicTypeSize) {
        accessibility = settings
        self.textSize = textSize
        for session in sessions.values {
            session.reconciler.setAccessibility(settings)
            session.reconciler.setDynamicTypeSize(textSize)
        }
        wakeHosts()
    }

    /// The theme of a window, and of those that open after it. The host tells it for 0 before there is a window.
    package func setColorSchemeJSON(sessionID: UInt64, isDark: Bool) -> String? {
        colorScheme = isDark ? .dark : .light
        guard let session = sessions[sessionID] else { return nil }
        runTasks()
        session.reconciler.setColorScheme(isDark ? .dark : .light)
        guard let data = try? session.backend.drainEncodedBatchJSON(),
              let json = String(data: data, encoding: .utf8) else {
            return nil
        }
        return json
    }

    package func setViewportSizeJSON(sessionID: UInt64, width: Double, height: Double) -> String? {
        guard let session = sessions[sessionID] else { return nil }
        runTasks()
        session.reconciler.setViewportSize(CGSize(width: width, height: height))
        guard let data = try? session.backend.drainEncodedBatchJSON(),
              let json = String(data: data, encoding: .utf8) else {
            return nil
        }
        return json
    }

    package func setScenePhaseJSON(sessionID: UInt64, phase: ScenePhase) -> String? {
        update(sessionID) { $0.setScenePhase(phase) }
    }

    func setWindowActiveJSON(sessionID: UInt64, isActive: Bool) -> String? {
        update(sessionID) { $0.setWindowActive(isActive) }
    }

    private func update(_ sessionID: UInt64, _ change: (Reconciler) -> Void) -> String? {
        guard let session = sessions[sessionID] else { return nil }
        runTasks()
        change(session.reconciler)
        runTasks()
        session.reconciler.flushIfNeeded()
        guard let data = try? session.backend.drainEncodedBatchJSON() else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// A session with what the app wants under the pointer during the drag that has begun, or 0. It is in no window.
    func createDragPreviewSession() -> UInt64 {
        guard let preview = _DragCenter.preview else { return 0 }
        let id = createSession { preview }
        previews.insert(id)
        return id
    }

    package func destroySession(id: UInt64) {
        if previews.remove(id) != nil {
            sessions.removeValue(forKey: id)?.reconciler.unmount()
            windowStates[id] = nil
            return
        }
        if isApplication, !isTerminating, sessions[id] != nil, !goesOn(without: id) {
            isTerminating = true
            for session in sessions.values { session.reconciler.setScenePhase(.background) }
            TepAppLifecycle.shared.willTerminate()
        }
        if let session = sessions.removeValue(forKey: id) {
            session.reconciler.unmount()
            session.hostWindow.didClose()
            windowStates[id] = nil
            if let request = requests.removeValue(forKey: id) {
                if auxiliarySessionByWindowID[request.id] == id { auxiliarySessionByWindowID[request.id] = nil }
                request.onDidClose()
            } else {
                hasEnded = session.hostWindow.endsApp
            }
            closeRest()
        }
    }

    /// Whether the app goes on when the window has closed. Without its main window, it does while it has one
    /// other than for tools and settings. If its first scene is a `Window`, it ends with that, but for documents.
    private func goesOn(without id: UInt64) -> Bool {
        let hasMain = sessions.contains { $0 != id && !previews.contains($0) && requests[$0] == nil && !$1.hostWindow.isShut }
        if hasMain { return true }
        let ends = if let main = sessions[id], requests[id] == nil { main.hostWindow.endsApp } else { hasEnded }
        return isKeptGoing(without: id, ends: ends)
    }

    private func isKeptGoing(without id: UInt64, ends: Bool) -> Bool {
        let keeping: Set = ends ? [TepWindowOpenRequest.documentKind] : [TepWindowOpenRequest.documentKind, "window", "windowGroup"]
        return requests.contains { $0 != id && keeping.contains($1.kind) }
    }

    private func closeRest() {
        guard !goesOn(without: 0) else { return }
        for id in sessions.keys.sorted() { enqueueWindowCommand("close", sessionID: id) }
    }
}

// MARK: - C-ABI Entry Points (Called by WinUI 3 Host on DispatcherQueue UI Thread)

private func allocateWinUICString(_ string: String) -> UnsafeMutablePointer<CChar> {
    let utf8 = Array(string.utf8CString)
    let buffer = UnsafeMutablePointer<CChar>.allocate(capacity: utf8.count)
    buffer.initialize(from: utf8, count: utf8.count)
    return buffer
}

/// The app's accent for the WinUI host, as `{"light":"#AARRGGBB","dark":"#AARRGGBB"}`, from
/// the `AccentColor` color set as on Apple platforms (the dark variant falls back to the
/// light one). Nil when the app has none: the host keeps the Windows accent.
package func winUIAccentColorsJSON(bundle: Bundle? = Bundle.main) -> String? {
    guard let accent = TepAssetCatalog.resolveColorAppearances(named: "AccentColor", bundle: bundle) else {
        return nil
    }
    let light = WinUI3StyleRenderer.fluentColorHex(accent.light)
    let dark = WinUI3StyleRenderer.fluentColorHex(accent.dark ?? accent.light)
    return "{\"light\":\"\(light)\",\"dark\":\"\(dark)\"}"
}

@_cdecl("tepui_winui_accent_colors")
public func tepui_winui_accent_colors() -> UnsafeMutablePointer<CChar>? {
    winUIAccentColorsJSON().map(allocateWinUICString)
}

@_cdecl("tepui_winui_abi_version")
public func tepui_winui_abi_version() -> UInt32 {
    TepWinUIABI.version
}

@_cdecl("tepui_winui_drain_batch")
public func tepui_winui_drain_batch(_ sessionID: UInt64) -> UnsafeMutablePointer<CChar>? {
    let json: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.drainBatchJSON(sessionID: sessionID)
    } ?? nil
    return json.map(allocateWinUICString)
}

@_cdecl("tepui_winui_dispatch_event")
public func tepui_winui_dispatch_event(
    _ sessionID: UInt64,
    _ eventJSON: UnsafePointer<CChar>?
) -> UnsafeMutablePointer<CChar>? {
    guard let eventJSON else { return nil }
    let jsonStr = String(cString: eventJSON)
    let diff: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.dispatchEventJSON(
            sessionID: sessionID,
            eventJSON: jsonStr
        )
    } ?? nil
    return diff.map(allocateWinUICString)
}

@_cdecl("tepui_winui_set_accessibility")
public func tepui_winui_set_accessibility(_ settings: Int32) {
    let percent = settings >> 8
    _ = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.setAccessibility(
            AccessibilitySettings(rawValue: settings & 0xFF),
            textSize: DynamicTypeSize(textScale: percent > 0 ? Double(percent) / 100 : 1)
        )
    }
}

@_cdecl("tepui_winui_set_text_measurer")
public func tepui_winui_set_text_measurer(_ measurer: (@convention(c) (UnsafePointer<CChar>?) -> Void)?) {
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.setTextMeasurer(measurer) }
}

@_cdecl("tepui_winui_answer_text")
public func tepui_winui_answer_text(_ layout: UnsafePointer<CChar>?) {
    guard let layout else { return }
    let answer = String(cString: layout)
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.textAnswer = answer }
}

@_cdecl("tepui_winui_set_picture_drawer")
public func tepui_winui_set_picture_drawer(_ drawer: (@convention(c) (UInt64, Double, Double, Double) -> Void)?) {
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.setPictureDrawer(drawer) }
}

@_cdecl("tepui_winui_answer_picture")
public func tepui_winui_answer_picture(_ rgba: UnsafePointer<UInt8>?, _ width: Int32, _ height: Int32) {
    guard let rgba, width > 0, height > 0 else { return }
    let picture = _ViewPicture(rgba: Data(bytes: rgba, count: Int(width) * Int(height) * 4), width: Int(width), height: Int(height))
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.pictureAnswer = picture }
}

@_cdecl("tepui_winui_set_color_scheme")
public func tepui_winui_set_color_scheme(
    _ sessionID: UInt64,
    _ isDark: Int32
) -> UnsafeMutablePointer<CChar>? {
    let diff: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.setColorSchemeJSON(
            sessionID: sessionID,
            isDark: isDark != 0
        )
    } ?? nil
    return diff.map(allocateWinUICString)
}

@_cdecl("tepui_winui_set_viewport_size")
public func tepui_winui_set_viewport_size(
    _ sessionID: UInt64,
    _ width: Double,
    _ height: Double
) -> UnsafeMutablePointer<CChar>? {
    let diff: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.setViewportSizeJSON(
            sessionID: sessionID,
            width: width,
            height: height
        )
    } ?? nil
    return diff.map(allocateWinUICString)
}

@_cdecl("tepui_winui_set_scene_phase")
public func tepui_winui_set_scene_phase(
    _ sessionID: UInt64,
    _ phase: Int32
) -> UnsafeMutablePointer<CChar>? {
    let diff: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.setScenePhaseJSON(
            sessionID: sessionID,
            phase: phase == 0 ? .background : phase == 1 ? .inactive : .active
        )
    } ?? nil
    return diff.map(allocateWinUICString)
}

/// Tells which window people work in. Every window is told when that changes, also when it is another program's.
@_cdecl("tepui_winui_set_window_active")
public func tepui_winui_set_window_active(_ sessionID: UInt64, _ isActive: Int32) -> UnsafeMutablePointer<CChar>? {
    let diff: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.setWindowActiveJSON(sessionID: sessionID, isActive: isActive != 0)
    } ?? nil
    return diff.map(allocateWinUICString)
}

@_cdecl("tepui_winui_destroy_session")
public func tepui_winui_destroy_session(_ sessionID: UInt64) {
    _ = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.destroySession(id: sessionID)
    }
    // Foundation on Windows writes UserDefaults to disk only when synchronized, not at exit:
    // a closing window keeps what the app stored there directly.
    UserDefaults.standard.synchronize()
}

@_cdecl("tepui_winui_string_free")
public func tepui_winui_string_free(_ ptr: UnsafeMutablePointer<CChar>?) {
    ptr?.deallocate()
}

@_cdecl("tepui_winui_set_wakeup_callback")
public func tepui_winui_set_wakeup_callback(
    _ callback: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?,
    _ userdata: UnsafeMutableRawPointer?
) {
    TepUIThread.setWakeupCallback(callback, userdata: userdata)
}

@_cdecl("tepui_winui_create_registered_app_session")
public func tepui_winui_create_registered_app_session() -> UInt64 {
    TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.createRegisteredAppSession()
    } ?? 0
}

@_cdecl("tepui_winui_deliver_open_url")
public func tepui_winui_deliver_open_url(_ url: UnsafePointer<CChar>?) {
    guard let url = url.flatMap({ URL(string: String(cString: $0)) }) else { return }
    _ = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.deliverOpenURL(url)
    }
}

@_cdecl("tepui_winui_answer_files")
public func tepui_winui_answer_files(_ answerJSON: UnsafePointer<CChar>?) {
    guard let json = answerJSON.map({ String(cString: $0) }) else { return }
    _ = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.answerFiles(json: json)
    }
}

@_cdecl("tepui_winui_can_close")
public func tepui_winui_can_close(_ sessionID: UInt64) -> Int32 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.canClose(sessionID: sessionID) ? 1 : 0 } ?? 1
}

/// A sound came to its end, or couldn't be played (`isWhole` = 0).
@_cdecl("tepui_winui_sound_ended")
public func tepui_winui_sound_ended(_ id: UInt64, _ isWhole: Int32) {
    _ = TepUIThread.withUIThread { TepPlatformSounds.finished(id, isWhole: isWhole != 0) }
}

/// Before Windows ends the app: keeps the unsaved changes of its documents for the next start.
/// `access`: 0 if the app hasn't asked yet, 1 for no, 2 for yes.
@_cdecl("tepui_winui_set_notification_access")
public func tepui_winui_set_notification_access(_ access: Int32, _ isActive: Int32) {
    _ = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.hostTells(
            notifications: access == 2 ? .authorized : access == 1 ? .denied : .notDetermined, isActive: isActive != 0
        )
    }
}

/// The time of a planned notification has come (`isDue`), or the person opened one or chose an action.
@_cdecl("tepui_winui_notification_event")
public func tepui_winui_notification_event(
    _ id: UnsafePointer<CChar>?, _ isDue: Int32, _ action: UnsafePointer<CChar>?, _ text: UnsafePointer<CChar>?
) {
    guard let id = id.map({ String(cString: $0) }) else { return }
    let (action, text) = (action.map { String(cString: $0) }, text.map { String(cString: $0) })
    _ = TepUIThread.withUIThread { TepPlatformNotifications.send(isDue != 0 ? .due(id) : .answered(id, action: action, text: text)) }
}

@_cdecl("tepui_winui_session_ends")
public func tepui_winui_session_ends() {
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.keepDrafts() }
}

/// Whether something moves, so that the host should call `tepui_winui_show_frame` for each frame of the display.
@_cdecl("tepui_winui_wants_frames")
public func tepui_winui_wants_frames(_ sessionID: UInt64) -> Int32 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.wantsFrames(sessionID: sessionID) ? 1 : 0 } ?? 0
}

@_cdecl("tepui_winui_show_frame")
public func tepui_winui_show_frame(_ sessionID: UInt64) -> UnsafeMutablePointer<CChar>? {
    let diff: String? = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.showFrameJSON(sessionID: sessionID) } ?? nil
    return diff.map(allocateWinUICString)
}

@_cdecl("tepui_winui_set_resizing")
public func tepui_winui_set_resizing(_ sessionID: UInt64, _ isResizing: Int32) {
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.setResizing(sessionID: sessionID, isResizing != 0) }
}

/// Asks the window's scene how large the window starts, and where. `values` has the usual width and
/// height, the display's, the work area's x, y, width and height, and how much wider and higher the
/// window is than its content. The answer goes into the first four: width, height, x and y, each NaN if
/// the scene doesn't say. Then come the side of another window where it goes and the session of that one: 0 leading,
/// 1 trailing, 2 above, 3 below, 4 in its place. `measure` changes the width and height it is given, where a negative one
/// means any, to those that the content takes.
@_cdecl("tepui_winui_place")
public func tepui_winui_place(
    _ sessionID: UInt64, _ values: UnsafeMutablePointer<Double>,
    _ measure: @convention(c) (UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>) -> Void
) {
    nonisolated(unsafe) let (values, measure) = (values, measure)
    _ = TepUIThread.withUIThread {
        let display = DisplayProxy(
            bounds: CGRect(x: 0, y: 0, width: values[2], height: values[3]), visibleRect: CGRect(x: values[4], y: values[5], width: values[6], height: values[7]))
        let placed = TepWinUISessionRegistry.shared.placed(
            sessionID: sessionID, default: CGSize(width: values[0], height: values[1]), frame: CGSize(width: values[8], height: values[9]), display: display
        ) { proposal in
            var width = proposal.width.map { Double($0) } ?? -1, height = proposal.height.map { Double($0) } ?? -1
            measure(&width, &height)
            return CGSize(width: width, height: height)
        }
        for (index, value) in [placed.size?.width, placed.size?.height, placed.x, placed.y].enumerated() {
            values[index] = value.map { Double($0) } ?? .nan
        }
        let beside = TepWinUISessionRegistry.shared.placedBeside(sessionID: sessionID)
        (values[4], values[5]) = (beside.map { Double($0.side) } ?? .nan, beside.map { Double($0.sessionID) } ?? .nan)
    }
}

/// Where the person left the window: x and y in pixels, width and height in points, and 1 if it was maximized. 0 if
/// it was never moved or resized, or doesn't keep that.
@_cdecl("tepui_winui_kept_frame")
public func tepui_winui_kept_frame(_ sessionID: UInt64, _ values: UnsafeMutablePointer<Double>) -> Int32 {
    let kept: TepWinUISessionRegistry.WindowFrame? = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.keptFrame(sessionID: sessionID) } ?? nil
    guard let frame = kept else { return 0 }
    for (index, value) in [frame.x, frame.y, frame.width, frame.height, frame.isMaximized ? 1 : 0].enumerated() { values[index] = value }
    return 1
}

@_cdecl("tepui_winui_keep_frame")
public func tepui_winui_keep_frame(_ sessionID: UInt64, _ x: Double, _ y: Double, _ width: Double, _ height: Double, _ isMaximized: Int32) {
    let frame = TepWinUISessionRegistry.WindowFrame(x: x, y: y, width: width, height: height, isMaximized: isMaximized != 0)
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.keep(frame, sessionID: sessionID) }
}

/// Fills `target` with the pixels of an image that a widget shows: blue, green, red and alpha, which the colors are
/// multiplied by. 0 if the widget doesn't show it any more, or it has another size.
@_cdecl("tepui_winui_copy_pixels")
public func tepui_winui_copy_pixels(_ sessionID: UInt64, _ handle: UInt64, _ number: UInt64, _ target: UnsafeMutablePointer<UInt8>, _ count: Int32) -> Int32 {
    nonisolated(unsafe) let target = UnsafeMutableBufferPointer(start: target, count: Int(max(count, 0)))
    let isCopied: Bool? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.copyPixels(sessionID: sessionID, handle: handle, number: number, to: target)
    }
    return isCopied == true ? 1 : 0
}

/// After a `dragBegan` event: the text to drag, or null not to.
@_cdecl("tepui_winui_dragged_text")
public func tepui_winui_dragged_text(_ sessionID: UInt64) -> UnsafeMutablePointer<CChar>? {
    let text: String? = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.draggedText(sessionID: sessionID) } ?? nil
    return text.map(allocateWinUICString)
}

/// After a `dragBegan` event: a session with the app's own picture of what is dragged, or 0 for the view itself.
@_cdecl("tepui_winui_drag_preview_session")
public func tepui_winui_drag_preview_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createDragPreviewSession() } ?? 0
}

/// Whether the view under the pointer doesn't want what is dragged over it.
@_cdecl("tepui_winui_drop_is_refused")
public func tepui_winui_drop_is_refused() -> Int32 {
    TepUIThread.withUIThread { _DragCenter.isRefused ? 1 : 0 } ?? 0
}

@_cdecl("tepui_winui_enable_multi_window")
public func tepui_winui_enable_multi_window() {
    _ = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.installMultiWindowHooks()
        TepWinUISessionRegistry.shared.installApplicationHooks()
    }
}

/// The host has the system's share window. Before the first session is made, as each takes it over then.
@_cdecl("tepui_winui_enable_sharing")
public func tepui_winui_enable_sharing() {
    _ = TepUIThread.withUIThread { TepWinUISessionRegistry.shared.hasShareWindow = true }
}

@_cdecl("tepui_winui_pop_window_command")
public func tepui_winui_pop_window_command() -> UnsafeMutablePointer<CChar>? {
    let json: String? = TepUIThread.withUIThread {
        TepWinUISessionRegistry.shared.popWindowCommandJSON()
    } ?? nil
    return json.map(allocateWinUICString)
}
