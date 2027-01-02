// Sign-in through the person's browser, which comes back with a link that the system gives to the app.
// Passkeys and Sign in with Apple aren't here, so code finds out when it compiles.

import Foundation
import TepCore

public typealias ASPresentationAnchor = TepCore.UIWindow

public struct ASWebAuthenticationSessionError: CustomNSError, Hashable, Sendable {
    public enum Code: Int, Sendable {
        case canceledLogin = 1, presentationContextNotProvided, presentationContextInvalid

        /// For `catch ASWebAuthenticationSessionError.canceledLogin`.
        public static func ~= (code: Code, error: any Error) -> Bool { (error as? ASWebAuthenticationSessionError)?.code == code }
    }

    public let code: Code
    public init(_ code: Code) { self.code = code }

    public static let errorDomain = "com.apple.AuthenticationServices.WebAuthenticationSession"
    public var errorCode: Int { code.rawValue }
    public static var canceledLogin: Code { .canceledLogin }
    public static var presentationContextNotProvided: Code { .presentationContextNotProvided }
    public static var presentationContextInvalid: Code { .presentationContextInvalid }
}

public let ASWebAuthenticationSessionErrorDomain = ASWebAuthenticationSessionError.errorDomain

/// Asked on Apple's platforms, where the page shows over a window. Here the browser shows it.
@MainActor
public protocol ASWebAuthenticationPresentationContextProviding: AnyObject {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor
}

@MainActor
open class ASWebAuthenticationSession: NSObject {
    public typealias CompletionHandler = (URL?, (any Error)?) -> Void

    public struct Callback: Hashable, Sendable {
        private enum Kind: Hashable { case scheme(String), https(host: String, path: String) }
        private let kind: Kind

        public static func customScheme(_ customScheme: String) -> Callback { Callback(kind: .scheme(customScheme.lowercased())) }
        public static func https(host: String, path: String) -> Callback { Callback(kind: .https(host: host.lowercased(), path: path)) }

        public func matchesURL(_ url: URL) -> Bool {
            switch kind {
            case .scheme(let scheme): url.scheme?.lowercased() == scheme
            case .https(let host, let path): url.scheme?.lowercased() == "https" && url.host?.lowercased() == host && url.path == path
            }
        }
    }

    public weak var presentationContextProvider: (any ASWebAuthenticationPresentationContextProviding)?
    /// Without an effect: the page is in the browser that the person uses, with its cookies.
    public var prefersEphemeralWebBrowserSession = false
    /// Without an effect: a browser can't be given any.
    public var additionalHeaderFields: [String: String]?

    private let url: URL
    private let callback: Callback?
    private var completion: CompletionHandler?
    private var isStarted = false
    private var activation: (any NSObjectProtocol)?
    /// The one that waits. It stays alive until its end, also if the app doesn't keep it.
    private static var current: ASWebAuthenticationSession?

    /// Without a scheme any link that comes next ends it.
    public init(url: URL, callbackURLScheme: String?, completionHandler: @escaping CompletionHandler) {
        (self.url, callback, completion) = (url, callbackURLScheme.map(Callback.customScheme), completionHandler)
    }

    public init(url: URL, callback: Callback, completionHandler: @escaping CompletionHandler) {
        (self.url, self.callback, completion) = (url, callback, completionHandler)
    }

    public var canStart: Bool { !isStarted && completion != nil && ["http", "https"].contains(url.scheme?.lowercased()) }

    @discardableResult
    open func start() -> Bool {
        guard !isStarted, completion != nil else { return false }
        isStarted = true
        guard ["http", "https"].contains(url.scheme?.lowercased()) else { return fail() }
        Self.current?.end(nil, ASWebAuthenticationSessionError(.canceledLogin))
        Self.current = self
        let links = TepPlatformIncomingURLCenter.shared
        links.signIn = { [weak self] link in
            guard let self, callback?.matchesURL(link) ?? true else { return false }
            end(link, nil)
            return true
        }
        guard TepPlatformURLOpener.open(url) else { return fail() }
        #if os(Android)
        watchForReturn()
        #endif
        return true
    }

    /// The completion handler hears it too: few apps look at what `start` returns, and would wait forever.
    private func fail() -> Bool {
        end(nil, ASWebAuthenticationSessionError(.presentationContextInvalid))
        return false
    }

    /// The app hears nothing of it, as on Apple's platforms. The page stays open in the browser.
    open func cancel() {
        completion = nil
        if Self.current === self { end(nil, nil) }
    }

    /// On a phone the browser covers the app. A person who comes back without the link has given up; the link comes first if
    /// there is one. On desktops both are in view, and nothing tells that the page was closed.
    func watchForReturn() {
        activation = NotificationCenter.default.addObserver(
            forName: Notification.Name("UIApplicationDidBecomeActiveNotification"), object: nil, queue: nil
        ) { [weak self] _ in
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1))
                self?.end(nil, ASWebAuthenticationSessionError(.canceledLogin))
            }
        }
    }

    fileprivate func end(_ link: URL?, _ error: (any Error)?) {
        if let activation { NotificationCenter.default.removeObserver(activation) }
        activation = nil
        if Self.current === self {
            Self.current = nil
            TepPlatformIncomingURLCenter.shared.signIn = nil
        }
        let completion = completion
        self.completion = nil
        completion?(link, error)
    }
}

/// `@Environment(\.webAuthenticationSession)`.
@MainActor
public struct WebAuthenticationSession: Sendable {
    public struct BrowserSession: Sendable {
        /// Without an effect, as `prefersEphemeralWebBrowserSession`.
        public static var ephemeral: BrowserSession { BrowserSession() }
        public static var shared: BrowserSession { BrowserSession() }
    }

    nonisolated init() {}

    public func authenticate(using url: URL, callbackURLScheme: String, preferredBrowserSession: BrowserSession? = nil) async throws -> URL {
        try await authenticate(using: url, callback: .customScheme(callbackURLScheme), additionalHeaderFields: [:])
    }

    public func authenticate(
        using url: URL, callback: ASWebAuthenticationSession.Callback, preferredBrowserSession: BrowserSession? = nil,
        additionalHeaderFields: [String: String]
    ) async throws -> URL {
        let running = Running()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { next in
                guard !Task.isCancelled else { return next.resume(throwing: CancellationError()) }
                let session = ASWebAuthenticationSession(url: url, callback: callback) { link, error in
                    if let link { next.resume(returning: link) } else { next.resume(throwing: error ?? ASWebAuthenticationSessionError(.canceledLogin)) }
                }
                running.stop = { session.end(nil, CancellationError()) } // Nothing, if it has ended.
                session.start()
            }
        } onCancel: {
            Task { @MainActor in running.stop?() }
        }
    }

    @MainActor private final class Running {
        var stop: (() -> Void)?
    }
}

extension EnvironmentValues {
    public var webAuthenticationSession: WebAuthenticationSession { WebAuthenticationSession() }
}
