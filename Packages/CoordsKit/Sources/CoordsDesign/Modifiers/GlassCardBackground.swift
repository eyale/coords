import SwiftUI

private struct GlassCardBackground: ViewModifier {
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: CoordsRadius.card, style: .continuous)
        content
            .padding(CoordsSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                shape
                    .fill(.ultraThinMaterial)
                    .overlay { shape.fill(CoordsPalette.card.opacity(CoordsOpacity.cardOverlay)) }
                    .overlay { shape.strokeBorder(edgeHighlight, lineWidth: CoordsMetrics.hairline) }
            }
            .coordsShadow(CoordsElevation.card)
    }

    private var edgeHighlight: LinearGradient {
        LinearGradient(
            colors: [
                CoordsPalette.highlight.opacity(CoordsOpacity.edgeHighlightTop),
                CoordsPalette.highlight.opacity(CoordsOpacity.edgeHighlightBottom)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

public extension View {
    func glassCard() -> some View {
        modifier(GlassCardBackground())
    }
}
