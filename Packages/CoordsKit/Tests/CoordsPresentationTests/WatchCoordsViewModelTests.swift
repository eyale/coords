import CoordsDomain
@testable import CoordsPresentation
import Foundation
import Testing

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

    @Test func complicationModelKeepsFullPrecisionWhereItFits() {
        let model = CoordinateComplicationModel(coordinate: point)
        #expect(model.latitudeText == "48.858370° N")
        #expect(model.longitudeText == "2.294481° E")
        #expect(model.pairText == "48.85837, 2.29448")
        #expect(model.shortLatitudeText == "48.8584")
        #expect(model.shortLongitudeText == "2.2945")
        #expect(model.accuracyText == "± 5 m")
    }

    @Test func fixTimeNamesTheDaySoAnOldFixNeverLooksRecent() throws {
        let timeZone = try #require(TimeZone(identifier: "Europe/Kyiv"))
        let text = CoordinateFormatter.fixTime(
            Date(timeIntervalSince1970: 1_800_000_000),
            locale: Locale(identifier: "en_GB"),
            timeZone: timeZone
        )
        #expect(text.contains("15 Jan"))
        #expect(text.contains("10:00"))
    }

    @Test func widgetModelOffersEveryFormatAtFullPrecision() {
        let model = LocationWidgetModel(coordinate: point)
        #expect(model.latitudeText == "48.858370° N")
        #expect(model.details.map(\.name) == ["DMS", "UTM", "MGRS"])
    }
}
