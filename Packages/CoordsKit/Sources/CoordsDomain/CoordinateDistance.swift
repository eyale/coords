import Foundation

public extension Coordinate {
    private static let meanEarthRadiusMeters = 6_371_008.8
    private static let radiansPerDegree = Double.pi / 180

    func distanceMeters(to other: Coordinate) -> Double {
        let latitudeRadians = latitude * Self.radiansPerDegree
        let otherLatitudeRadians = other.latitude * Self.radiansPerDegree
        let halfLatitudeDelta = (otherLatitudeRadians - latitudeRadians) / 2
        let halfLongitudeDelta = (other.longitude - longitude) * Self.radiansPerDegree / 2
        let haversine = pow(sin(halfLatitudeDelta), 2)
            + cos(latitudeRadians) * cos(otherLatitudeRadians) * pow(sin(halfLongitudeDelta), 2)
        return 2 * Self.meanEarthRadiusMeters * asin(min(1, sqrt(haversine)))
    }
}
