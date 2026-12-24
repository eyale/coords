import CoordsDomain
import CoordsPresentation
import Foundation

@MainActor
final class FakeFetchCurrentLocation: FetchCurrentLocationUseCase {
    var result: Result<Coordinate, any Error>
    private(set) var executeCount = 0

    init(_ result: Result<Coordinate, any Error>) {
        self.result = result
    }

    func execute() async throws -> Coordinate {
        executeCount += 1
        return try result.get()
    }
}

@MainActor
final class FakeObserveHeading: ObserveHeadingUseCase {
    let values: [Double]

    init(_ values: [Double]) {
        self.values = values
    }

    func execute() -> AsyncStream<Double> {
        AsyncStream { continuation in
            values.forEach { continuation.yield($0) }
            continuation.finish()
        }
    }
}

@MainActor
final class ClipboardSpy: ClipboardWriting {
    private(set) var writtenTexts: [String] = []

    func write(_ text: String) {
        writtenTexts.append(text)
    }
}

@MainActor
final class URLOpenerSpy: ExternalURLOpening {
    private(set) var openedURLs: [URL] = []
    private(set) var settingsOpenCount = 0

    func open(_ url: URL) {
        openedURLs.append(url)
    }

    func openAppSettings() {
        settingsOpenCount += 1
    }
}

@MainActor
final class LastCoordinatePublisherSpy: LastCoordinatePublishing {
    private(set) var publishedCoordinates: [Coordinate] = []

    func publish(_ coordinate: Coordinate) {
        publishedCoordinates.append(coordinate)
    }
}

@MainActor
final class FakeObserveLiveLocation: ObserveLiveLocationUseCase {
    private var continuation: AsyncThrowingStream<Coordinate, any Error>.Continuation?
    private(set) var isTerminated = false

    func execute() -> AsyncThrowingStream<Coordinate, any Error> {
        let (stream, continuation) = AsyncThrowingStream<Coordinate, any Error>.makeStream()
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in self?.isTerminated = true }
        }
        self.continuation = continuation
        return stream
    }

    func send(_ coordinate: Coordinate) {
        continuation?.yield(coordinate)
    }

    func fail(_ error: any Error) {
        continuation?.finish(throwing: error)
    }
}

@MainActor
final class LiveCoordinatePresenterSpy: LiveCoordinatePresenting {
    private(set) var begunCoordinates: [Coordinate] = []
    private(set) var updatedCoordinates: [Coordinate] = []
    private(set) var endCount = 0

    func begin(with coordinate: Coordinate, endsAt: Date) {
        begunCoordinates.append(coordinate)
    }

    func update(_ coordinate: Coordinate) {
        updatedCoordinates.append(coordinate)
    }

    func end() {
        endCount += 1
    }
}

struct ImmediateClock: Clock {
    var now: ContinuousClock.Instant { ContinuousClock.now }
    var minimumResolution: Duration { .zero }

    func sleep(until deadline: ContinuousClock.Instant, tolerance: Duration?) async throws {
        try Task.checkCancellation()
    }
}

struct NeverEndingClock: Clock {
    var now: ContinuousClock.Instant { ContinuousClock.now }
    var minimumResolution: Duration { .zero }

    func sleep(until deadline: ContinuousClock.Instant, tolerance: Duration?) async throws {
        try await Task.sleep(for: .seconds(3600))
    }
}

@MainActor
func waitUntil(_ condition: @MainActor () -> Bool) async {
    for _ in 0..<1_000 where !condition() {
        await Task.yield()
    }
}
