import SwiftUI

public struct IconBadge: View {
    public enum Style {
        case tinted(Color)
        case gradient
    }

    let systemImage: String
    let style: Style
    let diameter: CGFloat
    let glyphFont: Font

    public init(systemImage: String, style: Style, diameter: CGFloat, glyphFont: Font) {
        self.systemImage = systemImage
        self.style = style
        self.diameter = diameter
        self.glyphFont = glyphFont
    }

    public var body: some View {
        Image(systemName: systemImage)
            .font(glyphFont)
            .foregroundStyle(glyphColor)
            .frame(width: diameter, height: diameter)
            .background { background }
    }

    private var glyphColor: Color {
        switch style {
        case .tinted(let color): color
        case .gradient: CoordsPalette.onBrand
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .tinted(let color):
            Circle().fill(color.opacity(CoordsOpacity.accentTint))
        case .gradient:
            Circle().fill(CoordsPalette.brandGradient).coordsShadow(CoordsElevation.glyph)
        }
    }
}
