import Foundation

/// Where the system keeps one secret of this app, for the `Security` module. Called from any thread, one call at a time.
package protocol TepSecretStore: Sendable {
    /// `nil` if nothing was written yet. Throws if that can't be known.
    func read() throws -> Data?
    func write(_ secret: Data?) throws
}

package enum TepPlatformSecrets {
    /// Set by a host that the system's store needs, before the app's code runs.
    nonisolated(unsafe) package static var store: (any TepSecretStore)?
}
