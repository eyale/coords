import Foundation

public protocol MapProvider: Sendable {
    var id: String { get }
    var name: String { get }
    func url(for coordinate: Coordinate) -> URL?
}
