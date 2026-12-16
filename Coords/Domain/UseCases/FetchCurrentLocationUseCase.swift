import Foundation

@MainActor
protocol FetchCurrentLocationUseCase {
    func execute() async throws -> Coordinate
}

final class DefaultFetchCurrentLocationUseCase: FetchCurrentLocationUseCase {
    private let repository: LocationRepository

    init(repository: LocationRepository) {
        self.repository = repository
    }

    func execute() async throws -> Coordinate {
        try await repository.currentLocation()
    }
}
