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
    let mapProviders: [MapProvider]

    private let fetchCurrentLocation: FetchCurrentLocationUseCase

    init(fetchCurrentLocation: FetchCurrentLocationUseCase, mapProviders: [MapProvider]) {
        self.fetchCurrentLocation = fetchCurrentLocation
        self.mapProviders = mapProviders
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
