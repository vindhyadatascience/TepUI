// The names are those of Apple's own framework, which a Mac has in every file that imports Foundation.
#if !canImport(Darwin)
import Foundation
import Testing
import TepCore
@testable import TepSecurity

private final class MemoryStore: TepSecretStore, @unchecked Sendable {
    var secret: Data?, fails = false
    struct Locked: Error {}
    func read() throws -> Data? { if fails { throw Locked() }; return secret }
    func write(_ secret: Data?) throws { if fails { throw Locked() }; self.secret = secret }
}

@Suite("The Keychain's calls", .serialized)
final class TepSecurityTests {
    private let store = MemoryStore()
    init() { TepPlatformSecrets.store = store }
    deinit { TepPlatformSecrets.store = nil }

    private func query(_ account: String, _ more: [String: Any] = [:]) -> CFDictionary {
        let base: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "service", kSecAttrAccount as String: account,
        ]
        return base.merging(more) { $1 } as CFDictionary
    }

    @Test("What apps write to keep a token works as it is")
    func token() throws {
        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: "me",
            kSecAttrService as String: "service",
            kSecValueData as String: Data("secret".utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]
        SecItemDelete(attributes as CFDictionary)
        #expect(SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess)
        #expect(SecItemAdd(attributes as CFDictionary, nil) == errSecDuplicateItem)
        var item: CFTypeRef?
        #expect(SecItemCopyMatching(query("me", [kSecReturnData: true, kSecMatchLimit: kSecMatchLimitOne]), &item) == errSecSuccess)
        #expect(item as? Data == Data("secret".utf8))
        var object: AnyObject?
        let literal = [kSecClass: kSecClassGenericPassword, kSecAttrAccount: "me", kSecReturnData: kCFBooleanTrue!] as CFDictionary
        #expect(SecItemCopyMatching(literal, &object) == errSecSuccess)
        #expect(object as? Data == Data("secret".utf8))
        #expect(SecItemUpdate(query("me"), [kSecValueData as String: Data("new".utf8)] as CFDictionary) == errSecSuccess)
        #expect(SecItemCopyMatching(query("me", [kSecReturnData: true]), &item) == errSecSuccess)
        #expect(item as? Data == Data("new".utf8))
        #expect(SecItemDelete(query("me")) == errSecSuccess)
        #expect(SecItemDelete(query("me")) == errSecItemNotFound)
        #expect(SecItemCopyMatching(query("me"), nil) == errSecItemNotFound)
        #expect(store.secret == nil)
    }

    #if os(Windows)
    @Test("On Windows a secret of any size comes back from the disk, where it can't be read")
    func dataProtection() throws {
        let store = DataProtectionStore()
        try store.write(nil)
        defer { try? store.write(nil) }
        #expect(try store.read() == nil)
        for secret in [Data("a token".utf8), Data((0..<200_000).map { UInt8($0 % 251) }), Data()] {
            try store.write(secret)
            #expect(try DataProtectionStore().read() == secret)
        }
        try store.write(Data("a token".utf8))
        let kept = try Data(contentsOf: store.file)
        #expect(kept.range(of: Data("a token".utf8)) == nil)
        try Data(kept.dropLast(8)).write(to: store.file)
        #expect(throws: (any Error).self) { try store.read() }
        try store.write(nil)
        #expect(!FileManager.default.fileExists(atPath: store.file.path))
    }
    #endif

    @Test("All items of a service, with what is known of them")
    func all() throws {
        for name in ["a", "b"] { #expect(SecItemAdd(query(name, [kSecValueData: Data(name.utf8), kSecAttrLabel: "label"]), nil) == errSecSuccess) }
        var result: AnyObject?
        let every = [
            kSecClass: kSecClassGenericPassword, kSecAttrService: "service", kSecMatchLimit: kSecMatchLimitAll,
            kSecReturnAttributes: true, kSecReturnData: true,
        ] as [String: Any] as CFDictionary
        #expect(SecItemCopyMatching(every, &result) == errSecSuccess)
        let items = try #require(result as? [[String: Any]])
        #expect(items.compactMap { $0[kSecAttrAccount] as? String } == ["a", "b"])
        #expect(items.compactMap { $0[kSecValueData] as? Data } == [Data("a".utf8), Data("b".utf8)])
        #expect(items[0][kSecAttrLabel] as? String == "label" && items[0][kSecAttrCreationDate] is Date)
        // One can't become the other.
        #expect(SecItemUpdate(query("a"), [kSecAttrAccount: "b"]) == errSecDuplicateItem)
        // A synchronized one is another one.
        #expect(SecItemCopyMatching(query("a", [kSecAttrSynchronizable: true]), nil) == errSecItemNotFound)
        #expect(SecItemCopyMatching(query("a", [kSecAttrSynchronizable: kSecAttrSynchronizableAny]), nil) == errSecSuccess)
        #expect(SecItemDelete([kSecClass: kSecClassGenericPassword] as CFDictionary) == errSecSuccess)
        #expect(store.secret == nil)
    }

    @Test("A vault that can't be opened is an error, and nothing in it is lost")
    func locked() {
        #expect(SecItemAdd(query("me", [kSecValueData: Data("secret".utf8)]), nil) == errSecSuccess)
        let kept = store.secret
        store.fails = true
        #expect(SecItemCopyMatching(query("me"), nil) == errSecNotAvailable)
        #expect(SecItemAdd(query("you", [kSecValueData: Data()]), nil) == errSecNotAvailable)
        store.fails = false
        #expect(store.secret == kept)
        store.secret = Data("broken".utf8)
        #expect(SecItemAdd(query("you", [kSecValueData: Data()]), nil) == errSecDecode)
        #expect(store.secret == Data("broken".utf8))
        #expect(SecItemCopyMatching([kSecAttrAccount: "me"] as CFDictionary, nil) == errSecParam)
    }

    @Test("Random bytes")
    func random() {
        var bytes = [UInt8](repeating: 0, count: 64)
        #expect(SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess)
        #expect(Set(bytes).count > 20)
    }

    #if os(Linux)
    /// Under `dbus-run-session`, with a keyring that is open: see ci.yml.
    @Test("The desktop's keyring keeps it", .enabled(if: ProcessInfo.processInfo.environment["TEPUI_TEST_KEYRING"] == "1"))
    func keyring() throws {
        TepPlatformSecrets.store = nil
        SecItemDelete([kSecClass: kSecClassGenericPassword] as CFDictionary)
        #expect(SecItemCopyMatching(query("me"), nil) == errSecItemNotFound)
        let long = Data(repeating: 7, count: 20_000)
        #expect(SecItemAdd(query("me", [kSecValueData: long]), nil) == errSecSuccess)
        var item: CFTypeRef?
        #expect(SecItemCopyMatching(query("me", [kSecReturnData: true]), &item) == errSecSuccess)
        #expect(item as? Data == long)
        #expect(SecItemDelete(query("me")) == errSecSuccess)
        #expect(try SecretServiceStore().read() == nil)
    }

    @Test("Without a keyring the calls fail", .enabled(if: ProcessInfo.processInfo.environment["TEPUI_TEST_KEYRING"] == "none"))
    func noKeyring() {
        TepPlatformSecrets.store = nil
        #expect(SecItemAdd(query("me", [kSecValueData: Data("secret".utf8)]), nil) == errSecNotAvailable)
        #expect(SecItemCopyMatching(query("me"), nil) == errSecNotAvailable)
    }
    #endif
    #if os(Windows)
    @Test("Windows encrypts the file")
    func windows() throws {
        let store = DataProtectionStore()
        let before = try store.read()
        defer { try? store.write(before) }
        try store.write(Data("plain words".utf8))
        #expect(try store.read() == Data("plain words".utf8))
        try store.write(nil)
        #expect(try store.read() == nil)
    }
    #endif
}
#endif
