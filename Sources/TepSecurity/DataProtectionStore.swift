#if os(Windows)
import Foundation
import TepCore
import WinSDK

/// A file that Windows encrypts for this person on this PC. Its credential list takes only 2,560 bytes for each, which is
/// too little for many tokens.
struct DataProtectionStore: TepSecretStore {
    private struct Failure: Error {}

    private var file: URL {
        URL.applicationSupportDirectory
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? ProcessInfo.processInfo.processName)
            .appendingPathComponent("Secrets.bin")
    }

    func read() throws -> Data? {
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        return try convert(Data(contentsOf: file)) { CryptUnprotectData($0, nil, nil, nil, nil, DWORD(CRYPTPROTECT_UI_FORBIDDEN), $1) }
    }

    func write(_ secret: Data?) throws {
        guard let secret else {
            if FileManager.default.fileExists(atPath: file.path) { try FileManager.default.removeItem(at: file) }
            return
        }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try convert(secret) { CryptProtectData($0, nil, nil, nil, nil, DWORD(CRYPTPROTECT_UI_FORBIDDEN), $1) }.write(to: file, options: .atomic)
    }

    private func convert(_ data: Data, by work: (UnsafeMutablePointer<DATA_BLOB>, UnsafeMutablePointer<DATA_BLOB>) -> WindowsBool) throws -> Data {
        var bytes = [UInt8](data), result = DATA_BLOB()
        let count = DWORD(bytes.count)
        let isDone = bytes.withUnsafeMutableBufferPointer { buffer in
            var given = DATA_BLOB(cbData: count, pbData: buffer.baseAddress)
            return work(&given, &result).boolValue
        }
        guard isDone, let start = result.pbData else { throw Failure() }
        defer { LocalFree(start) }
        return Data(bytes: start, count: Int(result.cbData))
    }
}
#endif
