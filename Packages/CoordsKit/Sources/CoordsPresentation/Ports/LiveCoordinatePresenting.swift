import CoordsDomain
import Foundation

@MainActor
public protocol LiveCoordinatePresenting {
    func begin(with coordinate: Coordinate, endsAt: Date)
    func update(_ coordinate: Coordinate)
    func end()
}
