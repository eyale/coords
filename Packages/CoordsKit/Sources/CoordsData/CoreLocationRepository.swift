#if os(iOS)
import CoordsDomain
import CoreLocation

/// `LocationRepository` backed by `CLLocationManager`.
/// Bridges the delegate callbacks to async/await with checked continuations.
@MainActor
public final class CoreLocationRepository: NSObject, LocationRepository {
    private let manager: CLLocationManager
    private var authorizationContinuation: CheckedContinuation<CLAuthorizationStatus, Never>?
    private var locationContinuation: CheckedContinuation<Coordinate, any Error>?

    override public init() {
        manager = CLLocationManager()
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    public func currentLocation() async throws -> Coordinate {
        let status = await authorizationStatus()
        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            throw LocationError.permissionDenied
        }

        // Only one request in flight: a new one replaces the previous.
        locationContinuation?.resume(throwing: LocationError.cancelled)
        locationContinuation = nil

        return try await withCheckedThrowingContinuation { continuation in
            locationContinuation = continuation
            manager.requestLocation()
        }
    }

    private func authorizationStatus() async -> CLAuthorizationStatus {
        let current = manager.authorizationStatus
        guard current == .notDetermined else { return current }
        return await withCheckedContinuation { continuation in
            authorizationContinuation = continuation
            manager.requestWhenInUseAuthorization()
        }
    }

    private func finish(with result: Result<Coordinate, LocationError>) {
        guard let continuation = locationContinuation else { return }
        locationContinuation = nil
        continuation.resume(with: result.mapError { $0 as any Error })
    }
}

extension CoreLocationRepository: CLLocationManagerDelegate {
    nonisolated public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated {
            guard status != .notDetermined, let continuation = authorizationContinuation else { return }
            authorizationContinuation = nil
            continuation.resume(returning: status)
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        let coordinate = Coordinate(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            horizontalAccuracy: location.horizontalAccuracy >= 0 ? location.horizontalAccuracy : nil,
            timestamp: location.timestamp,
            altitude: location.verticalAccuracy > 0 ? location.altitude : nil
        )
        MainActor.assumeIsolated {
            finish(with: .success(coordinate))
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let mapped: LocationError
        if let clError = error as? CLError, clError.code == .denied {
            mapped = .permissionDenied
        } else {
            mapped = .unavailable
        }
        MainActor.assumeIsolated {
            finish(with: .failure(mapped))
        }
    }
}
#endif
