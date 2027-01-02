import CryptoKit
import Foundation

/// A note that only who has the key can read.
struct SealedNote {
    let key = SymmetricKey(size: .bits256)

    func sealed(_ text: String) throws -> Data? { try AES.GCM.seal(Data(text.utf8), using: key).combined }
    func opened(_ data: Data) throws -> String { String(decoding: try AES.GCM.open(AES.GCM.SealedBox(combined: data), using: key), as: UTF8.self) }
    static func fingerprint(of text: String) -> String { SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined() }
    static var canKeepKeysInHardware: Bool { SecureEnclave.isAvailable }
}
