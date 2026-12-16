import CoordsDomain
import Foundation

public struct CoordinateComplicationModel: Equatable, Sendable {
    public let latitudeText: String
    public let longitudeText: String
    public let compactText: String
    public let updatedAt: Date

    public init(coordinate: Coordinate) {
        latitudeText = CoordinateFormatter.compactLatitude(coordinate)
        longitudeText = CoordinateFormatter.compactLongitude(coordinate)
        compactText = CoordinateFormatter.shortPair(coordinate)
        updatedAt = coordinate.timestamp
    }
}
