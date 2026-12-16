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
