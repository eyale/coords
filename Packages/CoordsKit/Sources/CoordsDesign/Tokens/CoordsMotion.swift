import SwiftUI

public enum CoordsMotion {
    public static var press: Animation { Animation.spring(response: 0.25, dampingFraction: 0.7) }
    public static var stateChange: Animation { Animation.smooth(duration: 0.35) }
    public static var entrance: Animation { Animation.spring(response: 0.6, dampingFraction: 0.8) }
    public static let entranceStagger: TimeInterval = 0.15
    public static var badgeAppearance: Animation { Animation.spring(response: 0.4, dampingFraction: 0.8) }
    public static var formatSwitch: Animation { Animation.smooth(duration: 0.25) }
    public static var compassTurn: Animation { Animation.smooth(duration: 0.3) }
    public static var valueChange: Animation { Animation.snappy }
    public static var dimming: Animation { Animation.smooth }

    public static let pressedScale: CGFloat = 0.97
    public static let entranceOffset: CGFloat = 24
    public static let pulseRingCount = 3
    public static let pulsePeriod: TimeInterval = 2.1
    public static let pulseGrowth: Double = 1.1
    public static let backgroundFrameInterval: TimeInterval = 1.0 / 30
    public static let backgroundBlurRadius: CGFloat = 80
}

private struct ReduceMotionAwareAnimation<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: Value

    func body(content: Content) -> some View {
        content.animation(reduceMotion ? nil : animation, value: value)
    }
}

public extension View {
    func coordsAnimation<Value: Equatable>(_ animation: Animation, value: Value) -> some View {
        modifier(ReduceMotionAwareAnimation(animation: animation, value: value))
    }
}
