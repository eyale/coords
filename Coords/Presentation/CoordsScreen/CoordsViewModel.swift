import Foundation
import Observation

@MainActor
@Observable
final class CoordsViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded(Coordinate)
        case denied
        case failed
    }

    private(set) var state: State = .idle
    /// Last good fix, kept visible while a refresh is running.
    private(set) var lastCoordinate: Coordinate?
    /// Compass heading in degrees, `nil` until the first reading or on devices without a compass.
    private(set) var heading: Double?
    private(set) var secondaryFormat: CoordinateFormat = .dms
    let mapProviders: [MapProvider]

    private let fetchCurrentLocation: FetchCurrentLocationUseCase
    private let observeHeading: ObserveHeadingUseCase?

    init(
        fetchCurrentLocation: FetchCurrentLocationUseCase,
        observeHeading: ObserveHeadingUseCase? = nil,
        mapProviders: [MapProvider]
    ) {
        self.fetchCurrentLocation = fetchCurrentLocation
        self.observeHeading = observeHeading
        self.mapProviders = mapProviders
    }

    func cycleFormat() {
        secondaryFormat = secondaryFormat.next
    }

    /// Runs until the calling task is cancelled (the view disappears).
    func trackHeading() async {
        guard let observeHeading else { return }
        for await value in observeHeading.execute() {
            heading = value
        }
    }

    var isLoading: Bool { state == .loading }

    func onAppear() async {
        guard state == .idle else { return }
        await locate()
    }

    func locate() async {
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

    func mapURL(for provider: MapProvider) -> URL? {
        guard let lastCoordinate else { return nil }
        return provider.url(for: lastCoordinate)
    }
}
