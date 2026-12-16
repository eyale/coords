import Foundation

@MainActor
public protocol FetchCurrentLocationUseCase {
    func execute() async throws -> Coordinate
}

public final class DefaultFetchCurrentLocationUseCase: FetchCurrentLocationUseCase {
    public static let defaultTimeout = Duration.seconds(15)

    private let repository: any LocationRepository
    private let timeout: Duration
    private let clock: any Clock<Duration>

    public init(
        repository: any LocationRepository,
        timeout: Duration = DefaultFetchCurrentLocationUseCase.defaultTimeout,
        clock: any Clock<Duration> = ContinuousClock()
    ) {
        self.repository = repository
        self.timeout = timeout
        self.clock = clock
    }

    public func execute() async throws -> Coordinate {
        let repository = repository
        let timeout = timeout
        let clock = clock
        return try await withThrowingTaskGroup(of: Coordinate.self) { group in
            group.addTask { try await repository.currentLocation() }
            group.addTask {
                try await clock.sleep(for: timeout)
                throw LocationError.timedOut
            }
            defer { group.cancelAll() }
            guard let firstResult = try await group.next() else { throw LocationError.unavailable }
            return firstResult
        }
    }
}
