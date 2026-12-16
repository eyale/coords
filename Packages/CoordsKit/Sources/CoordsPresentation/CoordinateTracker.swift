import CoordsDomain
import Foundation
import Observation

@MainActor
@Observable
public final class CoordinateTracker {
    public enum State: Equatable, Sendable {
        case idle
        case loading
        case loaded(Coordinate)
        case denied
        case failed
    }

    public private(set) var state: State = .idle
    public private(set) var lastCoordinate: Coordinate?
    public private(set) var headingBadge: HeadingBadgeModel?

    private let fetchCurrentLocation: any FetchCurrentLocationUseCase
    private let observeHeading: (any ObserveHeadingUseCase)?
    private let lastCoordinatePublisher: (any LastCoordinatePublishing)?
    private var headingUnwrapper = HeadingUnwrapper()
    private var locateTask: Task<Void, Never>?

    public init(
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        lastCoordinatePublisher: (any LastCoordinatePublishing)? = nil
    ) {
        self.fetchCurrentLocation = fetchCurrentLocation
        self.observeHeading = observeHeading
        self.lastCoordinatePublisher = lastCoordinatePublisher
    }

    public var isLoading: Bool { state == .loading }
    public var isInterrupted: Bool { state == .denied || state == .failed }

    public func onAppear() async {
        guard state == .idle else { return }
        await locate()
    }

    public func locate() async {
        state = .loading
        do {
            let coordinate = try await fetchCurrentLocation.execute()
            lastCoordinate = coordinate
            state = .loaded(coordinate)
            lastCoordinatePublisher?.publish(coordinate)
        } catch LocationError.permissionDenied {
            state = .denied
        } catch LocationError.cancelled {
            return
        } catch {
            state = .failed
        }
    }

    public func startLocating() {
        locateTask?.cancel()
        locateTask = Task { [weak self] in
            await self?.locate()
        }
    }

    public func retryIfInterrupted() {
        guard isInterrupted else { return }
        startLocating()
    }

    public func trackHeading() async {
        guard let observeHeading else { return }
        for await degrees in observeHeading.execute() {
            headingBadge = HeadingBadgeModel(
                text: CoordinateFormatter.heading(degrees),
                northArrowRotationDegrees: -headingUnwrapper.continuousHeading(for: degrees)
            )
        }
    }
}
