#if os(iOS) || os(watchOS)
import CoordsDomain
import CoreLocation

extension CLAuthorizationStatus {
    var allowsLocationUpdates: Bool {
        self == .authorizedWhenInUse || self == .authorizedAlways
    }
}

extension Coordinate {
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

extension LocationError {
    init(coreLocationError: any Error) {
        let isDenied = (coreLocationError as? CLError)?.code == .denied
        self = isDenied ? .permissionDenied : .unavailable
    }
}
#endif
