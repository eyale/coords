import SwiftUI

public struct PrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        PressableButtonBody(
            configuration: configuration,
            foreground: CoordsPalette.onBrand,
            shadow: configuration.isPressed ? CoordsElevation.primaryButtonPressed : CoordsElevation.primaryButton
        ) {
            RoundedRectangle(cornerRadius: CoordsRadius.button, style: .continuous)
                .fill(CoordsPalette.brandGradient)
                .overlay {
                    RoundedRectangle(cornerRadius: CoordsRadius.button, style: .continuous)
                        .strokeBorder(
                            CoordsPalette.highlight.opacity(CoordsOpacity.buttonHighlight),
                            lineWidth: CoordsMetrics.hairline
                        )
                }
        }
    }
}

public struct SecondaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        PressableButtonBody(
            configuration: configuration,
            foreground: CoordsPalette.brand,
            shadow: configuration.isPressed ? CoordsElevation.secondaryButtonPressed : CoordsElevation.secondaryButton
        ) {
            RoundedRectangle(cornerRadius: CoordsRadius.button, style: .continuous)
                .fill(CoordsPalette.card.opacity(CoordsOpacity.secondaryButtonFill))
                .overlay {
                    RoundedRectangle(cornerRadius: CoordsRadius.button, style: .continuous)
                        .fill(CoordsPalette.brand.opacity(CoordsOpacity.secondaryButtonTint))
                }
        }
    }
}

private struct PressableButtonBody<Background: View>: View {
    @Environment(\.isEnabled) private var isEnabled
    let configuration: ButtonStyleConfiguration
    let foreground: Color
    let shadow: CoordsShadow
    @ViewBuilder let background: Background

    var body: some View {
        configuration.label
            .font(CoordsTypography.button)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: CoordsMetrics.buttonHeight)
            .background { background }
            .coordsShadow(shadow)
            .scaleEffect(configuration.isPressed ? CoordsMotion.pressedScale : 1)
            .opacity(isEnabled ? 1 : CoordsOpacity.disabled)
            .coordsAnimation(CoordsMotion.press, value: configuration.isPressed)
    }
}

public extension ButtonStyle where Self == PrimaryButtonStyle {
    static var coordsPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

public extension ButtonStyle where Self == SecondaryButtonStyle {
    static var coordsSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}
