import CoordsDomain
@testable import CoordsPresentation
import Foundation
import Testing

@MainActor
struct LiveUpdatesTests {
    private static let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let source = FakeObserveLiveLocation()
    private let presenter = LiveCoordinatePresenterSpy()
    private let publisher = LastCoordinatePublisherSpy()

    private func fix(latitude: Double, secondsFromStart: TimeInterval, accuracy: Double = 5) -> Coordinate {
        Coordinate(
            latitude: latitude,
            longitude: 30,
            horizontalAccuracyMeters: accuracy,
            timestamp: Self.start.addingTimeInterval(secondsFromStart)
        )
    }

    private func makeSUT(
        initial: Coordinate,
        clock: any Clock<Duration> = NeverEndingClock(),
        now: @escaping @MainActor () -> Date = { LiveUpdatesTests.start }
    ) async -> CoordsViewModel {
        let session = LiveUpdatesSession(
            observeLiveLocation: source,
            publisher: publisher,
            presenter: presenter,
            clock: clock,
            now: now
        )
        let viewModel = CoordsViewModel(
            fetchCurrentLocation: FakeFetchCurrentLocation(.success(initial)),
            liveSession: session,
            mapProviders: [],
            clipboard: ClipboardSpy(),
            urlOpener: URLOpenerSpy()
        )
        await viewModel.locate()
        return viewModel
    }

    @Test func batterySaverIsTheDefault() async {
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0))
        #expect(sut.liveUpdates?.isOn == false)
        #expect(presenter.begunCoordinates.isEmpty)
    }

    @Test func liveFixesReachTheScreenAndTheLiveActivity() async {
        let initial = fix(latitude: 50, secondsFromStart: 0)
        let moved = fix(latitude: 50.001, secondsFromStart: 10)
        let sut = await makeSUT(initial: initial)
        sut.setLiveUpdates(isOn: true)
        source.send(moved)
        await waitUntil { sut.lastCoordinate == moved }
        #expect(sut.state == .loaded(moved))
        #expect(sut.liveUpdates?.endsAt == Self.start.addingTimeInterval(3600))
        #expect(presenter.begunCoordinates == [initial])
        #expect(presenter.updatedCoordinates == [moved])
    }

    @Test func roughFixFromTheSamePlaceIsIgnored() async {
        let initial = fix(latitude: 50, secondsFromStart: 0)
        let rough = fix(latitude: 50.0001, secondsFromStart: 5, accuracy: 60)
        let moved = fix(latitude: 50.01, secondsFromStart: 10)
        let sut = await makeSUT(initial: initial)
        sut.setLiveUpdates(isOn: true)
        source.send(rough)
        source.send(moved)
        await waitUntil { sut.lastCoordinate == moved }
        #expect(presenter.updatedCoordinates == [moved])
    }

    @Test func widgetReloadsAreSpacedOutAndTheLastFixIsPublishedOnStop() async {
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0))
        let soon = fix(latitude: 50.001, secondsFromStart: 60)
        let due = fix(latitude: 50.002, secondsFromStart: 300)
        let last = fix(latitude: 50.003, secondsFromStart: 310)
        sut.setLiveUpdates(isOn: true)
        [soon, due, last].forEach(source.send)
        await waitUntil { sut.lastCoordinate == last }
        #expect(publisher.publishedCoordinates == [due])
        sut.setLiveUpdates(isOn: false)
        #expect(publisher.publishedCoordinates == [due, last])
    }

    @Test func turningOffStopsLocationAndEndsTheLiveActivity() async {
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0))
        sut.setLiveUpdates(isOn: true)
        sut.setLiveUpdates(isOn: false)
        await waitUntil { source.isTerminated }
        #expect(source.isTerminated)
        #expect(sut.liveUpdates?.isOn == false)
        #expect(presenter.endCount == 1)
    }

    @Test func stopsByItselfAfterTheMaximumDuration() async {
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0), clock: ImmediateClock())
        sut.setLiveUpdates(isOn: true)
        await waitUntil { sut.liveUpdates?.isOn == false }
        #expect(sut.liveUpdates?.isOn == false)
        #expect(presenter.endCount == 1)
    }

    @Test func fixAfterTheDeadlineStopsEvenIfTheTimerSlept() async {
        var date = Self.start
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0), now: { date })
        sut.setLiveUpdates(isOn: true)
        date = Self.start.addingTimeInterval(3601)
        source.send(fix(latitude: 50.01, secondsFromStart: 3601))
        await waitUntil { sut.liveUpdates?.isOn == false }
        #expect(sut.liveUpdates?.isOn == false)
        #expect(presenter.updatedCoordinates.isEmpty)
    }

    @Test func lostPermissionStopsAndExplains() async {
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0))
        sut.setLiveUpdates(isOn: true)
        source.fail(LocationError.permissionDenied)
        await waitUntil { sut.liveUpdates?.isOn == false }
        #expect(sut.state == .denied)
        #expect(presenter.endCount == 1)
    }

    @Test func canBeTurnedOnAgain() async {
        let sut = await makeSUT(initial: fix(latitude: 50, secondsFromStart: 0))
        let moved = fix(latitude: 50.01, secondsFromStart: 10)
        sut.setLiveUpdates(isOn: true)
        sut.setLiveUpdates(isOn: false)
        sut.setLiveUpdates(isOn: true)
        source.send(moved)
        await waitUntil { sut.lastCoordinate == moved }
        #expect(sut.liveUpdates?.isOn == true)
        #expect(presenter.begunCoordinates.count == 2)
    }

    @Test(arguments: [(299.0, 1), (301.0, 2)])
    func returningToTheAppRefreshesOnlyAStaleFix(ageSeconds: TimeInterval, expectedFetches: Int) async {
        let fetch = FakeFetchCurrentLocation(.success(fix(latitude: 50, secondsFromStart: 0)))
        let tracker = CoordinateTracker(fetchCurrentLocation: fetch, now: { Self.start.addingTimeInterval(ageSeconds) })
        await tracker.locate()
        tracker.refreshIfNeeded()
        await waitUntil { fetch.executeCount == expectedFetches }
        #expect(fetch.executeCount == expectedFetches)
    }
}
