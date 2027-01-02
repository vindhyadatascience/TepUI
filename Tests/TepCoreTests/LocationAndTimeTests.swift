import Foundation
import Testing
import TepCoreLocation
import TepCoreMedia

@Suite("CoreLocation and CoreMedia stand-ins")
struct LocationAndTimeTests {
    @Test("Distances between places")
    func distance() {
        let paris = CLLocation(latitude: 48.8566, longitude: 2.3522), london = CLLocation(latitude: 51.5074, longitude: -0.1278)
        #expect(abs(paris.distance(from: london) - 343_900) < 2_000)
        #expect(paris.distance(from: paris) == 0)
        // Across the date line.
        #expect(abs(CLLocation(latitude: 0, longitude: 179.5).distance(from: CLLocation(latitude: 0, longitude: -179.5)) - 111_195) < 10)
        #expect(!CLLocationCoordinate2DIsValid(kCLLocationCoordinate2DInvalid))
    }

    @Test("Times add up without rounding, and compare across scales")
    func times() {
        let third = CMTime(value: 1, timescale: 3), quarter = CMTime(value: 1, timescale: 4)
        #expect(third + quarter == CMTime(value: 7, timescale: 12))
        #expect((third - quarter).seconds == 1.0 / 12)
        #expect(CMTime(value: 30, timescale: 600) == CMTime(value: 1, timescale: 20))
        #expect(Set([CMTime(value: 30, timescale: 600), CMTime(value: 1, timescale: 20)]).count == 1)
        #expect(CMTime(seconds: 1.5, preferredTimescale: 600).value == 900)
        #expect(CMTime(value: -5, timescale: 2).convertScale(1, method: .default).value == -3)
        #expect(CMTime(value: -5, timescale: 2).convertScale(1, method: .roundTowardZero).value == -2)
        #expect(third.convertScale(10, method: .default).hasBeenRounded)
        #expect([.invalid, .indefinite, .positiveInfinity, third, .negativeInfinity].sorted() == [.negativeInfinity, third, .positiveInfinity, .indefinite, CMTime.invalid])
        #expect(!CMTime.invalid.isValid && CMTime.indefinite.seconds.isNaN && (third + .positiveInfinity).seconds == .infinity)
        let range = CMTimeRange(start: quarter, end: third)
        #expect(range.end == third && range.containsTime(quarter) && !range.containsTime(third))
    }
}
