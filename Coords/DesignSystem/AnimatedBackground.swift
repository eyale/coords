import SwiftUI

/// Slowly drifting brand gradient behind every screen.
/// iOS 18+: animated `MeshGradient`. iOS 17: blurred blobs that drift on the same clock.
struct AnimatedBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Group {
                if #available(iOS 18.0, *) {
                    mesh(t)
                } else {
                    blobs(t)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var palette: [Color] {
        colorScheme == .dark
            ? [Color(hex: 0x0B1A21), Color(hex: 0x0F2C3A), Color(hex: 0x0B1A21),
               Color(hex: 0x123544), Color(hex: 0x2A2430), Color(hex: 0x0E2733),
               Color(hex: 0x0B1A21), Color(hex: 0x103140), Color(hex: 0x0B1A21)]
            : [Color(hex: 0xF4F1EC), Color(hex: 0xE3EEF0), Color(hex: 0xF6EDE8),
               Color(hex: 0xDCEBEF), Color(hex: 0xF8E4E0), Color(hex: 0xE6F0F1),
               Color(hex: 0xF4F1EC), Color(hex: 0xF3E9E4), Color(hex: 0xEAF1F1)]
    }

    @available(iOS 18.0, *)
    private func mesh(_ t: TimeInterval) -> some View {
        let s = Float(t)
        // Corners stay put; edge and centre points wander a little.
        let topX: Float = 0.5 + 0.15 * sin(s * 0.35)
        let leftY: Float = 0.5 + 0.12 * cos(s * 0.30)
        let centerX: Float = 0.5 + 0.18 * sin(s * 0.42)
        let centerY: Float = 0.5 + 0.16 * cos(s * 0.37)
        let rightY: Float = 0.5 + 0.12 * sin(s * 0.33)
        let bottomX: Float = 0.5 + 0.15 * cos(s * 0.29)
        let points: [SIMD2<Float>] = [
            SIMD2(0, 0), SIMD2(topX, 0), SIMD2(1, 0),
            SIMD2(0, leftY), SIMD2(centerX, centerY), SIMD2(1, rightY),
            SIMD2(0, 1), SIMD2(bottomX, 1), SIMD2(1, 1)
        ]
        return MeshGradient(width: 3, height: 3, points: points, colors: palette)
    }

    private func blobs(_ t: TimeInterval) -> some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let firstX = w * 0.25 * CGFloat(sin(t * 0.35))
            let firstY = -h * 0.25 + 40 * CGFloat(cos(t * 0.3))
            let secondX = w * 0.3 * CGFloat(cos(t * 0.3))
            let secondY = h * 0.25 + 50 * CGFloat(sin(t * 0.4))
            ZStack {
                palette[0]
                Circle()
                    .fill(palette[3])
                    .frame(width: w * 1.1)
                    .offset(x: firstX, y: firstY)
                Circle()
                    .fill(palette[4])
                    .frame(width: w * 0.9)
                    .offset(x: secondX, y: secondY)
            }
            .blur(radius: 80)
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
