import CoordsDomain
import Foundation
import Observation

@MainActor
@Observable
public final class WatchCoordsViewModel {
    public typealias State = CoordinateTracker.State

    public private(set) var secondaryFormat: CoordinateFormat = .dms
    private let tracker: CoordinateTracker
    private let liveSession: LiveUpdatesSession?

    public init(
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        lastCoordinatePublisher: (any LastCoordinatePublishing)? = nil,
        liveSession: LiveUpdatesSession? = nil
    ) {
        self.liveSession = liveSession
        tracker = CoordinateTracker(
            fetchCurrentLocation: fetchCurrentLocation,
            observeHeading: observeHeading,
            lastCoordinatePublisher: lastCoordinatePublisher
        )
    }

    public var state: State { tracker.state }
    public var headingBadge: HeadingBadgeModel? { tracker.headingBadge }
    public var isLoading: Bool { tracker.isLoading }

    public var content: CoordsScreenContent {
        switch state {
        case .idle:
            .blank
        case .loading, .loaded:
            tracker.lastCoordinate.map { .coordinates(makeCardModel(for: $0)) } ?? .locating
        case .denied:
            .status(.watchLocationDenied)
        case .failed:
            .status(.locationFailed)
        }
    }

    public var liveUpdates: LiveUpdatesModel? {
        liveSession.map { LiveUpdatesModel(endsAt: $0.endsAt) }
    }

    public var isLiveUpdatesOn: Bool {
        get { liveSession?.isActive ?? false }
        set { setLiveUpdates(isOn: newValue) }
    }

    func setLiveUpdates(isOn: Bool) {
        guard isOn else {
            liveSession?.stop()
            return
        }
        liveSession?.start(
            from: tracker.lastCoordinate,
            onCoordinate: { [weak tracker] in tracker?.receiveLive($0) },
            onDenied: { [weak tracker] in tracker?.markDenied() }
        )
    }

    public func onAppear() async {
        await tracker.onAppear()
    }

    public func trackHeading(whileActive isActive: Bool = true) async {
        guard isActive else { return }
        await tracker.trackHeading()
    }

    public func locate() async {
        await tracker.locate()
    }

    public func refresh() {
        tracker.startLocating()
    }

    public func sceneDidBecomeActive() {
        tracker.refreshIfNeeded()
    }

    public func performStatusAction() {
        tracker.startLocating()
    }

    public func cycleFormat() {
        secondaryFormat = secondaryFormat.next
    }

    private func makeCardModel(for coordinate: Coordinate) -> CoordinateCardModel {
        CoordinateCardModel(
            coordinate: coordinate,
            secondaryFormat: secondaryFormat,
            isRefreshing: isLoading,
            isCopyConfirmed: false
        )
    }
}
