import CoreLocation

/// Streams compass headings from `CLLocationManager`. Uses true north when available.
@MainActor
final class CoreLocationHeadingRepository: NSObject, HeadingRepository {
    private let manager = CLLocationManager()
    private var continuation: AsyncStream<Double>.Continuation?

    override init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = 2
    }

    func headings() -> AsyncStream<Double> {
        AsyncStream { continuation in
            guard CLLocationManager.headingAvailable() else {
                continuation.finish()
                return
            }
            self.continuation?.finish()
            self.continuation = continuation
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor in
                    self?.manager.stopUpdatingHeading()
                }
            }
            manager.startUpdatingHeading()
        }
    }
}

extension CoreLocationHeadingRepository: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        let value = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        MainActor.assumeIsolated {
            _ = continuation?.yield(value)
        }
    }
}
