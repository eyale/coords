import Foundation

@MainActor
public protocol RefreshStoredCoordinateUseCase {
    func execute() async -> Coordinate?
}

public final class DefaultRefreshStoredCoordinateUseCase: RefreshStoredCoordinateUseCase {
    private let store: any LastCoordinateStore
    private let fetchCurrentLocation: any FetchCurrentLocationUseCase
    private let policy: CoordinateQualityPolicy
    private let now: @MainActor () -> Date

    public init(
        store: any LastCoordinateStore,
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        policy: CoordinateQualityPolicy = CoordinateQualityPolicy(),
        now: @escaping @MainActor () -> Date = { Date() }
    ) {
        self.store = store
        self.fetchCurrentLocation = fetchCurrentLocation
        self.policy = policy
        self.now = now
    }

    public func execute() async -> Coordinate? {
        if let stored = store.load(), policy.isFresh(stored, at: now()) { return stored }
        if let coordinate = try? await fetchCurrentLocation.execute() {
            store.save(coordinate)
        }
        return store.load()
    }
}
