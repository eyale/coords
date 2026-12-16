import Foundation

public struct Coordinate: Codable, Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double
    public let horizontalAccuracyMeters: Double?
    public let timestamp: Date
    public let altitudeMeters: Double?

    public init(
        latitude: Double,
        longitude: Double,
        horizontalAccuracyMeters: Double?,
        timestamp: Date,
        altitudeMeters: Double? = nil
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.horizontalAccuracyMeters = horizontalAccuracyMeters
        self.timestamp = timestamp
        self.altitudeMeters = altitudeMeters
    }
}
