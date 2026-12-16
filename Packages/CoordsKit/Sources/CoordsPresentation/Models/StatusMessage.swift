public struct StatusMessage: Equatable, Sendable {
    public let systemImage: String
    public let title: String
    public let message: String
    public let actionTitle: String

    static let locationDenied = StatusMessage(
        systemImage: "location.slash",
        title: "Location access is off",
        message: "Turn on location for Coords in Settings to see your coordinates.",
        actionTitle: "Open Settings"
    )

    static let locationFailed = StatusMessage(
        systemImage: "location.magnifyingglass",
        title: "Can't find you yet",
        message: "Check that Location Services are on, then try again. Moving closer to a window helps.",
        actionTitle: "Try again"
    )

    static let watchLocationDenied = StatusMessage(
        systemImage: "location.slash",
        title: "Location is off",
        message: "Allow Coords in Settings › Privacy & Security › Location Services on your watch.",
        actionTitle: "Try again"
    )
}
