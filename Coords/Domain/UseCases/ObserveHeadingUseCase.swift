import Foundation

@MainActor
protocol ObserveHeadingUseCase {
    func execute() -> AsyncStream<Double>
}

final class DefaultObserveHeadingUseCase: ObserveHeadingUseCase {
    private let repository: HeadingRepository

    init(repository: HeadingRepository) {
        self.repository = repository
    }

    func execute() -> AsyncStream<Double> {
        repository.headings()
    }
}
