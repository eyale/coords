import CoordsData
import CoordsDomain
@testable import CoordsPresentation
import Foundation
import Testing

@MainActor
struct CoordsViewModelTests {
    private let point = Coordinate(latitude: 1, longitude: 2, horizontalAccuracyMeters: 5, timestamp: .now)
    private let clipboard = ClipboardSpy()
    private let urlOpener = URLOpenerSpy()

    private func makeSUT(
        _ result: Result<Coordinate, any Error>,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        clock: any Clock<Duration> = NeverEndingClock()
    ) -> (CoordsViewModel, FakeFetchCurrentLocation) {
        let fetch = FakeFetchCurrentLocation(result)
        let viewModel = CoordsViewModel(
            fetchCurrentLocation: fetch,
            observeHeading: observeHeading,
            mapProviders: [AppleMapsProvider()],
            clipboard: clipboard,
            urlOpener: urlOpener,
            clock: clock
        )
        return (viewModel, fetch)
    }

    @Test func loadsOnAppear() async {
        let (sut, _) = makeSUT(.success(point))
        await sut.onAppear()
        #expect(sut.state == .loaded(point))
        #expect(sut.lastCoordinate == point)
    }

    @Test func permissionDeniedShowsDeniedStatus() async {
        let (sut, _) = makeSUT(.failure(LocationError.permissionDenied))
        await sut.locate()
        #expect(sut.state == .denied)
        #expect(sut.content == .status(.locationDenied))
    }

    @Test func timeoutShowsFailedStatus() async {
        let (sut, _) = makeSUT(.failure(LocationError.timedOut))
        await sut.locate()
        #expect(sut.state == .failed)
        #expect(sut.content == .status(.locationFailed))
    }

    @Test func keepsLastCoordinateWhenRefreshFails() async {
        let (sut, fetch) = makeSUT(.success(point))
        await sut.locate()
        fetch.result = .failure(LocationError.unavailable)
        await sut.locate()
        #expect(sut.state == .failed)
        #expect(sut.lastCoordinate == point)
    }

    @Test func showsBlankBeforeFirstRequest() {
        let (sut, _) = makeSUT(.success(point))
        #expect(sut.content == .blank)
    }

    @Test func cardModelShowsFormattedCoordinate() async throws {
        let (sut, _) = makeSUT(.success(point))
        await sut.locate()
        guard case .coordinates(let card) = sut.content else {
            Issue.record("Expected coordinates content")
            return
        }
        #expect(card.latitudeText == CoordinateFormatter.latitude(point))
        #expect(card.secondaryFormatName == CoordinateFormat.dms.rawValue)
        #expect(card.accuracyText == "± 5 m")
        #expect(card.isRefreshing == false)
    }

    @Test func openMapUsesLastCoordinate() async throws {
        let (sut, _) = makeSUT(.success(point))
        let option = try #require(sut.mapOptions.first)
        sut.openMap(option)
        #expect(urlOpener.openedURLs.isEmpty)
        await sut.locate()
        sut.openMap(option)
        #expect(urlOpener.openedURLs == [AppleMapsProvider().url(for: point)].compactMap { $0 })
    }

    @Test func statusActionOpensSettingsWhenDenied() async {
        let (sut, _) = makeSUT(.failure(LocationError.permissionDenied))
        await sut.locate()
        sut.performStatusAction()
        #expect(urlOpener.settingsOpenCount == 1)
    }

    @Test func sceneBecomingActiveRetriesAfterFailure() async {
        let (sut, fetch) = makeSUT(.failure(LocationError.unavailable))
        await sut.locate()
        fetch.result = .success(point)
        sut.sceneDidBecomeActive()
        await waitUntil { sut.state == .loaded(point) }
        #expect(sut.state == .loaded(point))
    }

    @Test func sceneBecomingActiveDoesNothingWhenLoaded() async {
        let (sut, fetch) = makeSUT(.success(point))
        await sut.locate()
        sut.sceneDidBecomeActive()
        await Task.yield()
        #expect(fetch.executeCount == 1)
    }

    @Test func copyWritesShareTextAndConfirms() async {
        let (sut, _) = makeSUT(.success(point))
        await sut.locate()
        sut.copyCoordinates()
        #expect(clipboard.writtenTexts == [CoordinateFormatter.shareText(point)])
        #expect(sut.isCopyConfirmed)
    }

    @Test func copyConfirmationResetsAfterDelay() async {
        let (sut, _) = makeSUT(.success(point), clock: ImmediateClock())
        await sut.locate()
        sut.copyCoordinates()
        await waitUntil { !sut.isCopyConfirmed }
        #expect(sut.isCopyConfirmed == false)
    }

    @Test func refreshCountsRequests() {
        let (sut, _) = makeSUT(.success(point))
        sut.refresh()
        sut.refresh()
        #expect(sut.refreshRequestCount == 2)
    }

    @Test func tracksLatestHeadingAlongShortestTurn() async throws {
        let (sut, _) = makeSUT(.success(point), observeHeading: FakeObserveHeading([350, 10]))
        await sut.trackHeading()
        let badge = try #require(sut.headingBadge)
        #expect(badge.text == "N 10°")
        #expect(badge.northArrowRotationDegrees == -370)
    }

    @Test func cyclesSecondaryFormat() {
        let (sut, _) = makeSUT(.success(point))
        #expect(sut.secondaryFormat == .dms)
        sut.cycleFormat()
        #expect(sut.secondaryFormat == .utm)
    }

    @Test func presentsMapPicker() {
        let (sut, _) = makeSUT(.success(point))
        sut.presentMapPicker()
        #expect(sut.isMapPickerPresented)
    }
}

struct HeadingUnwrapperTests {
    @Test func turnsTheShortWayAcrossNorth() {
        var unwrapper = HeadingUnwrapper()
        #expect(unwrapper.continuousHeading(for: 10) == 10)
        #expect(unwrapper.continuousHeading(for: 350) == -10)
        #expect(unwrapper.continuousHeading(for: 20) == 20)
    }
}
