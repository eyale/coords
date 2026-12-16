import SwiftUI

/// Composition root. The only place that knows concrete types from every layer.
@MainActor
final class AppDIContainer {
    // MARK: Data
    private lazy var locationRepository: LocationRepository = CoreLocationRepository()

    private let mapProviders: [MapProvider] = [
        AppleMapsProvider(),
        GoogleMapsProvider(),
        WazeMapsProvider()
    ]

    // MARK: Domain
    private func makeFetchCurrentLocationUseCase() -> FetchCurrentLocationUseCase {
        DefaultFetchCurrentLocationUseCase(repository: locationRepository)
    }

    // MARK: Presentation
    func makeCoordsViewModel() -> CoordsViewModel {
        CoordsViewModel(
            fetchCurrentLocation: makeFetchCurrentLocationUseCase(),
            mapProviders: mapProviders
        )
    }

    func makeCoordsScreen() -> some View {
        CoordsView(viewModel: makeCoordsViewModel())
    }
}
