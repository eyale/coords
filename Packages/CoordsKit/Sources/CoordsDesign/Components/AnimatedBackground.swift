import SwiftUI

public struct AnimatedBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        TimelineView(.animation(minimumInterval: CoordsMotion.backgroundFrameInterval, paused: reduceMotion)) { context in
            let elapsed = context.date.timeIntervalSinceReferenceDate
            if #available(iOS 18.0, macOS 15.0, watchOS 11.0, *) {
                DriftingMeshGradient(elapsed: elapsed)
            } else {
                DriftingBlobs(elapsed: elapsed)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

@available(iOS 18.0, macOS 15.0, watchOS 11.0, *)
private struct DriftingMeshGradient: View {
    let elapsed: TimeInterval

    var body: some View {
        MeshGradient(width: 3, height: 3, points: points, colors: CoordsPalette.backgroundMesh)
    }

    private var points: [SIMD2<Float>] {
        let time = Float(elapsed)
        let drift = MeshDrift(time: time)
        return [
            SIMD2(0, 0), SIMD2(drift.top, 0), SIMD2(1, 0),
            SIMD2(0, drift.left), SIMD2(drift.centerX, drift.centerY), SIMD2(1, drift.right),
            SIMD2(0, 1), SIMD2(drift.bottom, 1), SIMD2(1, 1)
        ]
    }
}

private struct MeshDrift {
    let top: Float
    let left: Float
    let centerX: Float
    let centerY: Float
    let right: Float
    let bottom: Float

    init(time: Float) {
        let middle: Float = 0.5
        top = middle + 0.15 * sin(time * 0.35)
        left = middle + 0.12 * cos(time * 0.30)
        centerX = middle + 0.18 * sin(time * 0.42)
        centerY = middle + 0.16 * cos(time * 0.37)
        right = middle + 0.12 * sin(time * 0.33)
        bottom = middle + 0.15 * cos(time * 0.29)
    }
}

private struct DriftingBlobs: View {
    let elapsed: TimeInterval

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                CoordsPalette.surface
                Circle()
                    .fill(CoordsPalette.backgroundMesh[3])
                    .frame(width: size.width * 1.1)
                    .offset(
                        x: size.width * 0.25 * CGFloat(sin(elapsed * 0.35)),
                        y: -size.height * 0.25 + 40 * CGFloat(cos(elapsed * 0.3))
                    )
                Circle()
                    .fill(CoordsPalette.backgroundMesh[4])
                    .frame(width: size.width * 0.9)
                    .offset(
                        x: size.width * 0.3 * CGFloat(cos(elapsed * 0.3)),
                        y: size.height * 0.25 + 50 * CGFloat(sin(elapsed * 0.4))
                    )
            }
            .blur(radius: CoordsMotion.backgroundBlurRadius)
        }
    }
}
