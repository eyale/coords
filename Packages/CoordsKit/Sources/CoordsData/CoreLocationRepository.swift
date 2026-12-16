#if os(iOS) || os(watchOS)
import CoordsDomain
import CoreLocation
import Foundation

@MainActor
public final class CoreLocationRepository: NSObject, LocationRepository {
    private let manager: CLLocationManager
    private var authorizationWaiters: [CheckedContinuation<CLAuthorizationStatus, Never>] = []
    private var pendingLocationRequest: PendingLocationRequest?

    override public init() {
        manager = CLLocationManager()
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    public func currentLocation() async throws -> Coordinate {
        let status = await resolvedAuthorizationStatus()
        guard status.allowsLocationUpdates else { throw LocationError.permissionDenied }
        try Task.checkCancellation()

        completePendingLocationRequest(with: .failure(.cancelled))
        let requestID = UUID()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                pendingLocationRequest = PendingLocationRequest(id: requestID, continuation: continuation)
                manager.requestLocation()
            }
        } onCancel: {
            Task { @MainActor [weak self] in
                self?.completePendingLocationRequest(with: .failure(.cancelled), onlyIfID: requestID)
            }
        }
    }

    private func resolvedAuthorizationStatus() async -> CLAuthorizationStatus {
        let current = manager.authorizationStatus
        guard current == .notDetermined else { return current }
        return await withCheckedContinuation { continuation in
            authorizationWaiters.append(continuation)
            if authorizationWaiters.count == 1 {
                manager.requestWhenInUseAuthorization()
            }
        }
    }

    private func resumeAuthorizationWaiters(with status: CLAuthorizationStatus) {
        let waiters = authorizationWaiters
        authorizationWaiters.removeAll()
        waiters.forEach { $0.resume(returning: status) }
    }

    private func completePendingLocationRequest(
        with result: Result<Coordinate, LocationError>,
        onlyIfID expectedID: UUID? = nil
    ) {
        guard let request = pendingLocationRequest else { return }
        if let expectedID, request.id != expectedID { return }
        pendingLocationRequest = nil
        request.continuation.resume(with: result.mapError { $0 as any Error })
    }
}

private struct PendingLocationRequest {
    let id: UUID
    let continuation: CheckedContinuation<Coordinate, any Error>
}

extension CoreLocationRepository: CLLocationManagerDelegate {
    nonisolated public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        guard status != .notDetermined else { return }
        MainActor.assumeIsolated {
            resumeAuthorizationWaiters(with: status)
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        let coordinate = Coordinate(location: location)
        MainActor.assumeIsolated {
            completePendingLocationRequest(with: .success(coordinate))
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let locationError = LocationError(coreLocationError: error)
        MainActor.assumeIsolated {
            completePendingLocationRequest(with: .failure(locationError))
        }
    }
}

private extension CLAuthorizationStatus {
    var allowsLocationUpdates: Bool {
        self == .authorizedWhenInUse || self == .authorizedAlways
    }
}

private extension Coordinate {
    init(location: CLLocation) {
        let hasHorizontalAccuracy = location.horizontalAccuracy >= 0
        let hasAltitude = location.verticalAccuracy > 0
        self.init(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            horizontalAccuracyMeters: hasHorizontalAccuracy ? location.horizontalAccuracy : nil,
            timestamp: location.timestamp,
            altitudeMeters: hasAltitude ? location.altitude : nil
        )
    }
}

private extension LocationError {
    init(coreLocationError: any Error) {
        let isDenied = (coreLocationError as? CLError)?.code == .denied
        self = isDenied ? .permissionDenied : .unavailable
    }
}
#endif
