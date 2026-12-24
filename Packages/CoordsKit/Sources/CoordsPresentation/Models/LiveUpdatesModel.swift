import Foundation

public struct LiveUpdatesModel: Equatable, Sendable {
    public let endsAt: Date?

    public var isOn: Bool { endsAt != nil }
}
