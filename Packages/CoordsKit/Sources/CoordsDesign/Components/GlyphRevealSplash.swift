import SwiftUI

private enum GlyphRevealTiming {
    static let hold = Duration.milliseconds(250)
    static let breatheIn = Duration.milliseconds(350)
    static let reveal = Duration.milliseconds(450)
    static let reducedMotionHold = Duration.milliseconds(300)
}

private enum GlyphRevealScale {
    static let breathedIn: CGFloat = 0.8
    static let revealed: CGFloat = 40
    static let glyphFadeThreshold: CGFloat = 1.5
}

public struct GlyphRevealSplash<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glyphScale: CGFloat = 1
    @State private var isFinished = false
    let systemImage: String
    @ViewBuilder let content: Content

    public init(systemImage: String, @ViewBuilder content: () -> Content) {
        self.systemImage = systemImage
        self.content = content()
    }

    public var body: some View {
        ZStack {
            content
            if !isFinished {
                cover.transition(.opacity)
            }
        }
        .task { await playReveal() }
    }

    private var glyph: some View {
        Image(systemName: systemImage)
            .font(CoordsTypography.splashGlyph)
            .scaleEffect(glyphScale)
    }

    private var cover: some View {
        CoordsPalette.brandGradient
            .ignoresSafeArea()
            .mask {
                Rectangle()
                    .ignoresSafeArea()
                    .overlay { glyph.blendMode(.destinationOut) }
                    .compositingGroup()
            }
            .overlay {
                glyph
                    .foregroundStyle(CoordsPalette.highlight)
                    .opacity(glyphScale > GlyphRevealScale.glyphFadeThreshold ? 0 : 1)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func playReveal() async {
        if reduceMotion {
            try? await Task.sleep(for: GlyphRevealTiming.reducedMotionHold)
            withAnimation(.easeOut) { isFinished = true }
            return
        }
        try? await Task.sleep(for: GlyphRevealTiming.hold)
        withAnimation(.easeInOut(duration: GlyphRevealTiming.breatheIn.seconds)) { glyphScale = GlyphRevealScale.breathedIn }
        try? await Task.sleep(for: GlyphRevealTiming.breatheIn)
        withAnimation(.easeIn(duration: GlyphRevealTiming.reveal.seconds)) { glyphScale = GlyphRevealScale.revealed }
        try? await Task.sleep(for: GlyphRevealTiming.reveal)
        withAnimation(.easeOut) { isFinished = true }
    }
}

private extension Duration {
    var seconds: TimeInterval {
        let (wholeSeconds, attoseconds) = components
        return TimeInterval(wholeSeconds) + TimeInterval(attoseconds) / 1e18
    }
}
