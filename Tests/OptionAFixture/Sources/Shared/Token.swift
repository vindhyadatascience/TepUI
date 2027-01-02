import Foundation
import Security

/// As an app that only knows Apple's platforms keeps one.
public enum Token {
    private static var query: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: "com.example.fixture",
         kSecAttrAccount as String: "token"]
    }

    public static func save(_ token: String) -> Bool {
        let data = Data(token.utf8)
        var status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(query.merging([kSecValueData as String: data]) { $1 } as CFDictionary, nil)
        }
        if status != errSecSuccess { print(SecCopyErrorMessageString(status, nil) as String? ?? "unknown") }
        return status == errSecSuccess
    }

    public static func load() -> String? {
        var question = query
        question[kSecReturnData as String] = kCFBooleanTrue
        question[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        guard SecItemCopyMatching(question as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
