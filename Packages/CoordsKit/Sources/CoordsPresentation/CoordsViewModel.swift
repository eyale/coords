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

    public static let defaultCopyConfirmationDuration: Duration = .seconds(1.5)

    public private(set) var state: State = .idle
    public private(set) var lastCoordinate: Coordinate?
    public private(set) var headingBadge: HeadingBadgeModel?
    public private(set) var secondaryFormat: CoordinateFormat = .dms
    public private(set) var isCopyConfirmed = false
    public private(set) var refreshRequestCount = 0
    public var isMapPickerPresented = false

    private let fetchCurrentLocation: any FetchCurrentLocationUseCase
    private let observeHeading: (any ObserveHeadingUseCase)?
    private let mapProviders: [any MapProvider]
    private let clipboard: any ClipboardWriting
    private let urlOpener: any ExternalURLOpening
    private let clock: any Clock<Duration>
    private let copyConfirmationDuration: Duration
    private var headingUnwrapper = HeadingUnwrapper()
    private var locateTask: Task<Void, Never>?
    private var copyConfirmationResetTask: Task<Void, Never>?

    public init(
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        mapProviders: [any MapProvider],
        clipboard: any ClipboardWriting,
        urlOpener: any ExternalURLOpening,
        clock: any Clock<Duration> = ContinuousClock(),
        copyConfirmationDuration: Duration = CoordsViewModel.defaultCopyConfirmationDuration
    ) {
        self.fetchCurrentLocation = fetchCurrentLocation
        self.observeHeading = observeHeading
        self.mapProviders = mapProviders
        self.clipboard = clipboard
        self.urlOpener = urlOpener
        self.clock = clock
        self.copyConfirmationDuration = copyConfirmationDuration
    }

    public var isLoading: Bool { state == .loading }

    public var mapOptions: [MapOption] {
        mapProviders.map { MapOption(id: $0.id, name: $0.name) }
    }

    public var shareText: String? {
        lastCoordinate.map(CoordinateFormatter.shareText)
    }

    public var content: CoordsScreenContent {
        switch state {
        case .idle:
            .blank
        case .loading, .loaded:
            lastCoordinate.map { .coordinates(makeCardModel(for: $0)) } ?? .locating
        case .denied:
            .status(.locationDenied)
        case .failed:
            .status(.locationFailed)
        }
    }

    public func onAppear() async {
        guard state == .idle else { return }
        await locate()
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

    public func locate() async {
        state = .loading
        do {
            let coordinate = try await fetchCurrentLocation.execute()
            lastCoordinate = coordinate
            state = .loaded(coordinate)
        } catch LocationError.permissionDenied {
            state = .denied
        } catch LocationError.cancelled {
            return
        } catch {
            state = .failed
        }
    }

    public func refresh() {
        refreshRequestCount += 1
        startLocating()
    }

    public func sceneDidBecomeActive() {
        guard state == .denied || state == .failed else { return }
        startLocating()
    }

    public func performStatusAction() {
        switch state {
        case .denied:
            urlOpener.openAppSettings()
        case .failed:
            startLocating()
        case .idle, .loading, .loaded:
            return
        }
    }

    public func cycleFormat() {
        secondaryFormat = secondaryFormat.next
    }

    public func presentMapPicker() {
        isMapPickerPresented = true
    }

    public func openMap(_ option: MapOption) {
        guard
            let lastCoordinate,
            let provider = mapProviders.first(where: { $0.id == option.id }),
            let url = provider.url(for: lastCoordinate)
        else { return }
        urlOpener.open(url)
    }

    public func copyCoordinates() {
        guard let shareText else { return }
        clipboard.write(shareText)
        isCopyConfirmed = true
        scheduleCopyConfirmationReset()
    }

    private func startLocating() {
        locateTask?.cancel()
        locateTask = Task { [weak self] in
            await self?.locate()
        }
    }

    private func scheduleCopyConfirmationReset() {
        copyConfirmationResetTask?.cancel()
        copyConfirmationResetTask = Task { [weak self, clock, copyConfirmationDuration] in
            do {
                try await clock.sleep(for: copyConfirmationDuration)
            } catch {
                return
            }
            self?.isCopyConfirmed = false
        }
    }

    private func makeCardModel(for coordinate: Coordinate) -> CoordinateCardModel {
        CoordinateCardModel(
            latitudeText: CoordinateFormatter.latitude(coordinate),
            longitudeText: CoordinateFormatter.longitude(coordinate),
            secondaryFormatName: secondaryFormat.rawValue,
            secondaryValueText: CoordinateFormatter.string(coordinate, format: secondaryFormat),
            accuracyText: CoordinateFormatter.accuracy(coordinate),
            altitudeText: CoordinateFormatter.altitude(coordinate),
            updatedAt: coordinate.timestamp,
            isRefreshing: isLoading,
            isCopyConfirmed: isCopyConfirmed
        )
    }
}
