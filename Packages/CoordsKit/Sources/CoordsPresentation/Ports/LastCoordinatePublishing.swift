import CoordsDomain

@MainActor
public protocol LastCoordinatePublishing {
    func publish(_ coordinate: Coordinate)
}
