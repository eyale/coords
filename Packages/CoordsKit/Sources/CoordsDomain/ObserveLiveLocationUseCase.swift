import Foundation

@MainActor
public protocol ObserveLiveLocationUseCase {
    func execute() -> AsyncThrowingStream<Coordinate, any Error>
}

public final class DefaultObserveLiveLocationUseCase: ObserveLiveLocationUseCase {
    private let repository: any LiveLocationRepository

    public init(repository: any LiveLocationRepository) {
        self.repository = repository
    }

    public func execute() -> AsyncThrowingStream<Coordinate, any Error> {
        repository.liveCoordinates()
    }
}
