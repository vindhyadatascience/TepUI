import AuthenticationServices
import SwiftUI

/// As an app that only knows Apple's platforms signs in.
public struct SignInView: View {
    @Environment(\.webAuthenticationSession) private var session
    @State private var code = ""

    public init() {}

    public var body: some View {
        Button("Sign in \(code)") {
            Task {
                do {
                    let link = try await session.authenticate(using: URL(string: "https://example.com/login")!, callbackURLScheme: "fixture")
                    code = URLComponents(url: link, resolvingAgainstBaseURL: false)?.queryItems?.first?.value ?? ""
                } catch let error as ASWebAuthenticationSessionError where error.code == .canceledLogin {
                    code = ""
                } catch { print(error) }
            }
        }
    }
}

@MainActor
public final class SignIn: NSObject, ASWebAuthenticationPresentationContextProviding {
    private var session: ASWebAuthenticationSession?

    public func start(_ done: @escaping (URL?) -> Void) {
        let session = ASWebAuthenticationSession(url: URL(string: "https://example.com/login")!, callbackURLScheme: "fixture") { link, error in
            if let error, (error as? ASWebAuthenticationSessionError)?.code != .canceledLogin { print(error) }
            done(link)
        }
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = true
        session.start()
        self.session = session
    }

    public func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor { ASPresentationAnchor() }
}
