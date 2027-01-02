import Foundation
import TepCore

open class CLPlacemark: NSObject, @unchecked Sendable {
    package let address: TepAddress
    public let location: CLLocation?
    open var name: String?

    package init(_ address: TepAddress, location: CLLocation?) {
        (self.address, self.location, name) = (address, location, address.name)
    }

    public var thoroughfare: String? { address.street }
    public var subThoroughfare: String? { address.number }
    public var locality: String? { address.city }
    public var subLocality: String? { address.district }
    public var administrativeArea: String? { address.state }
    public var subAdministrativeArea: String? { address.county }
    public var postalCode: String? { address.postalCode }
    public var country: String? { address.country }
    public var isoCountryCode: String? { address.countryCode }
    /// Not known.
    public var timeZone: TimeZone? { nil }
}

/// Android looks addresses up. Windows and Linux have no service for it, so each search fails there with `CLError.network`.
open class CLGeocoder: NSObject, @unchecked Sendable {
    public typealias CLGeocodeCompletionHandler = ([CLPlacemark]?, (any Error)?) -> Void

    private let lock = NSLock()
    private var waiting: CheckedContinuation<[TepAddress], any Error>?
    private var number = 0

    public override init() { super.init() }

    open var isGeocoding: Bool { lock.withLock { waiting != nil } }

    open func geocodeAddressString(_ addressString: String) async throws -> [CLPlacemark] { try await find(.text(addressString)) }

    open func reverseGeocodeLocation(_ location: CLLocation) async throws -> [CLPlacemark] {
        try await find(.place(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude))
    }

    /// In the language that the device has.
    open func reverseGeocodeLocation(_ location: CLLocation, preferredLocale locale: Locale?) async throws -> [CLPlacemark] {
        try await reverseGeocodeLocation(location)
    }

    open func geocodeAddressString(_ addressString: String, completionHandler: @escaping CLGeocodeCompletionHandler) {
        tell(completionHandler) { try await $0.geocodeAddressString(addressString) }
    }

    open func reverseGeocodeLocation(_ location: CLLocation, completionHandler: @escaping CLGeocodeCompletionHandler) {
        tell(completionHandler) { try await $0.reverseGeocodeLocation(location) }
    }

    open func cancelGeocode() { end(nil, .failure(CLError(.geocodeCanceled))) }

    private func tell(_ handler: @escaping CLGeocodeCompletionHandler, _ work: @escaping @Sendable (CLGeocoder) async throws -> [CLPlacemark]) {
        nonisolated(unsafe) let handler = handler
        Task { @MainActor in
            do { handler(try await work(self), nil) } catch { handler(nil, error) }
        }
    }

    /// An answer that comes after its search was canceled is not for the next one.
    private func end(_ search: Int?, _ result: Result<[TepAddress], any Error>) {
        let next: CheckedContinuation<[TepAddress], any Error>? = lock.withLock {
            guard search == nil || search == number else { return nil }
            defer { waiting = nil }
            return waiting
        }
        next?.resume(with: result)
    }

    /// One at a time: another search ends the one before.
    private func find(_ search: TepAddressSearch) async throws -> [CLPlacemark] {
        cancelGeocode()
        let found = try await withCheckedThrowingContinuation { next in
            let id = lock.withLock {
                waiting = next
                number += 1
                return number
            }
            Task { @MainActor in
                guard let find = TepPlatformLocation.findAddresses else { return self.end(id, .failure(CLError(.network))) }
                find(search) { self.end(id, $0.map(Result.success) ?? .failure(CLError(.network))) }
            }
        }
        guard !found.isEmpty else { throw CLError(.geocodeFoundNoResult) }
        return found.map { address in
            CLPlacemark(address, location: address.latitude.flatMap { latitude in
                address.longitude.map { CLLocation(latitude: latitude, longitude: $0) }
            })
        }
    }
}
