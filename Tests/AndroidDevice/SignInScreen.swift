import SwiftUI
#if !os(iOS) && !os(macOS)
import AuthenticationServices

struct SignInScreen: View {
    @Environment(\.webAuthenticationSession) private var authentication
    @State private var state = "signed out"

    var body: some View {
        VStack {
            Text(state)
            Button("Sign in") {
                Task {
                    do {
                        state = "waiting"
                        let link = try await authentication.authenticate(using: URL(string: "https://example.com")!, callbackURLScheme: "tepuitest")
                        state = "signed in with \(link)"
                    } catch ASWebAuthenticationSessionError.canceledLogin {
                        state = "canceled"
                    } catch { state = "failed \(error)" }
                }
            }
        }
    }
}
#endif
