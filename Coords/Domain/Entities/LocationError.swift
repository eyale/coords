import Foundation

enum LocationError: Error, Equatable {
    /// The user denied or restricted location access for the app.
    case permissionDenied
    /// Location Services are turned off or the position could not be found.
    case unavailable
    /// A newer request replaced this one.
    case cancelled
}
