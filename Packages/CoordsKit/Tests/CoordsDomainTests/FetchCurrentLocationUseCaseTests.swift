import CoordsDomain
import Foundation
import Testing

@MainActor
private final class HangingLocationRepository: LocationRepository {
    func currentLocation() async throws -> Coordinate {
        try await Task.sleep(for: .seconds(3600))
        throw LocationError.unavailable
    }
}

@MainActor
private final class StubLocationRepository: LocationRepository {
    let coordinate: Coordinate

    init(coordinate: Coordinate) {
        self.coordinate = coordinate
    }

    func currentLocation() async throws -> Coordinate {
        coordinate
    }
}

@MainActor
struct FetchCurrentLocationUseCaseTests {
    @Test func timesOutWhenRepositoryNeverAnswers() async {
        let sut = DefaultFetchCurrentLocationUseCase(
            repository: HangingLocationRepository(),
            timeout: .milliseconds(50)
        )
        await #expect(throws: LocationError.timedOut) {
            try await sut.execute()
        }
    }

    @Test func returnsCoordinateBeforeTimeout() async throws {
        let point = Coordinate(latitude: 1, longitude: 2, horizontalAccuracyMeters: nil, timestamp: .now)
        let sut = DefaultFetchCurrentLocationUseCase(repository: StubLocationRepository(coordinate: point))
        #expect(try await sut.execute() == point)
    }
}
