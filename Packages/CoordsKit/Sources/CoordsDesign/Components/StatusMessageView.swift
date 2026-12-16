import SwiftUI

public struct StatusMessageView: View {
    let systemImage: String
    let title: String
    let message: String
    let actionTitle: String
    let action: @MainActor () -> Void
    @State private var hasAppeared = false

    public init(systemImage: String, title: String, message: String, actionTitle: String, action: @escaping @MainActor () -> Void) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: CoordsSpacing.large) {
            Spacer()
            IconBadge(
                systemImage: systemImage,
                style: .tinted(CoordsPalette.accent),
                diameter: CoordsMetrics.statusIcon,
                glyphFont: CoordsTypography.statusGlyph
            )
            .symbolEffect(.bounce, value: hasAppeared)
            .onAppear { hasAppeared = true }
            VStack(spacing: CoordsSpacing.small) {
                Text(title)
                    .font(CoordsTypography.messageTitle)
                    .foregroundStyle(CoordsPalette.inkPrimary)
                Text(message)
                    .font(CoordsTypography.messageBody)
                    .foregroundStyle(CoordsPalette.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button(actionTitle, action: action)
                .buttonStyle(.coordsPrimary)
        }
    }
}
