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
}
