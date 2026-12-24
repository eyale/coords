#if os(iOS) || os(watchOS)
import CoordsDomain
import CoreLocation
import Foundation

@MainActor
public final class CoreLocationLiveRepository: NSObject, LiveLocationRepository {
    private static let settledAccuracyMeters: CLLocationAccuracy = 10
    private static let settledDistanceFilterMeters: CLLocationDistance = 10

    private let manager = CLLocationManager()
    private var activeContinuation: AsyncThrowingStream<Coordinate, any Error>.Continuation?
    private var activeStreamID: UUID?

    override public init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        #if os(iOS)
        manager.pausesLocationUpdatesAutomatically = false
        #endif
    }

    public func liveCoordinates() -> AsyncThrowingStream<Coordinate, any Error> {
        let (stream, continuation) = AsyncThrowingStream<Coordinate, any Error>.makeStream(
            bufferingPolicy: .bufferingNewest(1)
        )
        guard manager.authorizationStatus.allowsLocationUpdates else {
            continuation.finish(throwing: LocationError.permissionDenied)
            return stream
        }
        let streamID = UUID()
        activeContinuation?.finish()
        activeContinuation = continuation
        activeStreamID = streamID
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.stopUpdating(streamID: streamID)
            }
        }
        manager.distanceFilter = kCLDistanceFilterNone
        manager.allowsBackgroundLocationUpdates = true
        manager.startUpdatingLocation()
        return stream
    }

    private func deliver(_ coordinate: Coordinate) {
        reduceWakeupsOnceAccurate(coordinate)
        activeContinuation?.yield(coordinate)
    }

    private func reduceWakeupsOnceAccurate(_ coordinate: Coordinate) {
        guard
            manager.distanceFilter != Self.settledDistanceFilterMeters,
            let accuracy = coordinate.horizontalAccuracyMeters,
            accuracy <= Self.settledAccuracyMeters
        else { return }
        manager.distanceFilter = Self.settledDistanceFilterMeters
    }

    private func stopUpdating(streamID: UUID) {
        guard activeStreamID == streamID else { return }
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        activeContinuation = nil
        activeStreamID = nil
    }
}

extension CoreLocationLiveRepository: CLLocationManagerDelegate {
    nonisolated public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last, location.horizontalAccuracy >= 0 else { return }
        let coordinate = Coordinate(location: location)
        MainActor.assumeIsolated {
            deliver(coordinate)
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        let locationError = LocationError(coreLocationError: error)
        guard locationError == .permissionDenied else { return }
        MainActor.assumeIsolated {
            activeContinuation?.finish(throwing: locationError)
        }
    }
}
#endif
