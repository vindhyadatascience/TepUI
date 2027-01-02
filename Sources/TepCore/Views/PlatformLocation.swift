// What a host does for the module CoreLocation, which has Apple's names for it.

import Foundation

package enum TepLocationAccess: String, Codable, Sendable {
    case notDetermined, denied, approximate, precise
}

/// Where the device is. As Apple has it, -1 stands for what isn't known.
package struct TepPlace: Equatable, Sendable {
    public var latitude, longitude: Double
    /// In meters.
    public var accuracy: Double
    public var date: Date
    public var altitude = 0.0, altitudeAccuracy = -1.0
    /// In degrees from north, and in meters per second.
    public var course = -1.0, speed = -1.0

    public init(latitude: Double, longitude: Double, accuracy: Double, date: Date) {
        (self.latitude, self.longitude, self.accuracy, self.date) = (latitude, longitude, accuracy, date)
    }
}

/// A place as a person writes it. Empty for what isn't known.
package struct TepAddress: Codable, Equatable, Sendable {
    public var latitude, longitude: Double?
    public var name, street, number, city, district, state, county, postalCode, country, countryCode: String?

    public init() {}
}

package enum TepAddressSearch: Equatable, Sendable {
    case text(String)
    case place(latitude: Double, longitude: Double)
}

@MainActor
package protocol TepLocationHost: AnyObject {
    /// Asks the person, where that hasn't been decided. The answer comes as an event.
    func ask()
    /// Sends places until `stop`, this exact in meters if it can; 0: as exact as possible. Again with another: changes it.
    func start(accuracy: Double)
    func stop()
}

package enum TepPlatformLocation {
    public enum Event: Equatable, Sendable {
        case access(TepLocationAccess)
        case place(TepPlace)
        /// No place for now.
        case failed
    }

    private final class Known: @unchecked Sendable {
        let lock = NSLock()
        var access = TepLocationAccess.denied
        var place: TepPlace?
    }
    private static let known = Known()

    /// From any thread. Denied where a system has no host.
    public static var access: TepLocationAccess { known.lock.withLock { known.access } }
    /// The last one.
    public static var place: TepPlace? { known.lock.withLock { known.place } }

    @MainActor public private(set) static var host: (any TepLocationHost)?
    /// Looks addresses up; `nil` in the answer: that didn't work. Without one a system can't.
    @MainActor public static var findAddresses: (@MainActor (TepAddressSearch, @escaping @MainActor ([TepAddress]?) -> Void) -> Void)?
    @MainActor public static var onEvent: (@MainActor (Event) -> Void)?

    @MainActor public static func setHost(_ host: (any TepLocationHost)?, access: TepLocationAccess = .denied) {
        self.host = host
        send(.access(access))
    }

    @MainActor public static func send(_ event: Event) {
        switch event {
        case .access(let new):
            guard new != access else { return }
            known.lock.withLock { known.access = new }
        case .place(let new): known.lock.withLock { known.place = new }
        case .failed: break
        }
        onEvent?(event)
    }
}
