import Foundation

/// A point on Earth captured at a moment in time.
public struct Coordinate: Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double
    /// Radius of uncertainty in metres. `nil` when unknown.
    public let horizontalAccuracy: Double?
    public let timestamp: Date
    /// Metres above sea level. `nil` when the device couldn't measure it.
    public let altitude: Double?

    public init(
        latitude: Double,
        longitude: Double,
        horizontalAccuracy: Double?,
        timestamp: Date,
        altitude: Double? = nil
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.horizontalAccuracy = horizontalAccuracy
        self.timestamp = timestamp
        self.altitude = altitude
    }
}
