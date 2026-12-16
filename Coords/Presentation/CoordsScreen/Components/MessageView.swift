import SwiftUI

/// Empty and error states: icon, title, explanation, one action.
struct MessageView: View {
    let systemImage: String
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Theme.Spacing.l) {
            Spacer()
            Image(systemName: systemImage)
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(Theme.Colors.coral)
                .frame(width: 88, height: 88)
                .background(Theme.Colors.coral.opacity(0.12), in: Circle())
                .symbolEffect(.bounce, value: appeared)
                .onAppear { appeared = true }
            VStack(spacing: Theme.Spacing.s) {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.Colors.inkPrimary)
                Text(message)
                    .font(.body)
                    .foregroundStyle(Theme.Colors.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button(actionTitle, action: action)
                .buttonStyle(.coordsPrimary)
        }
    }
}
