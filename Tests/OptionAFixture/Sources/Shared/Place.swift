import CoreLocation
import SwiftUI

/// As an app that only knows Apple's platforms finds itself.
@MainActor
public final class Place: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published public private(set) var found: CLLocation?
    private let manager = CLLocationManager()

    public override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    public func find() {
        if manager.authorizationStatus == .notDetermined { manager.requestWhenInUseAuthorization() }
        manager.requestLocation()
    }

    public nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { print(manager.authorizationStatus.rawValue) }
    public nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in found = locations.last }
    }
    public nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        if (error as? CLError)?.code == .denied { print("denied") }
    }
}

public func firstPlace() async throws -> CLLocation? {
    for try await update in CLLocationUpdate.liveUpdates(.default) where update.location != nil { return update.location }
    return nil
}
