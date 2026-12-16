import CoordsDomain
import Foundation
import Observation

@MainActor
@Observable
public final class WatchCoordsViewModel {
    public typealias State = CoordinateTracker.State

    public private(set) var secondaryFormat: CoordinateFormat = .dms
    private let tracker: CoordinateTracker

    public init(
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        lastCoordinatePublisher: (any LastCoordinatePublishing)? = nil
    ) {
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

    public func onAppear() async {
        await tracker.onAppear()
    }

    public func trackHeading() async {
        await tracker.trackHeading()
    }

    public func locate() async {
        await tracker.locate()
    }

    public func refresh() {
        tracker.startLocating()
    }

    public func sceneDidBecomeActive() {
        tracker.retryIfInterrupted()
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
