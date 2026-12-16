import Foundation

@MainActor
public protocol LocationRepository: AnyObject, Sendable {
    func currentLocation() async throws -> Coordinate
}
