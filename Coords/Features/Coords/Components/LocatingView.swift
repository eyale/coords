import SwiftUI

struct LocatingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.l) {
            ZStack {
                // Three rings ripple outwards like a radar ping.
                TimelineView(.animation(paused: reduceMotion)) { context in
                    let t = context.date.timeIntervalSinceReferenceDate
                    ZStack {
                        ForEach(0..<3, id: \.self) { index in
                            let phase = (t / 2.1 + Double(index) / 3).truncatingRemainder(dividingBy: 1)
                            Circle()
                                .stroke(Theme.Colors.brand, lineWidth: 1.5)
                                .frame(width: 88, height: 88)
                                .scaleEffect(1 + phase * 1.1)
                                .opacity((1 - phase) * 0.45)
                        }
                    }
                }
                Circle()
                    .fill(Theme.brandGradient)
                    .frame(width: 88, height: 88)
                    .shadow(color: Theme.Colors.brand.opacity(0.25), radius: 12, y: 6)
                Image(systemName: "location.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(Theme.Colors.onBrand)
                    .symbolEffect(.pulse, isActive: !reduceMotion)
            }
            .frame(width: 190, height: 190)
            Text("Locating…")
                .font(.headline)
                .foregroundStyle(Theme.Colors.inkPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}
