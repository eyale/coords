import CoordsDomain
@testable import CoordsPresentation
import Foundation
import Testing

@MainActor
final class LastCoordinatePublisherSpy: LastCoordinatePublishing {
    private(set) var publishedCoordinates: [Coordinate] = []

    func publish(_ coordinate: Coordinate) {
        publishedCoordinates.append(coordinate)
    }
}

@MainActor
struct WatchCoordsViewModelTests {
    private let point = Coordinate(latitude: 48.85837, longitude: 2.294481, horizontalAccuracyMeters: 5, timestamp: .now)
    private let publisher = LastCoordinatePublisherSpy()

    private func makeSUT(_ result: Result<Coordinate, any Error>) -> WatchCoordsViewModel {
        WatchCoordsViewModel(fetchCurrentLocation: FakeFetchCurrentLocation(result), lastCoordinatePublisher: publisher)
    }

    @Test func publishesEveryNewFixForTheWidget() async {
        let sut = makeSUT(.success(point))
        await sut.onAppear()
        #expect(publisher.publishedCoordinates == [point])
    }

    @Test func doesNotPublishWhenLocatingFails() async {
        let sut = makeSUT(.failure(LocationError.unavailable))
        await sut.locate()
        #expect(publisher.publishedCoordinates.isEmpty)
        #expect(sut.content == .status(.locationFailed))
    }

    @Test func deniedShowsWatchSpecificHelp() async {
        let sut = makeSUT(.failure(LocationError.permissionDenied))
        await sut.locate()
        guard case .status(let status) = sut.content else {
            Issue.record("Expected status content")
            return
        }
        #expect(status.actionTitle == "Try again")
    }

    @Test func complicationModelUsesCompactPrecision() {
        let model = CoordinateComplicationModel(coordinate: point)
        #expect(model.latitudeText == "48.8584° N")
        #expect(model.longitudeText == "2.2945° E")
        #expect(model.compactText == "48.8584, 2.2945")
    }
}
