import Foundation
import Testing
@testable import Coords

@MainActor
final class FakeFetchCurrentLocation: FetchCurrentLocationUseCase {
    var result: Result<Coordinate, Error>
    init(_ result: Result<Coordinate, Error>) { self.result = result }
    func execute() async throws -> Coordinate { try result.get() }
}

@MainActor
struct CoordsViewModelTests {
    private let point = Coordinate(latitude: 1, longitude: 2, horizontalAccuracy: 5, timestamp: .now)

    private func makeSUT(_ result: Result<Coordinate, Error>) -> (CoordsViewModel, FakeFetchCurrentLocation) {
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
}
