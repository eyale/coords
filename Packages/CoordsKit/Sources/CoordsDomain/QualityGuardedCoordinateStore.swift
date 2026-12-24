import Foundation

public struct QualityGuardedCoordinateStore: LastCoordinateStore {
    private let store: any LastCoordinateStore
    private let policy: CoordinateQualityPolicy

    public init(store: any LastCoordinateStore, policy: CoordinateQualityPolicy = CoordinateQualityPolicy()) {
        self.store = store
        self.policy = policy
    }

    public func save(_ coordinate: Coordinate) {
        let current = store.load()
        let preferred = policy.preferred(current: current, candidate: coordinate)
        guard preferred != current else { return }
        store.save(preferred)
    }

    public func load() -> Coordinate? {
        store.load()
    }
}
