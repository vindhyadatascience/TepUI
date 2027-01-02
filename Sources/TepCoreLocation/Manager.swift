import Foundation
import TepCore

public protocol CLLocationManagerDelegate: AnyObject {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager)
    /// The older form, for delegates without the one above.
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus)
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error)
}

public extension CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        locationManager(manager, didChangeAuthorization: manager.authorizationStatus)
    }
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {}
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {}
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {}
}

/// Its delegate hears everything on the main thread.
open class CLLocationManager: NSObject, @unchecked Sendable {
    open weak var delegate: (any CLLocationManagerDelegate)? {
        didSet {
            guard delegate != nil else { return }
            later { _, manager in manager.tell { $0.locationManagerDidChangeAuthorization($1) } }
        }
    }

    open var desiredAccuracy: CLLocationAccuracy = kCLLocationAccuracyBest {
        didSet { later { station, _ in station.update() } }
    }
    open var distanceFilter: CLLocationDistance = kCLDistanceFilterNone
    /// These three are without an effect. In the background the app gets no locations.
    open var activityType: CLActivityType = .other
    open var pausesLocationUpdatesAutomatically = true
    open var allowsBackgroundLocationUpdates = false

    /// What `Station` keeps for it, on the main thread.
    fileprivate struct Wish {
        var isUpdating = false
        /// The number of the request that waits for one location.
        var single: Int?
        var last: CLLocation?
        var isWaiting: Bool { isUpdating || single != nil }
    }
    fileprivate nonisolated(unsafe) var wish = Wish()

    public override init() {
        super.init()
        later { $0.join($1) }
    }

    deinit { Task { @MainActor in Station.shared.update() } }

    /// The last one that any manager got.
    open var location: CLLocation? { TepPlatformLocation.place.map(CLLocation.init) }

    open var authorizationStatus: CLAuthorizationStatus { Self.status }
    open var accuracyAuthorization: CLAccuracyAuthorization { TepPlatformLocation.access == .precise ? .fullAccuracy : .reducedAccuracy }
    open class func authorizationStatus() -> CLAuthorizationStatus { status }
    open class func locationServicesEnabled() -> Bool { status != .denied }

    private static var status: CLAuthorizationStatus {
        switch TepPlatformLocation.access {
        case .notDetermined: .notDetermined
        case .denied: .denied
        case .approximate, .precise: .authorizedWhenInUse
        }
    }

    open func requestWhenInUseAuthorization() {
        later { _, _ in
            if TepPlatformLocation.access == .notDetermined { TepPlatformLocation.host?.ask() }
        }
    }
    /// Asks for the time that the app is in use.
    open func requestAlwaysAuthorization() { requestWhenInUseAuthorization() }

    /// For one location; if there is none within 30 seconds, the delegate hears that it failed.
    open func requestLocation() { later { $0.request($1) } }
    open func startUpdatingLocation() {
        later {
            $1.wish.isUpdating = true
            $0.begin($1)
        }
    }
    open func stopUpdatingLocation() {
        later {
            $1.wish = Wish()
            $0.update()
        }
    }

    private func later(_ work: @escaping @MainActor @Sendable (Station, CLLocationManager) -> Void) {
        Task { @MainActor [weak self] in
            if let self { work(.shared, self) }
        }
    }

    @MainActor fileprivate func tell(_ message: (any CLLocationManagerDelegate, CLLocationManager) -> Void) {
        if let delegate { message(delegate, self) }
    }
}

/// All managers share the device's one source, which runs while any of them waits.
@MainActor
private final class Station {
    static let shared = Station()

    private struct Member { weak var manager: CLLocationManager? }
    private var members: [Member] = []
    private var accuracy: Double?
    private var requests = 0
    private var managers: [CLLocationManager] { members.compactMap(\.manager) }

    private init() { TepPlatformLocation.onEvent = { [weak self] in self?.hear($0) } }

    func join(_ manager: CLLocationManager) { members.append(Member(manager: manager)) }

    func request(_ manager: CLLocationManager) {
        requests += 1
        let number = requests
        manager.wish.single = number
        begin(manager)
        Task { [weak self, weak manager] in
            try? await Task.sleep(for: .seconds(30))
            if let self, let manager, manager.wish.single == number { fail(manager, .locationUnknown) }
        }
    }

    /// One whose app hasn't asked yet waits for the answer.
    func begin(_ manager: CLLocationManager) {
        if TepPlatformLocation.access == .denied { fail(manager, .denied) } else { update() }
    }

    /// Starts or stops the device, or changes how exact it is.
    func update() {
        members.removeAll { $0.manager == nil }
        let isAllowed = [.approximate, .precise].contains(TepPlatformLocation.access)
        let wanted = isAllowed ? managers.filter(\.wish.isWaiting).map { max($0.desiredAccuracy, 0) }.min() : nil
        guard wanted != accuracy else { return }
        accuracy = wanted
        if let wanted { TepPlatformLocation.host?.start(accuracy: wanted) } else { TepPlatformLocation.host?.stop() }
    }

    private func fail(_ manager: CLLocationManager, _ code: CLError.Code) {
        manager.wish.single = nil
        update()
        manager.tell { $0.locationManager($1, didFailWithError: CLError(code)) }
    }

    private func hear(_ event: TepPlatformLocation.Event) {
        switch event {
        case .access(let access):
            for manager in managers {
                manager.tell { $0.locationManagerDidChangeAuthorization($1) }
                if access == .denied, manager.wish.isWaiting { fail(manager, .denied) }
            }
            update()
        case .place(let place):
            let location = CLLocation(place)
            for manager in managers where manager.wish.isWaiting {
                let isFar = manager.wish.last.map { location.distance(from: $0) >= manager.distanceFilter } ?? true
                guard manager.wish.single != nil || isFar else { continue }
                manager.wish.single = nil
                manager.wish.last = location
                manager.tell { $0.locationManager($1, didUpdateLocations: [location]) }
            }
            update()
        case .failed:
            for manager in managers where manager.wish.isWaiting { fail(manager, .locationUnknown) }
        }
    }
}

extension CLLocation {
    fileprivate convenience init(_ place: TepPlace) {
        self.init(
            coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude), altitude: place.altitude,
            horizontalAccuracy: place.accuracy, verticalAccuracy: place.altitudeAccuracy, course: place.course, speed: place.speed,
            timestamp: place.date)
    }
}

public struct CLLocationUpdate: Sendable {
    public enum LiveConfiguration: Sendable {
        case `default`, automotiveNavigation, otherNavigation, fitness, airborne
    }

    public let location: CLLocation?
    public var authorizationDenied: Bool { status == .denied }
    public var authorizationRequestInProgress: Bool { status == .notDetermined }
    public let accuracyLimited: Bool
    public let locationUnavailable: Bool
    private let status: CLAuthorizationStatus

    fileprivate init(_ manager: CLLocationManager, location: CLLocation? = nil, isUnavailable: Bool = false) {
        (self.location, locationUnavailable, status) = (location, isUnavailable, manager.authorizationStatus)
        accuracyLimited = status == .authorizedWhenInUse && manager.accuracyAuthorization == .reducedAccuracy
    }

    /// Asks the person if the app hasn't yet. It goes on until the task ends, also after a denial, as that may change.
    public static func liveUpdates(_ configuration: LiveConfiguration = .default) -> AsyncThrowingStream<CLLocationUpdate, any Error> {
        AsyncThrowingStream { updates in
            let live = Live(updates)
            updates.onTermination = { _ in live.manager.stopUpdatingLocation() }
        }
    }

    private final class Live: CLLocationManagerDelegate, Sendable {
        let manager = CLLocationManager()
        private let updates: AsyncThrowingStream<CLLocationUpdate, any Error>.Continuation

        init(_ updates: AsyncThrowingStream<CLLocationUpdate, any Error>.Continuation) {
            self.updates = updates
            manager.delegate = self
            manager.requestWhenInUseAuthorization()
            manager.startUpdatingLocation()
        }

        func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
            // A denial comes as an error too.
            if manager.authorizationStatus == .notDetermined { updates.yield(CLLocationUpdate(manager)) }
        }
        func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
            for location in locations { updates.yield(CLLocationUpdate(manager, location: location)) }
        }
        func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
            updates.yield(CLLocationUpdate(manager, isUnavailable: true))
        }
    }
}
