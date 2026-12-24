import SwiftUI

public struct LiveUpdatesToggle: View {
    let endsAt: Date?
    @Binding var isOn: Bool

    #if os(watchOS)
    private static let labelAlignment = HorizontalAlignment.center
    #else
    private static let labelAlignment = HorizontalAlignment.leading
    #endif

    public init(endsAt: Date?, isOn: Binding<Bool>) {
        self.endsAt = endsAt
        _isOn = isOn
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: Self.labelAlignment, spacing: CoordsSpacing.xxSmall) {
                title
                styledCaption
            }
            #if os(watchOS)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            #endif
        }
        #if os(watchOS)
        .toggleStyle(.button)
        #endif
        .tint(CoordsPalette.liveIndicator)
        .sensoryFeedback(.selection, trigger: isOn)
    }

    private var title: some View {
        Text("Live updates")
            .font(CoordsTypography.button)
            .foregroundStyle(CoordsPalette.inkPrimary)
    }

    private var styledCaption: some View {
        caption
            .font(CoordsTypography.caption)
            .foregroundStyle(CoordsPalette.inkSecondary)
    }

    private var caption: Text {
        guard let endsAt else { return Text("Off, saving battery") }
        return Text("Until \(endsAt, style: .time), uses more battery")
    }
}
