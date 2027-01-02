import Foundation
import Testing
@testable import TepAuthenticationServices
@testable import TepCore

@MainActor
@Suite("Sign-in through the browser", .serialized, .ownWindows)
final class TepAuthenticationServicesTests {
    private var opened: [URL] = []
    private var answers: [String] = []
    private let before = TepPlatformURLOpener.handler
    private let page = URL(string: "https://example.com/login")!

    init() { TepPlatformURLOpener.handler = { [unowned self] in opened.append($0); return true } }
    isolated deinit { TepPlatformURLOpener.handler = before }

    private func session(_ scheme: String? = "myapp") -> ASWebAuthenticationSession {
        ASWebAuthenticationSession(url: page, callbackURLScheme: scheme) { [unowned self] link, error in
            switch error {
            case ASWebAuthenticationSessionError.canceledLogin?: answers.append("canceled")
            case let error?: answers.append("\((error as NSError).code)")
            case nil: answers.append(link?.absoluteString ?? "nothing")
            }
        }
    }
    private func arrive(_ link: String) { TepPlatformIncomingURLCenter.shared.deliver(URL(string: link)!) }

    @Test("The link goes to the one who waits, and others to the app")
    func link() {
        var others: [String] = []
        TepPlatformIncomingURLCenter.shared.setHandler(forKey: 1) { others.append($0.absoluteString) }
        #expect(session().start()) // Nobody keeps it.
        #expect(opened == [page])
        arrive("other://x")
        arrive("MyApp://signed-in?code=1")
        arrive("myapp://signed-in?code=2")
        #expect(answers == ["MyApp://signed-in?code=1"])
        #expect(others == ["other://x", "myapp://signed-in?code=2"])
    }

    @Test("It ends once: canceled by the app, by another one, or as the browser doesn't open")
    func ends() {
        let first = session()
        #expect(first.start() && !first.start())
        let second = session()
        second.start()
        #expect(answers == ["canceled"])
        second.cancel()
        arrive("myapp://late")
        #expect(answers == ["canceled"] && !second.start())
        TepPlatformURLOpener.handler = { _ in false }
        #expect(!session().start())
        #expect(answers == ["canceled", "3"])
    }

    @Test("Who comes back to a phone's app without the link has given up")
    func givesUp() async throws {
        let session = session()
        session.start()
        session.watchForReturn()
        NotificationCenter.default.post(name: Notification.Name("UIApplicationDidBecomeActiveNotification"), object: nil)
        #expect(answers.isEmpty)
        for _ in 0..<100 where answers.isEmpty { try await Task.sleep(for: .milliseconds(50)) }
        #expect(answers == ["canceled"])
    }

    @Test("The environment's form waits for the link, and stops with its task")
    func environment() async throws {
        let authentication = EnvironmentValues().webAuthenticationSession
        let links = TepPlatformIncomingURLCenter.shared, page = page
        let task = Task { try await authentication.authenticate(using: page, callbackURLScheme: "myapp") }
        while links.signIn == nil { await Task.yield() }
        arrive("myapp://in")
        #expect(try await task.value.absoluteString == "myapp://in")
        let stopped = Task { try await authentication.authenticate(using: page, callback: .https(host: "example.com", path: "/in"), additionalHeaderFields: [:]) }
        while links.signIn == nil { await Task.yield() }
        stopped.cancel()
        await #expect(throws: CancellationError.self) { try await stopped.value }
        #expect(links.signIn == nil)
    }
}
