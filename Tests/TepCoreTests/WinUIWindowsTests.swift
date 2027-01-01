import Foundation
import Testing
@testable import TepCore
@testable import TepWinUI

/// What the Windows host is told about the app's windows.
@MainActor
@Suite("Windows of the WinUI host")
struct WinUIWindowsTests {
    private struct Command: Decodable {
        struct State: Decodable {
            var canClose, canMinimize, canResize, staysAboveMainWindow, movesByBackground, fitsContent: Bool
        }
        var action: String
        var id: String
        var sessionID: UInt64?
        var window: State?
        var isLikeMain: Bool?
    }

    @MainActor private final class Host {
        let registry = TepWinUISessionRegistry()
        private(set) var main: UInt64 = 0

        init<A: App>(_ app: A, sceneStorage: @escaping @MainActor (String) -> any PreferencesStore = { _ in InMemoryPreferencesStore() }) {
            registry.wakeHosts = {}
            registry.sceneStorage = sceneStorage
            registry.installMultiWindowHooks()
            main = registry.createAppSession(app)
        }

        func commands() throws -> [Command] {
            var commands: [Command] = []
            while let json = registry.popWindowCommandJSON() { commands.append(try JSONDecoder().decode(Command.self, from: Data(json.utf8))) }
            return commands
        }

        func end() {
            for id in 1...20 { registry.destroySession(id: UInt64(id)) }
            TepPlatformWindowManager.shared.reset()
            TepPlatformURLOpener.handler = nil
        }
    }

    @MainActor private final class Shared {
        static var open: OpenWindowAction?
        static var push: PushWindowAction?
        static var dismiss: DismissWindowAction?
        static var asks = false
    }

    private struct Main: View {
        @Environment(\.openWindow) private var openWindow
        @Environment(\.pushWindow) private var pushWindow
        @Environment(\.dismissWindow) private var dismissWindow
        var body: some View {
            Text("Main").onAppear { (Shared.open, Shared.push, Shared.dismiss) = (openWindow, pushWindow, dismissWindow) }
        }
    }

    private struct ProjectsApp: App {
        var body: some Scene {
            WindowGroup("Main", id: "main") { Main() }
            Window("Fixed", id: "fixed") {
                Text("Fixed").windowDismissBehavior(.disabled).windowMinimizeBehavior(.disabled).windowResizeBehavior(.disabled)
            }
            .windowBackgroundDragBehavior(.enabled)
            Window("Small", id: "small") { Text("Small") }.windowResizability(.contentSize)
            UtilityWindow("Tools", id: "tools") { Text("Tools") }
        }
    }

    private struct SingleApp: App {
        var body: some Scene {
            Window("Main", id: "main") { Main() }
            Window("Other", id: "other") { Text("Other") }
        }
    }

    @MainActor private final class Evaluations {
        static var ofReader = 0, ofChild = 0
        static var openURL: OpenURLAction?
    }

    private struct SizeReader: View {
        @Environment(\.viewportSize) private var size
        var body: some View {
            let _ = size
            let _ = Evaluations.ofReader += 1
            Child().environment(\.lineLimit, 2)
        }
    }

    private struct Child: View {
        @Environment(\.openURL) private var openURL
        var body: some View {
            let _ = Evaluations.ofChild += 1
            let _ = Evaluations.openURL = openURL
            Text("Child")
        }
    }

    private struct SizeApp: App {
        var body: some Scene { WindowGroup("Main", id: "main") { SizeReader() } }
    }

    @Test("A new size leaves views alone that don't read it, and links still go to the host")
    func sizesAndLinks() throws {
        let host = Host(SizeApp())
        defer { host.end() }
        _ = host.registry.setViewportSizeJSON(sessionID: host.main, width: 900, height: 700)
        (Evaluations.ofReader, Evaluations.ofChild) = (0, 0)
        _ = host.registry.setViewportSizeJSON(sessionID: host.main, width: 920, height: 700)
        #expect(Evaluations.ofReader > 0)
        #expect(Evaluations.ofChild == 0)

        while host.registry.popWindowCommandJSON() != nil {}
        var wasOpened: Bool?
        let openURL = try #require(Evaluations.openURL)
        openURL(URL(string: "https://a.example")!) { wasOpened = $0 }
        #expect(wasOpened == true)
        #expect(host.registry.popWindowCommandJSON()?.contains("a.example") == true)
    }

    private struct LaunchesApp: App {
        static var seen: [String] = []
        struct Launches: View {
            let window: String
            @SceneStorage("launches") private var launches = 0
            @Environment(\.openWindow) private var openWindow
            var body: some View {
                Text("Launches \(launches)").onAppear {
                    LaunchesApp.seen.append("\(window) \(launches)")
                    launches += 1
                    if window == "main" { openWindow(id: "other") }
                }
            }
        }
        var body: some Scene {
            WindowGroup { Launches(window: "main") }
            Window("Other", id: "other") { Launches(window: "other") }
        }
    }

    @Test("@SceneStorage of each window is there again after the app quits")
    func sceneStorage() {
        LaunchesApp.seen = []
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("tepui-scenes-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        for _ in 0..<2 {
            Host(LaunchesApp()) { window in
                FilePreferencesStore(fileURL: TepWinUISessionRegistry.sceneStorageFile(
                    window: window, application: "app.exe", environment: ["LOCALAPPDATA": folder.path]
                ))
            }.end()
        }
        #expect(LaunchesApp.seen == ["main 0", "other 0", "main 1", "other 1"])
    }

    @Test("A window keeps how the person left it for the next launch, but not with .restorationBehavior(.disabled)")
    func keptFrames() throws {
        struct FramesApp: App {
            var body: some Scene {
                WindowGroup { Main() }
                Window("Fresh", id: "fresh") { Text("Fresh") }.restorationBehavior(.disabled)
            }
        }
        var stores: [String: InMemoryPreferencesStore] = [:]
        let left = TepWinUISessionRegistry.WindowFrame(x: -1200, y: 40.5, width: 800, height: 600, isMaximized: true)
        for launch in 0..<2 {
            let host = Host(FramesApp()) { window in
                if stores[window] == nil { stores[window] = InMemoryPreferencesStore() }
                return stores[window]!
            }
            defer { host.end() }
            _ = try host.commands()
            Shared.open?(id: "fresh")
            let fresh = try #require(try host.commands().first { $0.action == "open" && $0.id == "fresh" }?.sessionID)
            #expect(host.registry.keptFrame(sessionID: host.main) == (launch == 0 ? nil : left))
            #expect(host.registry.keptFrame(sessionID: fresh) == nil)
            host.registry.keep(left, sessionID: host.main)
            host.registry.keep(left, sessionID: fresh)
        }
        #expect(TepWinUISessionRegistry.WindowFrame("1 2 0 4 0") == nil && TepWinUISessionRegistry.WindowFrame("1 2 3") == nil)
    }

    @Test("In an app whose language is written from right to left, every view of the window is told so", arguments: [true, false])
    func language(isRightToLeft: Bool) throws {
        let registry = TepWinUISessionRegistry()
        registry.isRightToLeft = { isRightToLeft }
        let id = registry.createSession { HStack { Text("first") } }
        defer { registry.destroySession(id: id) }
        let batch = try #require(registry.drainBatchJSON(sessionID: id))
        #expect(batch.contains(#""layoutDirection":"rightToLeft""#) == isRightToLeft)
    }

    @Test("The host hears which view should have the screen reader's focus, and in which order views are read")
    func readingOrder() throws {
        struct Note: View {
            @AccessibilityFocusState private var isRead: Bool
            var body: some View { Text("note").accessibilityFocused($isRead).accessibilitySortPriority(2) }
        }
        let registry = TepWinUISessionRegistry()
        let id = registry.createSession { Note() }
        defer { registry.destroySession(id: id) }
        let batch = try #require(registry.drainBatchJSON(sessionID: id))
        #expect(batch.contains(#""accessibilityActions":["focus:false"]"#))
        #expect(batch.contains(#""accessibilitySortPriority":2"#))
    }

    @Test("Each window has a file of its own for @SceneStorage, whatever is in its name")
    func sceneStorageFiles() {
        let file = { TepWinUISessionRegistry.sceneStorageFile(window: $0, application: "app.exe", environment: ["LOCALAPPDATA": "/data"]) }
        #expect(file("main").path.hasSuffix("/data/app.exe.scenes/main.json"))
        #expect(TepWinUISessionRegistry.draftsFolder(application: "app.exe", environment: ["LOCALAPPDATA": "/data"]).path.hasSuffix("/data/app.exe.drafts"))
        let long = #"window note "/a folder/"# + String(repeating: "\u{e9}", count: 300)
        let names = ["main", "window main", #"window note "a/b:c""#, long, long + "2"].map { file($0).lastPathComponent }
        #expect(Set(names).count == 5)
        #expect(names.allSatisfy { $0.count <= 255 && !$0.contains(":") })
    }

    @Test("What a window lets people do is said after the window is opened")
    func limits() throws {
        let host = Host(ProjectsApp())
        defer { host.end() }
        _ = try host.commands()
        Shared.open?(id: "fixed")
        Shared.open?(id: "small")
        Shared.open?(id: "tools")
        let commands = try host.commands()
        func state(_ id: String) throws -> Command.State {
            let open = try #require(commands.firstIndex { $0.action == "open" && $0.id == id })
            let last = try #require(commands.lastIndex { $0.action == "window" && $0.sessionID == commands[open].sessionID })
            #expect(open < last)
            return try #require(commands[last].window)
        }
        let fixed = try state("fixed")
        #expect(!fixed.canClose && !fixed.canMinimize && !fixed.canResize && fixed.movesByBackground && !fixed.staysAboveMainWindow && !fixed.fitsContent)
        let small = try state("small")
        #expect(small.canClose && small.canResize && small.fitsContent)
        #expect(try state("tools").staysAboveMainWindow)
    }

    @Test("A pushed window hides the one it came from until it closes")
    func push() throws {
        let host = Host(ProjectsApp())
        defer { host.end() }
        _ = try host.commands()
        Shared.push?(id: "small")
        let pushed = try host.commands()
        let opened = try #require(pushed.first { $0.action == "open" }?.sessionID)
        #expect(pushed.filter { $0.sessionID == host.main }.map(\.action) == ["hide"])
        // The person closes it.
        #expect(host.registry.canClose(sessionID: opened))
        host.registry.destroySession(id: opened)
        #expect(try host.commands().map(\.action) == ["show"])
        // It opens again, as it is not taken for open.
        Shared.open?(id: "small")
        #expect(try host.commands().first { $0.action == "open" }?.sessionID != opened)
    }

    @Test("The app closes its main window; tools don't keep it going, but other windows do")
    func closing() throws {
        let host = Host(ProjectsApp())
        defer { host.end() }
        Shared.open?(id: "tools")
        Shared.open?(id: "small")
        let opened = try host.commands().filter { $0.action == "open" }.compactMap(\.sessionID)
        try #require(opened.count == 2)
        Shared.dismiss?()
        #expect(try host.commands().map { "\($0.action) \($0.sessionID ?? 0)" } == ["hide \(host.main)"])
        host.registry.destroySession(id: opened[1])
        #expect(try host.commands().filter { $0.action == "close" }.map(\.sessionID) == [host.main, opened[0]])
    }

    private struct CountingApp: App {
        @MainActor final class Log { var starts = 0, ends = 0, isGone = false }
        @MainActor static var log = Log()
        /// Lives as long as the app's state does.
        @MainActor final class Model { deinit { MainActor.assumeIsolated { CountingApp.log.isGone = true } } }
        @State private var model = Model()
        struct Page: View {
            let model: Model
            var body: some View {
                Main().onAppear { CountingApp.log.starts += 1 }.onDisappear { CountingApp.log.ends += 1 }
            }
        }
        var body: some Scene {
            WindowGroup("Main", id: "main") { Page(model: model) }
            Window("Other", id: "other") { Text("Other") }
            Window("Third", id: "third") { Text("Third") }
        }
    }

    @Test("The app and what opens its windows outlive its first window, whose views go")
    func mainWindowGoesFirst() throws {
        CountingApp.log = CountingApp.Log()
        let log = CountingApp.log
        let host = Host(CountingApp())
        defer { host.end() }
        let registry = host.registry
        Shared.open?(id: "other")
        let other = try #require(try host.commands().first { $0.action == "open" }?.sessionID)
        // The person closes it.
        #expect(!registry.canClose(sessionID: host.main))
        #expect(try host.commands().map(\.action) == ["hide"])
        _ = registry.drainBatchJSON(sessionID: host.main)
        #expect(log.starts == 1 && log.ends == 1 && !log.isGone)
        // Another window still opens others, the first scene's too.
        Shared.open?(id: "third")
        let openedThird = try #require(try host.commands().first { $0.action == "open" }), third = try #require(openedThird.sessionID)
        #expect(openedThird.isLikeMain == nil)
        Shared.open?(id: "main")
        let opened = try #require(try host.commands().first { $0.action == "open" }), again = try #require(opened.sessionID)
        #expect(opened.isLikeMain == true && again != host.main && log.starts == 2 && !log.isGone)
        // It ends with the last window.
        for id in [other, third] {
            #expect(registry.canClose(sessionID: id))
            registry.destroySession(id: id)
        }
        #expect(try host.commands().isEmpty)
        #expect(registry.canClose(sessionID: again))
        registry.destroySession(id: again)
        #expect(try host.commands().map { "\($0.action) \($0.sessionID ?? 0)" } == ["close \(host.main)"])
        registry.destroySession(id: host.main)
        #expect(log.isGone)
    }

    @Test("An app whose first scene is a Window ends with it")
    func single() throws {
        let host = Host(SingleApp())
        defer { host.end() }
        Shared.open?(id: "other")
        let opened = try #require(try host.commands().first { $0.action == "open" }?.sessionID)
        host.registry.destroySession(id: host.main)
        #expect(try host.commands().filter { $0.action == "close" }.map(\.sessionID) == [opened])
    }

    private struct AskingApp: App {
        struct Page: View {
            @State private var asks = true
            var body: some View {
                Text("Page").dismissalConfirmationDialog("Close?", shouldPresent: asks) { Button("Yes") { asks = false } }
            }
        }
        var body: some Scene {
            WindowGroup("Main", id: "main") { Main() }
            Window("Page", id: "page") { Page() }
        }
    }

    @Test("A window that asks first stays when the app dismisses it")
    func asking() throws {
        let host = Host(AskingApp())
        defer { host.end() }
        Shared.open?(id: "page")
        let opened = try #require(try host.commands().first { $0.action == "open" }?.sessionID)
        Shared.dismiss?(id: "page")
        #expect(try host.commands().allSatisfy { $0.action != "dismiss" && $0.action != "close" })
        #expect(host.registry.session(id: opened) != nil)
    }

    private struct SizedApp: App {
        var body: some Scene {
            Window("Help", id: "help") { Text("Help") }.defaultSize(width: 300, height: 200)
            WindowGroup { Text("Main") }.defaultSize(width: 1000, height: 700)
        }
    }

    private struct HighApp: App {
        var body: some Scene {
            WindowGroup { Text("Main") }.defaultSize(width: 1000, height: 700)
                .defaultWindowPlacement { _, _ in WindowPlacement(height: 500) }
        }
    }

    @Test("The main window starts at its scene's size, not at the host's")
    func mainSize() {
        func size(_ app: some App) -> CGSize? {
            let host = Host(app)
            defer { host.end() }
            let display = DisplayProxy(bounds: CGRect(x: 0, y: 0, width: 1920, height: 1080), visibleRect: CGRect(x: 0, y: 0, width: 1920, height: 1040))
            return host.registry.placed(sessionID: host.main, default: CGSize(width: 640, height: 480), frame: .zero, display: display) { _ in .zero }.size
        }
        #expect(size(SizedApp()) == CGSize(width: 1000, height: 700))
        #expect(size(HighApp()) == CGSize(width: 1000, height: 500))
        #expect(size(PlainApp()) == nil)
    }

    private struct PlainApp: App {
        var body: some Scene { WindowGroup { Text("Main") } }
    }

    private struct ResizeApp: App {
        static let log = Log()
        @MainActor final class Log { var lines: [Bool] = [] }
        var body: some Scene {
            WindowGroup { Text("Main").onInteractiveResizeChange { Self.log.lines.append($0) } }
                .defaultWindowPlacement { content, context in
                    let size = content.sizeThatFits(ProposedViewSize(width: 200, height: nil))
                    return WindowPlacement(.trailing, width: size.width + 10, height: context.defaultDisplay.visibleRect.height / 2)
                }
        }
    }

    @Test("Resizing is told as it starts and stops, and a scene's size is asked for")
    func resizing() {
        let host = Host(ResizeApp())
        defer { host.end() }
        host.registry.setResizing(sessionID: host.main, true)
        host.registry.setResizing(sessionID: host.main, false)
        #expect(ResizeApp.log.lines == [true, false])
        let display = DisplayProxy(bounds: CGRect(x: 0, y: 0, width: 1280, height: 800), visibleRect: CGRect(x: 0, y: 0, width: 1280, height: 760))
        var asked: [ProposedViewSize] = []
        let placed = host.registry.placed(sessionID: host.main, default: CGSize(width: 640, height: 480), frame: .zero, display: display) {
            asked.append($0)
            return CGSize(width: 150, height: 40)
        }
        #expect(placed.size == CGSize(width: 160, height: 380) && placed.x == 1120 && placed.y == 190)
        #expect(asked == [ProposedViewSize(width: 200, height: nil)])
    }
}

#if os(Windows)
import WinSDK

@Suite("Images on the Windows clipboard")
struct WindowsClipboardTests {
    /// A bitmap as programs put it on the clipboard: a header, then `rest`.
    private func bitmap(_ width: Int32, _ height: Int32, bits: UInt16, compression: Int32 = 0, _ rest: [UInt8]) -> [UInt8] {
        var header = BITMAPINFOHEADER()
        header.biSize = DWORD(MemoryLayout<BITMAPINFOHEADER>.size)
        (header.biWidth, header.biHeight, header.biPlanes, header.biBitCount) = (width, height, 1, bits)
        header.biCompression = DWORD(compression)
        return withUnsafeBytes(of: header) { [UInt8]($0) } + rest
    }

    /// What `pixels`, in red, green, blue and alpha, are as a PNG file.
    private func png(_ width: Int, _ pixels: [UInt8]) -> Data? {
        TepRasterImageEncoder.encodePNG(rgba: Data(pixels), width: width, height: pixels.count / 4 / width)
    }

    @Test("A bitmap that another program copied is read whatever its kind")
    func bitmaps() {
        func read(_ bytes: [UInt8]) -> Data? { bytes.withUnsafeBytes { WindowsClipboard.pngFile(ofBitmap: $0) } }
        let redOverBlue = png(1, [255, 0, 0, 255, 0, 0, 255, 255])
        // The rows of most start at the bottom, and each takes a multiple of four bytes.
        #expect(read(bitmap(1, 2, bits: 24, [255, 0, 0, 9, 0, 0, 255, 9])) == redOverBlue)
        #expect(read(bitmap(1, -2, bits: 32, [0, 0, 255, 0, 255, 0, 0, 0])) == redOverBlue)
        // With masks that swap red and blue.
        let masks: [UInt8] = [0xFF, 0, 0, 0, 0, 0xFF, 0, 0, 0, 0, 0xFF, 0]
        #expect(read(bitmap(1, -2, bits: 32, compression: 3, masks + [255, 0, 0, 0, 0, 0, 255, 0])) == redOverBlue)
        // With a palette of two colors.
        #expect(read(bitmap(2, 1, bits: 1, [0, 0, 255, 0, 255, 0, 0, 0] + [0b0100_0000, 0, 0, 0])) == png(2, [255, 0, 0, 255, 0, 0, 255, 255]))
    }

    @Test("What says that it is a bitmap and isn't is left alone")
    func brokenBitmaps() {
        func read(_ bytes: [UInt8]) -> Data? { bytes.withUnsafeBytes { WindowsClipboard.pngFile(ofBitmap: $0) } }
        let good = bitmap(1, 2, bits: 24, [255, 0, 0, 9, 0, 0, 255, 9])
        #expect(read(good) != nil)
        #expect(read([]) == nil && read(Array(good.dropLast())) == nil && read(Array(good.prefix(20))) == nil)
        #expect(read(bitmap(1, Int32.min, bits: 24, [])) == nil)
        #expect(read(bitmap(Int32.max, Int32.max, bits: 32, [])) == nil)
        #expect(read(bitmap(-1, 1, bits: 32, [0, 0, 0, 0])) == nil)
        #expect(read(bitmap(1, 1, bits: 8, compression: 1, [UInt8](repeating: 0, count: 2000))) == nil)
        var manyColors = good
        manyColors.replaceSubrange(32..<36, with: [255, 255, 255, 255])
        #expect(read(manyColors) == nil)
    }

    @Test("A PNG file is read up to its end")
    func files() throws {
        let file = try #require(png(1, [255, 0, 0, 255]))
        func read(_ bytes: [UInt8]) -> Data? { bytes.withUnsafeBytes { WindowsClipboard.pngFile(at: $0) } }
        #expect(read([UInt8](file)) == file)
        #expect(read([UInt8](file) + [0, 0, 0, 0, 0, 0, 0]) == file)
        #expect(read([UInt8](file.dropLast())) == nil && read(Array("no".utf8)) == nil)
    }

    @Test("A GIF file is read up to its end")
    func animations() {
        func read(_ bytes: [UInt8]) -> Data? { bytes.withUnsafeBytes { WindowsClipboard.gifFile(at: $0) } }
        let file = Array("GIF89a".utf8) + [1, 0, 0x3B]
        #expect(read(file) == Data(file) && read(file + [0, 0, 0]) == Data(file))
        #expect(read(file.dropLast()) == nil && read([]) == nil && read([0, 0x3B]) == nil)
    }

    @Test("Of copied HTML, only the part that was copied is read")
    func pages() {
        func read(_ text: String) -> String? { Array(text.utf8).withUnsafeBytes { WindowsClipboard.fragment(ofHTML: $0) } }
        /// The page as browsers write it, with the offsets of the part in it.
        func page(_ part: String, moved: Int = 0) -> String {
            let (before, after) = ("<html><body>\r\n<!--StartFragment-->", "<!--EndFragment-->\r\n</body></html>\0")
            func header(_ start: Int, _ end: Int) -> String {
                "Version:0.9\r\nStartHTML:-1\r\nEndHTML:-1\r\nStartFragment:" + String(1_000_000 + start).dropFirst() + "\r\nEndFragment:"
                    + String(1_000_000 + end).dropFirst() + "\r\n"
            }
            let start = header(0, 0).utf8.count + before.utf8.count
            return header(start, start + part.utf8.count + moved) + before + part + after
        }
        let image = "<img src=\"https://example.com/ä.gif\" alt=\"StartFragment:1\">"
        #expect(read(page(image)) == image && read(page("")) == "")
        #expect(read(page(image, moved: 5000)) == nil && read(page("", moved: -1)) == nil)
        #expect(read("") == nil && read(image) == nil && read("StartFragment:x\nEndFragment:1\n") == nil)
    }

    @Test("Copied files are read with all their letters")
    func copiedFiles() {
        func read(_ bytes: [UInt8]) -> [String]? { bytes.withUnsafeBytes { WindowsClipboard.paths(inDrop: $0) } }
        func drop(_ names: String, start: UInt32 = 20, isWide: Bool = true) -> [UInt8] {
            withUnsafeBytes(of: start.littleEndian) { [UInt8]($0) } + [UInt8](repeating: 0, count: 12) + [isWide ? 1 : 0, 0, 0, 0]
                + names.utf16.flatMap { [UInt8($0 & 0xFF), UInt8($0 >> 8)] }
        }
        #expect(read(drop("C:\\ä 🌍.gif\0C:\\b.png\0\0rest")) == ["C:\\ä 🌍.gif", "C:\\b.png"])
        #expect(read(drop("C:\\a.gif")) == ["C:\\a.gif"] && read(drop("\0\0")) == [])
        #expect(read(drop("C:\\a.gif\0\0", start: 9999)) == nil && read(drop("C:\\a.gif\0\0", start: 4)) == nil)
        #expect(read(drop("a", isWide: false)) == nil && read([1, 2, 3]) == nil)
    }
}
#endif
