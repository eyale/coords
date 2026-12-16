public struct HeadingBadgeModel: Equatable, Sendable {
    public let text: String
    public let northArrowRotationDegrees: Double

    public var accessibilityLabel: String {
        "Heading \(text)"
    }
}
