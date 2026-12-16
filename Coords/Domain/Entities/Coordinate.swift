import Foundation

/// A point on Earth captured at a moment in time.
struct Coordinate: Equatable, Sendable {
    let latitude: Double
    let longitude: Double
    /// Radius of uncertainty in metres. `nil` when unknown.
    let horizontalAccuracy: Double?
    let timestamp: Date
    /// Metres above sea level. `nil` when the device couldn't measure it.
    var altitude: Double? = nil
}
