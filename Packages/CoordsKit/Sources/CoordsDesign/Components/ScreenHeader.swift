import SwiftUI

public struct ScreenHeader<Trailing: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let trailing: Trailing

    public init(title: String, subtitle: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
                Text(title)
                    .font(CoordsTypography.screenTitle)
                    .foregroundStyle(CoordsPalette.inkPrimary)
                Text(subtitle)
                    .font(CoordsTypography.screenSubtitle)
                    .foregroundStyle(CoordsPalette.inkSecondary)
            }
            Spacer(minLength: CoordsSpacing.small)
            trailing
        }
        .padding(.top, CoordsMetrics.headerTopInset)
    }
}
