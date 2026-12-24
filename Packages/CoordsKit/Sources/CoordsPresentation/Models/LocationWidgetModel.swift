import CoordsDomain
import Foundation

public struct LocationWidgetModel: Equatable, Sendable {
    public struct Detail: Equatable, Identifiable, Sendable {
        public let name: String
        public let value: String
        public var id: String { name }
    }

    public let latitudeText: String
    public let longitudeText: String
    public let accuracyText: String?
    public let altitudeText: String?
    public let details: [Detail]
    public let fixTimeText: String

    public init(coordinate: Coordinate) {
        latitudeText = CoordinateFormatter.latitude(coordinate)
        longitudeText = CoordinateFormatter.longitude(coordinate)
        accuracyText = CoordinateFormatter.accuracy(coordinate)
        altitudeText = CoordinateFormatter.altitude(coordinate)
        details = CoordinateFormat.allCases.map { format in
            Detail(name: format.rawValue, value: CoordinateFormatter.string(coordinate, format: format))
        }
        fixTimeText = CoordinateFormatter.fixTime(coordinate.timestamp)
    }
}
