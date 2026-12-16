import Foundation

public enum LocationError: Error, Equatable, Sendable {
    case permissionDenied
    case unavailable
    case cancelled
    case timedOut
}
