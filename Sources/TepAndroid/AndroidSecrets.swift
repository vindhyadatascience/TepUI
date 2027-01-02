import Foundation
import TepCore

public typealias TepAndroidSecretKeeper = @convention(c) (
    _ writes: Int32, _ secret: UnsafePointer<UInt8>?, _ length: Int32, _ answerLength: UnsafeMutablePointer<Int32>?
) -> UnsafeMutablePointer<UInt8>?

/// The secret of the `Security` module, which Android's Keystore encrypts.
struct AndroidSecrets: TepSecretStore {
    struct Failure: Error {}
    let keeper: TepAndroidSecretKeeper

    func read() throws -> Data? {
        let answer = try ask(writes: 0, nil)
        return answer.first == 1 ? Data(answer.dropFirst()) : nil
    }

    func write(_ secret: Data?) throws { _ = try ask(writes: 1, secret.map { [UInt8]($0) }) }

    private func ask(writes: Int32, _ secret: [UInt8]?) throws -> Data {
        var length: Int32 = 0
        let answer = secret.map { secret in secret.withUnsafeBufferPointer { keeper(writes, $0.baseAddress, Int32($0.count), &length) } }
            ?? keeper(writes, nil, 0, &length)
        guard let answer else { throw Failure() }
        defer { free(answer) }
        return Data(bytes: answer, count: Int(length))
    }
}
