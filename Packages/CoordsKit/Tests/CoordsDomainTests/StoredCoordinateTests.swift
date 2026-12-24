import CoordsDomain
import Foundation
import os
import Testing

private final class InMemoryStore: LastCoordinateStore {
    private let storage = OSAllocatedUnfairLock<Coordinate?>(initialState: nil)

    init(_ coordinate: Coordinate? = nil) {
        storage.withLock { $0 = coordinate }
    }

    func save(_ coordinate: Coordinate) {
        storage.withLock { $0 = coordinate }
    }

    func load() -> Coordinate? {
        storage.withLock { $0 }
    }
}

@MainActor
private final class FetchStub: FetchCurrentLocationUseCase {
    private let result: Result<Coordinate, any Error>
    private(set) var executeCount = 0

    init(_ result: Result<Coordinate, any Error>) {
        self.result = result
    }

    func execute() async throws -> Coordinate {
        executeCount += 1
        return try result.get()
    }
}

private let start = Date(timeIntervalSince1970: 1_800_000_000)

private func fix(latitude: Double = 50, after seconds: TimeInterval = 0, accuracy: Double? = 5) -> Coordinate {
    Coordinate(
        latitude: latitude,
        longitude: 30,
        horizontalAccuracyMeters: accuracy,
        timestamp: start.addingTimeInterval(seconds)
    )
}

struct CoordinateQualityTests {
    private let policy = CoordinateQualityPolicy()

    @Test func distanceOfOneLatitudeDegree() {
        #expect(abs(fix(latitude: 50).distanceMeters(to: fix(latitude: 51)) - 111_195) < 1)
    }

    @Test func distanceAcrossTheDateLineIsShort() {
        let west = Coordinate(latitude: 0, longitude: -179.9999, horizontalAccuracyMeters: 5, timestamp: start)
        let east = Coordinate(latitude: 0, longitude: 179.9999, horizontalAccuracyMeters: 5, timestamp: start)
        #expect(west.distanceMeters(to: east) < 25)
    }

    @Test func keepsSharperRecentFixFromTheSamePlace() {
        #expect(policy.preferred(current: fix(), candidate: fix(after: 60, accuracy: 50)) == fix())
    }

    @Test func takesEquallySharpNewerFix() {
        #expect(policy.preferred(current: fix(), candidate: fix(after: 60)) == fix(after: 60))
    }

    @Test func takesRoughFixAfterMovingAway() {
        let moved = fix(latitude: 50.01, after: 60, accuracy: 50)
        #expect(policy.preferred(current: fix(), candidate: moved) == moved)
    }

    @Test func takesRoughFixWhenTheSharpOneIsOld() {
        let later = fix(after: 301, accuracy: 50)
        #expect(policy.preferred(current: fix(), candidate: later) == later)
    }

    @Test func neverGoesBackInTime() {
        #expect(policy.preferred(current: fix(after: 60), candidate: fix(accuracy: 1)) == fix(after: 60))
    }

    @Test func guardedStoreIgnoresRoughFix() {
        let store = InMemoryStore(fix())
        QualityGuardedCoordinateStore(store: store).save(fix(after: 60, accuracy: 50))
        #expect(store.load() == fix())
    }
}

@MainActor
struct RefreshStoredCoordinateUseCaseTests {
    private func makeSUT(stored: Coordinate?, fetch: FetchStub, ageSeconds: TimeInterval) -> DefaultRefreshStoredCoordinateUseCase {
        DefaultRefreshStoredCoordinateUseCase(
            store: InMemoryStore(stored),
            fetchCurrentLocation: fetch,
            now: { start.addingTimeInterval(ageSeconds) }
        )
    }

    @Test func freshStoredFixSkipsLocation() async {
        let fetch = FetchStub(.success(fix(latitude: 51, after: 299)))
        #expect(await makeSUT(stored: fix(), fetch: fetch, ageSeconds: 299).execute() == fix())
        #expect(fetch.executeCount == 0)
    }

    @Test func staleFixIsReplaced() async {
        let newer = fix(latitude: 51, after: 301)
        let fetch = FetchStub(.success(newer))
        #expect(await makeSUT(stored: fix(), fetch: fetch, ageSeconds: 301).execute() == newer)
    }

    @Test func failureKeepsTheStoredFix() async {
        let fetch = FetchStub(.failure(LocationError.permissionDenied))
        #expect(await makeSUT(stored: fix(), fetch: fetch, ageSeconds: 9_000).execute() == fix())
    }

    @Test func nothingStoredAndNoLocationGivesNothing() async {
        let fetch = FetchStub(.failure(LocationError.timedOut))
        #expect(await makeSUT(stored: nil, fetch: fetch, ageSeconds: 0).execute() == nil)
    }
}
