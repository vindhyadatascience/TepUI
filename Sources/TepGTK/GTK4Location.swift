#if canImport(CGTK4Adwaita)
import CGTK4Adwaita
import Foundation
import TepCore

/// Asks GeoClue. The person decides in the desktop's settings or when the desktop asks, which GeoClue tells only an app that
/// starts: until then it counts as allowed.
@MainActor
final class GTK4Location: TepLocationHost {
    static func end() {
        guard let host = TepPlatformLocation.host as? GTK4Location else { return }
        host.stop()
        TepPlatformLocation.setHost(nil)
    }

    func ask() {}

    func start(accuracy: Double) {
        // Exact, the street, the neighborhood, or the city.
        let level: UInt32 = accuracy < 100 ? 8 : accuracy < 1000 ? 6 : accuracy < 3000 ? 5 : 4
        tepui_location_start(level) { place, isDenied in
            let event: TepPlatformLocation.Event
            if let it = place?.pointee {
                var found = TepPlace(latitude: it.latitude, longitude: it.longitude, accuracy: it.accuracy, date: Date(timeIntervalSince1970: it.time))
                // GeoClue doesn't say how exact the altitude is.
                if it.altitude > -100_000 { (found.altitude, found.altitudeAccuracy) = (it.altitude, max(it.accuracy, 0)) }
                (found.speed, found.course) = (it.speed, it.heading)
                event = .place(found)
            } else {
                event = isDenied != 0 ? .access(.denied) : .failed
            }
            MainActor.assumeIsolated { TepPlatformLocation.send(event) }
        }
    }

    func stop() { tepui_location_stop() }
}
#endif
