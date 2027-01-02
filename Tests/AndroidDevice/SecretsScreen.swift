import SwiftUI
#if !os(iOS) && !os(macOS)
import Security

/// Keeps a token as apps do, also from another thread.
struct SecretsScreen: View {
    @State private var state = "looking"

    var body: some View {
        VStack {
            Text("secret \(state)")
            Button("Keep") {
                Task.detached {
                    let result = keep("a token")
                    await MainActor.run { state = "status \(result)" }
                }
            }
            Button("Look") { state = look() ?? "none" }
            Button("Delete") { state = "status \(SecItemDelete(query as CFDictionary))" }
        }
        .onAppear { state = look() ?? "none" }
    }
}

private var query: [String: Any] {
    [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "test", kSecAttrAccount as String: "me"]
}

private func keep(_ token: String) -> OSStatus {
    var attributes = query
    SecItemDelete(attributes as CFDictionary)
    attributes[kSecValueData as String] = Data(token.utf8)
    return SecItemAdd(attributes as CFDictionary, nil)
}

private func look() -> String? {
    var question = query, result: AnyObject?
    question[kSecReturnData as String] = true
    guard SecItemCopyMatching(question as CFDictionary, &result) == errSecSuccess else { return nil }
    return (result as? Data).map { String(decoding: $0, as: UTF8.self) }
}
#endif
