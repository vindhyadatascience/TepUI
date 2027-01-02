import Foundation
import Testing
@testable import TepAndroid
@testable import TepCore
@testable import TepCoreLocation

@MainActor
@Suite("Where the device is", .serialized)
final class TepLocationTests {
    private final class Host: TepLocationHost {
        var calls: [String] = []
        func ask() { calls.append("ask") }
        func start(accuracy: Double) { calls.append("start \(Int(accuracy))") }
        func stop() { calls.append("stop") }
    }
    private final class Ear: NSObject, CLLocationManagerDelegate {
        var heard: [String] = []
        func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { heard.append("access \(manager.authorizationStatus)") }
        func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) { heard += locations.map { "at \($0.coordinate.latitude)" } }
        func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) { heard.append("failed \((error as! CLError).code)") }
    }
    private final class OldEar: NSObject, CLLocationManagerDelegate {
        var heard: [CLAuthorizationStatus] = []
        func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) { heard.append(status) }
    }

    private let host = Host(), ear = Ear()
    isolated deinit { TepPlatformLocation.setHost(nil) }

    private func send(_ latitude: Double) {
        TepPlatformLocation.send(.place(TepPlace(latitude: latitude, longitude: 0, accuracy: 5, date: Date())))
    }
    /// What managers are told goes through the main thread's queue.
    private func settle() async { for _ in 0..<20 { await Task.yield() } }

    @Test("The person is asked once, and the locations start with the answer")
    func asks() async {
        TepPlatformLocation.setHost(host, access: .notDetermined)
        let manager = CLLocationManager(), old = OldEar(), other = CLLocationManager()
        manager.delegate = ear
        other.delegate = old
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        await settle()
        #expect(host.calls == ["ask"] && ear.heard == ["access notDetermined"])
        TepPlatformLocation.send(.access(.precise))
        #expect(host.calls == ["ask", "start 100"])
        send(1)
        #expect(ear.heard == ["access notDetermined", "access authorizedWhenInUse", "at 1.0"])
        #expect(old.heard == [.notDetermined, .authorizedWhenInUse] && other.location?.coordinate.latitude == 1)
        manager.requestWhenInUseAuthorization()
        manager.stopUpdatingLocation()
        await settle()
        send(2)
        #expect(host.calls == ["ask", "start 100", "stop"] && ear.heard.last == "at 1.0")
    }

    @Test("One location ends its request; the most exact wish counts, and small steps don't")
    func shares() async {
        TepPlatformLocation.setHost(host, access: .approximate)
        let coarse = CLLocationManager(), once = CLLocationManager(), second = Ear()
        (coarse.desiredAccuracy, coarse.distanceFilter, coarse.delegate) = (kCLLocationAccuracyKilometer, 1000, ear)
        once.delegate = second
        coarse.startUpdatingLocation()
        await settle()
        once.requestLocation()
        await settle()
        #expect(coarse.accuracyAuthorization == .reducedAccuracy)
        for latitude in [1, 1.001, 1.1] { send(latitude) }
        #expect(ear.heard.dropFirst() == ["at 1.0", "at 1.1"])
        #expect(second.heard.dropFirst() == ["at 1.0"])
        #expect(host.calls == ["start 1000", "start 0", "start 1000"])
        TepPlatformLocation.send(.failed)
        #expect(ear.heard.last == "failed locationUnknown")
        TepPlatformLocation.send(.access(.denied))
        #expect(ear.heard.suffix(2) == ["access denied", "failed denied"] && host.calls.last == "stop")
    }

    @Test("A manager that is gone stops the device")
    func gone() async {
        TepPlatformLocation.setHost(host, access: .precise)
        var manager: CLLocationManager? = CLLocationManager()
        manager?.startUpdatingLocation()
        await settle()
        #expect(host.calls == ["start 0"])
        manager = nil
        await settle()
        #expect(host.calls == ["start 0", "stop"])
    }

    @Test("Live updates ask, say what is going on, and stop with their loop")
    func live() async throws {
        TepPlatformLocation.setHost(host, access: .notDetermined)
        var seen: [String] = []
        for try await update in CLLocationUpdate.liveUpdates() {
            if let location = update.location { seen.append("at \(location.coordinate.latitude)"); break }
            seen.append(update.authorizationRequestInProgress ? "asking" : update.authorizationDenied ? "denied" : "?")
            if seen.count == 1 { TepPlatformLocation.send(.access(.denied)) } else {
                TepPlatformLocation.send(.access(.precise))
                send(3)
            }
        }
        #expect(seen == ["asking", "denied", "at 3.0"])
        await settle()
        #expect(host.calls == ["ask", "start 0", "stop"])
    }

    @Test("Without a host it is denied")
    func none() async {
        let manager = CLLocationManager()
        manager.delegate = ear
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
        await settle()
        #expect(ear.heard == ["access denied", "failed denied"])
    }

    @Test("What crosses over to Android and back")
    func wire() throws {
        var sent: [WireLocationCommand] = []
        AndroidLocation { sent.append($0) }.start(accuracy: .greatestFiniteMagnitude)
        #expect(sent == [WireLocationCommand(action: .start, accuracy: 100_000)])
        let place = try #require(AndroidLocation.place([1, 2, 5, 1_000, 30, 4, 90, 3]))
        #expect(place.date == Date(timeIntervalSince1970: 1) && place.altitude == 30 && place.altitudeAccuracy == 4 && place.course == 90 && place.speed == 3)
        #expect(AndroidLocation.place([1, 2]) == nil)
    }
}
