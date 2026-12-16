import Foundation

/// Abstraction over the device's location source (Dependency Inversion).
@MainActor
public protocol LocationRepository: AnyObject {
    /// Asks for permission when needed, then returns a single fresh position.
    func currentLocation() async throws -> Coordinate
}
