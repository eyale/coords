import Foundation

/// Strategy for opening a coordinate in a maps app.
/// Add a new app by adding a new conforming type; nothing else changes (Open/Closed).
public protocol MapProvider: Sendable {
    var id: String { get }
    var name: String { get }
    func url(for coordinate: Coordinate) -> URL?
}
