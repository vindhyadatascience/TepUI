import SwiftUI
#if !os(iOS) && !os(macOS)
import CoreLocation

struct LocationScreen: View {
    @StateObject private var finder = Finder()

    var body: some View {
        VStack {
            Text("access \(finder.access)")
            Text(finder.place)
            Button("Where") { finder.find() }
            Button("Follow") { finder.manager.startUpdatingLocation() }
            Button("Look up") { finder.lookUp() }
            Button("Stop") { finder.manager.stopUpdatingLocation() }
        }
    }
}

@MainActor
private final class Finder: NSObject, ObservableObject, @preconcurrency CLLocationManagerDelegate {
    @Published var access = "unknown"
    @Published var place = "nowhere"
    let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
    }

    func find() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func lookUp() {
        Task {
            do { place = try await "Berlin is in \(CLGeocoder().geocodeAddressString("Berlin").first?.isoCountryCode ?? "?")" } catch { place = "no address \(error)" }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { access = "\(manager.authorizationStatus.rawValue)" }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let it = locations.last?.coordinate else { return }
        place = "at \((it.latitude * 10).rounded() / 10) \((it.longitude * 10).rounded() / 10)"
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) { place = "failed \(error)" }
}
#endif
