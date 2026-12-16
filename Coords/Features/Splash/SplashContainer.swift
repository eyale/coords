import SwiftUI

/// Animated launch. The static launch screen (brand teal) hands over to this view:
/// the location glyph "breathes in", then grows into a window that reveals the app underneath.
struct SplashContainer<Content: View>: View {
    @ViewBuilder var content: Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var glyphScale: CGFloat = 1
    @State private var isFinished = false

    var body: some View {
        ZStack {
            content
            if !isFinished {
                splash
                    .transition(.opacity)
            }
        }
        .task { await run() }
    }

    private var glyph: some View {
        Image(systemName: "location.fill")
            .font(.system(size: 72, weight: .semibold))
            .scaleEffect(glyphScale)
    }

    private var splash: some View {
        Theme.brandGradient
            .ignoresSafeArea()
            .mask {
                // Solid everywhere except the glyph: as the glyph grows it cuts a window to the app.
                Rectangle()
                    .ignoresSafeArea()
                    .overlay {
                        glyph.blendMode(.destinationOut)
                    }
                    .compositingGroup()
            }
            .overlay {
                glyph
                    .foregroundStyle(.white)
                    .opacity(glyphScale > 1.5 ? 0 : 1)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    @MainActor
    private func run() async {
        if reduceMotion {
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.easeOut(duration: 0.3)) { isFinished = true }
            return
        }
        try? await Task.sleep(for: .milliseconds(250))
        withAnimation(.easeInOut(duration: 0.35)) { glyphScale = 0.8 }
        try? await Task.sleep(for: .milliseconds(350))
        withAnimation(.easeIn(duration: 0.55)) { glyphScale = 40 }
        try? await Task.sleep(for: .milliseconds(450))
        withAnimation(.easeOut(duration: 0.2)) { isFinished = true }
    }
}
