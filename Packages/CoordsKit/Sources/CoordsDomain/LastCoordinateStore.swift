import Foundation

public protocol LastCoordinateStore: Sendable {
    func save(_ coordinate: Coordinate)
    func load() -> Coordinate?
}
