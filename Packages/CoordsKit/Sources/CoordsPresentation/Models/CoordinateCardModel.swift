import CoordsDomain
import Foundation

public struct CoordinateCardModel: Equatable, Sendable {
    public let latitudeText: String
    public let longitudeText: String
    public let secondaryFormatName: String
    public let secondaryValueText: String
    public let accuracyText: String?
    public let altitudeText: String?
    public let updatedAt: Date
    public let isRefreshing: Bool
    public let isCopyConfirmed: Bool

    public var secondaryAccessibilityLabel: String {
        "\(secondaryFormatName): \(secondaryValueText)"
    }

    public var copyAccessibilityLabel: String {
        isCopyConfirmed ? "Copied" : "Copy coordinates"
    }

    public init(coordinate: Coordinate, secondaryFormat: CoordinateFormat, isRefreshing: Bool, isCopyConfirmed: Bool) {
        latitudeText = CoordinateFormatter.latitude(coordinate)
        longitudeText = CoordinateFormatter.longitude(coordinate)
        secondaryFormatName = secondaryFormat.rawValue
        secondaryValueText = CoordinateFormatter.string(coordinate, format: secondaryFormat)
        accuracyText = CoordinateFormatter.accuracy(coordinate)
        altitudeText = CoordinateFormatter.altitude(coordinate)
        updatedAt = coordinate.timestamp
        self.isRefreshing = isRefreshing
        self.isCopyConfirmed = isCopyConfirmed
    }
}
