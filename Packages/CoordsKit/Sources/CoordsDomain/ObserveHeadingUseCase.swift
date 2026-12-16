import Foundation

@MainActor
public protocol ObserveHeadingUseCase {
    func execute() -> AsyncStream<Double>
}

public final class DefaultObserveHeadingUseCase: ObserveHeadingUseCase {
    private let repository: any HeadingRepository

    public init(repository: any HeadingRepository) {
        self.repository = repository
    }

    public func execute() -> AsyncStream<Double> {
        repository.headings()
    }
}
