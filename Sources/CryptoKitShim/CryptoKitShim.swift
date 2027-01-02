#if CryptoKit
// Apple's swift-crypto, which has the same names.
@_exported import Crypto

/// Keys that never leave the processor of an Apple device. Ask `isAvailable` before, as on a Mac without one.
public enum SecureEnclave {
    public static var isAvailable: Bool { false }
}
#else
// The two names that an app is likely to meet first say what is missing.
public enum SHA256 {
    @available(*, unavailable, message: "add traits: [\"CryptoKit\"] to TepUI's line in Package.swift")
    public static func hash(data: some Any) -> [UInt8] { [] }
}

public struct SymmetricKey {
    @available(*, unavailable, message: "add traits: [\"CryptoKit\"] to TepUI's line in Package.swift")
    public init(size: Any) {}
    @available(*, unavailable, message: "add traits: [\"CryptoKit\"] to TepUI's line in Package.swift")
    public init(data: some Any) {}
}
#endif
