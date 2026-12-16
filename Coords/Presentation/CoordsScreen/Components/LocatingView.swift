import SwiftUI

struct LocatingView: View {
    @State private var pulse = false

    var body: some View {
        VStack(spacing: Theme.Spacing.l) {
            ZStack {
                Circle()
                    .stroke(Theme.Colors.brand.opacity(0.25), lineWidth: 2)
                    .frame(width: 120, height: 120)
                    .scaleEffect(pulse ? 1.15 : 0.85)
                    .opacity(pulse ? 0 : 1)
                Circle()
                    .fill(Theme.Colors.brand.opacity(0.1))
                    .frame(width: 88, height: 88)
                Image(systemName: "location.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(Theme.Colors.brand)
            }
            .onAppear {
                withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { pulse = true }
            }
            Text("Locating…")
                .font(.headline)
                .foregroundStyle(Theme.Colors.inkPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}
