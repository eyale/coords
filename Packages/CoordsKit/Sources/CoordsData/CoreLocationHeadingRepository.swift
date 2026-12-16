#if os(iOS)
import CoordsDomain
import CoreLocation

/// Streams compass headings from `CLLocationManager`. Uses true north when available.
@MainActor
public final class CoreLocationHeadingRepository: NSObject, HeadingRepository {
    private let manager = CLLocationManager()
    private var continuation: AsyncStream<Double>.Continuation?

    override public init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = 2
    }

    public func headings() -> AsyncStream<Double> {
        let (stream, continuation) = AsyncStream<Double>.makeStream(bufferingPolicy: .bufferingNewest(1))
        guard CLLocationManager.headingAvailable() else {
            continuation.finish()
            return stream
        }
        self.continuation?.finish()
        self.continuation = continuation
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor in
                self?.manager.stopUpdatingHeading()
            }
        }
        manager.startUpdatingHeading()
        return stream
    }
}

extension CoreLocationHeadingRepository: CLLocationManagerDelegate {
    nonisolated public func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        let value = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        MainActor.assumeIsolated {
            _ = continuation?.yield(value)
        }
    }
}
#endif
