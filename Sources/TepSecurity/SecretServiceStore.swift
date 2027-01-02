#if os(Linux)
import Foundation
import TepCore
#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The desktop's keyring (GNOME, KDE, KeePassXC), through libsecret. It is loaded when needed, so that an app that stores
/// nothing doesn't need it, and in a Flatpak it takes the way through the portal by itself.
struct SecretServiceStore: TepSecretStore {
    private typealias Pointer = UnsafeMutableRawPointer
    private typealias Look = @convention(c) (Pointer, Pointer, Pointer?, UnsafeMutablePointer<Pointer?>) -> UnsafeMutablePointer<CChar>?
    private typealias Search = @convention(c) (Pointer, Pointer, Int32, Pointer?, UnsafeMutablePointer<Pointer?>) -> Pointer?
    private typealias Store = @convention(c) (
        Pointer, Pointer, UnsafePointer<CChar>?, UnsafePointer<CChar>, UnsafePointer<CChar>, Pointer?, UnsafeMutablePointer<Pointer?>
    ) -> Int32
    private typealias Clear = @convention(c) (Pointer, Pointer, Pointer?, UnsafeMutablePointer<Pointer?>) -> Int32

    private struct Failure: Error {}

    nonisolated(unsafe) private static let library: Pointer? = dlopen("libsecret-1.so.0", RTLD_NOW)

    /// `SecretSchema`: a name, flags, and up to 32 attributes of a name and a type (0 is a text).
    nonisolated(unsafe) private static let schema: Pointer = {
        let schema = Pointer.allocate(byteCount: 1024, alignment: 16)
        schema.initializeMemory(as: UInt8.self, repeating: 0, count: 1024)
        schema.storeBytes(of: strdup("dev.tepui.Secrets"), as: UnsafeMutablePointer<CChar>?.self)
        schema.storeBytes(of: strdup("app"), toByteOffset: 16, as: UnsafeMutablePointer<CChar>?.self)
        return schema
    }()

    private let app = ProcessInfo.processInfo.environment["FLATPAK_ID"] ?? Bundle.main.bundleIdentifier ?? ProcessInfo.processInfo.processName

    private func function<T>(_ name: String, as type: T.Type) throws -> T {
        guard let library = Self.library, let symbol = dlsym(library, name) else { throw Failure() }
        return unsafeBitCast(symbol, to: type)
    }

    /// Calls `work` with the attributes that find the item, and throws the error that it leaves.
    private func call<T>(_ work: (_ attributes: Pointer, _ error: UnsafeMutablePointer<Pointer?>) throws -> T) throws -> T {
        typealias Make = @convention(c) (Pointer?, Pointer?) -> Pointer
        typealias Insert = @convention(c) (Pointer, Pointer, Pointer) -> Int32
        let table = try function("g_hash_table_new", as: Make.self)(function("g_str_hash", as: Pointer.self), function("g_str_equal", as: Pointer.self))
        defer { (try? function("g_hash_table_unref", as: (@convention(c) (Pointer) -> Void).self))?(table) }
        let insert = try function("g_hash_table_insert", as: Insert.self), key = strdup("app")!, value = strdup(app)!
        defer { free(key); free(value) }
        _ = insert(table, key, value)
        var error: Pointer?
        let result = try work(table, &error)
        if let error {
            try function("g_error_free", as: (@convention(c) (Pointer) -> Void).self)(error)
            throw Failure()
        }
        return result
    }

    func read() throws -> Data? {
        let look = try function("secret_password_lookupv_sync", as: Look.self)
        if let text = try call({ look(Self.schema, $0, nil, $1) }) {
            defer { (try? function("secret_password_free", as: (@convention(c) (Pointer) -> Void).self))?(text) }
            guard let data = Data(base64Encoded: String(cString: text)) else { throw Failure() }
            return data
        }
        // The same answer comes when the person didn't unlock the keyring. Then there is one that can't be read.
        let search = try function("secret_password_searchv_sync", as: Search.self)
        guard let found = try call({ search(Self.schema, $0, 0, nil, $1) }) else { return nil }
        typealias FreeList = @convention(c) (Pointer, Pointer) -> Void
        try function("g_list_free_full", as: FreeList.self)(found, function("g_object_unref", as: Pointer.self))
        throw Failure()
    }

    func write(_ secret: Data?) throws {
        guard let secret else {
            let clear = try function("secret_password_clearv_sync", as: Clear.self)
            _ = try call { clear(Self.schema, $0, nil, $1) }
            return
        }
        let store = try function("secret_password_storev_sync", as: Store.self)
        guard try call({ store(Self.schema, $0, nil, app, secret.base64EncodedString(), nil, $1) }) != 0 else { throw Failure() }
    }
}
#endif
