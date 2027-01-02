import Foundation
import TepCore

/// What the host does about the device's location, as it crosses over.
package struct WireLocationCommand: Codable, Equatable, Sendable {
    public enum Action: String, Codable, Sendable { case ask, start, stop }

    public let action: Action
    /// In meters, for `start`.
    public var accuracy: Double?
}

@MainActor
final class AndroidLocation: TepLocationHost {
    private let send: @MainActor (WireLocationCommand) -> Void

    init(send: @escaping @MainActor (WireLocationCommand) -> Void) { self.send = send }

    func ask() { send(WireLocationCommand(action: .ask)) }
    /// JSON has no endless numbers, and a few are as good.
    func start(accuracy: Double) { send(WireLocationCommand(action: .start, accuracy: min(accuracy, 100_000))) }
    func stop() { send(WireLocationCommand(action: .stop)) }

    nonisolated static func place(_ it: [Double]) -> TepPlace? {
        guard it.count == 8 else { return nil }
        var place = TepPlace(latitude: it[0], longitude: it[1], accuracy: it[2], date: Date(timeIntervalSince1970: it[3] / 1000))
        (place.altitude, place.altitudeAccuracy, place.course, place.speed) = (it[4], it[5], it[6], it[7])
        return place
    }
}
