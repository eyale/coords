import Foundation

@MainActor
public protocol LiveLocationRepository: AnyObject, Sendable {
    func liveCoordinates() -> AsyncThrowingStream<Coordinate, any Error>
}
