struct HeadingUnwrapper {
    private static let fullTurnDegrees = 360.0
    private static let halfTurnDegrees = fullTurnDegrees / 2
    private var continuousDegrees: Double?

    mutating func continuousHeading(for degrees: Double) -> Double {
        guard let previous = continuousDegrees else {
            continuousDegrees = degrees
            return degrees
        }
        var delta = (degrees - previous).truncatingRemainder(dividingBy: Self.fullTurnDegrees)
        if delta > Self.halfTurnDegrees { delta -= Self.fullTurnDegrees }
        if delta < -Self.halfTurnDegrees { delta += Self.fullTurnDegrees }
        let next = previous + delta
        continuousDegrees = next
        return next
    }
}
