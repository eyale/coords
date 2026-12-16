import Foundation

@MainActor
public protocol FetchCurrentLocationUseCase {
    func execute() async throws -> Coordinate
}

public final class DefaultFetchCurrentLocationUseCase: FetchCurrentLocationUseCase {
    private let repository: any LocationRepository

    public init(repository: any LocationRepository) {
        self.repository = repository
    }

    public func execute() async throws -> Coordinate {
        try await repository.currentLocation()
    }
}
