import CoordsData
import CoordsDomain
import CoordsPresentation
import Foundation
import Testing

@MainActor
final class FakeFetchCurrentLocation: FetchCurrentLocationUseCase {
    var result: Result<Coordinate, any Error>
    init(_ result: Result<Coordinate, any Error>) { self.result = result }
    func execute() async throws -> Coordinate { try result.get() }
}

@MainActor
final class FakeObserveHeading: ObserveHeadingUseCase {
    let values: [Double]
    init(_ values: [Double]) { self.values = values }
    func execute() -> AsyncStream<Double> {
        AsyncStream { continuation in
            values.forEach { continuation.yield($0) }
            continuation.finish()
        }
    }
}

@MainActor
struct CoordsViewModelTests {
    private let point = Coordinate(latitude: 1, longitude: 2, horizontalAccuracy: 5, timestamp: .now)

    private func makeSUT(_ result: Result<Coordinate, any Error>) -> (CoordsViewModel, FakeFetchCurrentLocation) {
        let fake = FakeFetchCurrentLocation(result)
        return (CoordsViewModel(fetchCurrentLocation: fake, mapProviders: [AppleMapsProvider()]), fake)
    }

    @Test func loadsOnAppear() async {
        let (sut, _) = makeSUT(.success(point))
        await sut.onAppear()
        #expect(sut.state == .loaded(point))
        #expect(sut.lastCoordinate == point)
    }

    @Test func permissionDenied() async {
        let (sut, _) = makeSUT(.failure(LocationError.permissionDenied))
        await sut.locate()
        #expect(sut.state == .denied)
    }

    @Test func otherErrorsFail() async {
        let (sut, _) = makeSUT(.failure(LocationError.unavailable))
        await sut.locate()
        #expect(sut.state == .failed)
    }

    @Test func keepsLastCoordinateWhenRefreshFails() async {
        let (sut, fake) = makeSUT(.success(point))
        await sut.locate()
        fake.result = .failure(LocationError.unavailable)
        await sut.locate()
        #expect(sut.state == .failed)
        #expect(sut.lastCoordinate == point)
    }

    @Test func mapURLNeedsACoordinate() async {
        let (sut, _) = makeSUT(.success(point))
        #expect(sut.mapURL(for: AppleMapsProvider()) == nil)
        await sut.locate()
        #expect(sut.mapURL(for: AppleMapsProvider()) != nil)
    }

    @Test func tracksLatestHeading() async {
        let sut = CoordsViewModel(
            fetchCurrentLocation: FakeFetchCurrentLocation(.success(point)),
            observeHeading: FakeObserveHeading([10, 20, 30]),
            mapProviders: []
        )
        await sut.trackHeading()
        #expect(sut.heading == 30)
    }

    @Test func cyclesSecondaryFormat() {
        let (sut, _) = makeSUT(.success(point))
        #expect(sut.secondaryFormat == .dms)
        sut.cycleFormat()
        #expect(sut.secondaryFormat == .utm)
    }
}
