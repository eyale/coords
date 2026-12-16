import CoordsDomain
import Foundation

public struct SharedLastCoordinateStore: LastCoordinateStore {
    public static let appGroupIdentifier = "group.com.dev.honcharov.coords"
    private static let storageKey = "lastCoordinate"

    private let suiteName: String

    public init(suiteName: String = SharedLastCoordinateStore.appGroupIdentifier) {
        self.suiteName = suiteName
    }

    public func save(_ coordinate: Coordinate) {
        guard let data = try? JSONEncoder().encode(coordinate) else { return }
        defaults?.set(data, forKey: Self.storageKey)
    }

    public func load() -> Coordinate? {
        guard let data = defaults?.data(forKey: Self.storageKey) else { return nil }
        return try? JSONDecoder().decode(Coordinate.self, from: data)
    }

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }
}
