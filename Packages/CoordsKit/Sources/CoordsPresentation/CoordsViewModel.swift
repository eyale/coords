import CoordsDomain
import Foundation
import Observation

@MainActor
@Observable
public final class CoordsViewModel {
    public enum State: Equatable, Sendable {
        case idle
        case loading
        case loaded(Coordinate)
        case denied
        case failed
    }

    public private(set) var state: State = .idle
    /// Last good fix, kept visible while a refresh is running.
    public private(set) var lastCoordinate: Coordinate?
    /// Compass heading in degrees, `nil` until the first reading or on devices without a compass.
    public private(set) var heading: Double?
    public private(set) var secondaryFormat: CoordinateFormat = .dms
    public let mapProviders: [any MapProvider]

    private let fetchCurrentLocation: any FetchCurrentLocationUseCase
    private let observeHeading: (any ObserveHeadingUseCase)?

    public init(
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        mapProviders: [any MapProvider]
    ) {
        self.fetchCurrentLocation = fetchCurrentLocation
        self.observeHeading = observeHeading
        self.mapProviders = mapProviders
    }

    public func cycleFormat() {
        secondaryFormat = secondaryFormat.next
    }

    /// Runs until the calling task is cancelled (the view disappears).
    public func trackHeading() async {
        guard let observeHeading else { return }
        for await value in observeHeading.execute() {
            heading = value
        }
    }

    public var isLoading: Bool { state == .loading }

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
        } catch LocationError.permissionDenied {
            state = .denied
        } catch LocationError.cancelled {
            // A newer request is running and will set the state.
        } catch {
            state = .failed
        }
    }

    public func mapURL(for provider: any MapProvider) -> URL? {
        guard let lastCoordinate else { return nil }
        return provider.url(for: lastCoordinate)
    }
}
