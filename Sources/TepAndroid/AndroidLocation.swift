import Foundation
import TepCore

/// What the host does about the device's location, as it crosses over.
package struct WireLocationCommand: Codable, Equatable, Sendable {
    public enum Action: String, Codable, Sendable { case ask, start, stop, find }

    public let action: Action
    /// In meters, for `start`.
    public var accuracy: Double?
    /// For `find`: the number of the search, and either a text or a place.
    public var id: UInt64?
    public var text: String?
    public var latitude, longitude: Double?
}

@MainActor
final class AndroidLocation: TepLocationHost {
    private let send: @MainActor (WireLocationCommand) -> Void
    private var searches: [UInt64: @MainActor ([TepAddress]?) -> Void] = [:]
    private var lastSearch: UInt64 = 0

    init(send: @escaping @MainActor (WireLocationCommand) -> Void) { self.send = send }

    func ask() { send(WireLocationCommand(action: .ask)) }
    /// JSON has no endless numbers, and a few are as good.
    func start(accuracy: Double) { send(WireLocationCommand(action: .start, accuracy: min(accuracy, 100_000))) }
    func stop() { send(WireLocationCommand(action: .stop)) }

    func find(_ search: TepAddressSearch, _ answer: @escaping @MainActor ([TepAddress]?) -> Void) {
        lastSearch += 1
        searches[lastSearch] = answer
        switch search {
        case .text(let text): send(WireLocationCommand(action: .find, id: lastSearch, text: text))
        case .place(let latitude, let longitude): send(WireLocationCommand(action: .find, id: lastSearch, latitude: latitude, longitude: longitude))
        }
    }

    /// `json`: a list of `TepAddress`.
    func found(_ id: UInt64, json: String?) {
        searches.removeValue(forKey: id)?(json.flatMap { try? JSONDecoder().decode([TepAddress].self, from: Data($0.utf8)) })
    }

    nonisolated static func place(_ it: [Double]) -> TepPlace? {
        guard it.count == 8 else { return nil }
        var place = TepPlace(latitude: it[0], longitude: it[1], accuracy: it[2], date: Date(timeIntervalSince1970: it[3] / 1000))
        (place.altitude, place.altitudeAccuracy, place.course, place.speed) = (it[4], it[5], it[6], it[7])
        return place
    }
}
