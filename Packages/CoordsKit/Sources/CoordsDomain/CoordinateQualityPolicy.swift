import Foundation

public struct CoordinateQualityPolicy: Sendable {
    public static let defaultFreshnessSeconds: TimeInterval = 5 * 60

    private let freshnessSeconds: TimeInterval

    public init(freshnessSeconds: TimeInterval = CoordinateQualityPolicy.defaultFreshnessSeconds) {
        self.freshnessSeconds = freshnessSeconds
    }

    public func isFresh(_ coordinate: Coordinate, at date: Date) -> Bool {
        date.timeIntervalSince(coordinate.timestamp) < freshnessSeconds
    }

    public func preferred(current: Coordinate?, candidate: Coordinate) -> Coordinate {
        guard let current else { return candidate }
        guard candidate.timestamp >= current.timestamp else { return current }
        let isCurrentStillValid = isFresh(current, at: candidate.timestamp) && isSamePlace(current, candidate)
        return isCurrentStillValid && isSharper(current, than: candidate) ? current : candidate
    }

    private func isSharper(_ coordinate: Coordinate, than other: Coordinate) -> Bool {
        guard let accuracy = coordinate.horizontalAccuracyMeters else { return false }
        guard let otherAccuracy = other.horizontalAccuracyMeters else { return true }
        return accuracy < otherAccuracy
    }

    private func isSamePlace(_ current: Coordinate, _ candidate: Coordinate) -> Bool {
        let uncertaintyMeters = max(current.horizontalAccuracyMeters ?? 0, candidate.horizontalAccuracyMeters ?? 0)
        return current.distanceMeters(to: candidate) <= uncertaintyMeters
    }
}
