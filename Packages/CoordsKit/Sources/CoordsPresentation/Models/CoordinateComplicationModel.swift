import CoordsDomain
import Foundation

public struct CoordinateComplicationModel: Equatable, Sendable {
    public let latitudeText: String
    public let longitudeText: String
    public let shortLatitudeText: String
    public let shortLongitudeText: String
    public let pairText: String
    public let accuracyText: String?
    public let fixTimeText: String

    public init(coordinate: Coordinate) {
        latitudeText = CoordinateFormatter.latitude(coordinate)
        longitudeText = CoordinateFormatter.longitude(coordinate)
        shortLatitudeText = CoordinateFormatter.short(coordinate.latitude)
        shortLongitudeText = CoordinateFormatter.short(coordinate.longitude)
        pairText = CoordinateFormatter.compactPair(coordinate)
        accuracyText = CoordinateFormatter.accuracy(coordinate)
        fixTimeText = CoordinateFormatter.fixTime(coordinate.timestamp)
    }
}
