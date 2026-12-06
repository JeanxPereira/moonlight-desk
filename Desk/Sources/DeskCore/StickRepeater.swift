public enum StickDirection: Sendable {
    case up, down, left, right
}

/// Maps the arrow stick's deflection to a direction and a repeat rate.
public enum StickRepeater {
    private static let deadZone = 0.3
    private static let fastThreshold = 0.75
    private static let slowInterval = 0.200
    private static let fastInterval = 0.070

    /// `dx` and `dy` are the knob offset divided by the stick radius; positive `dy` points down.
    /// Returns `nil` inside the dead zone.
    public static func sample(dx: Double, dy: Double) -> (direction: StickDirection, interval: Double)? {
        let magnitude = min((dx * dx + dy * dy).squareRoot(), 1)
        guard magnitude >= deadZone else { return nil }

        let direction: StickDirection
        if abs(dx) > abs(dy) {
            direction = dx > 0 ? .right : .left
        } else {
            direction = dy > 0 ? .down : .up
        }
        return (direction, magnitude > fastThreshold ? fastInterval : slowInterval)
    }

    /// With Fn the stick navigates the document instead of moving the caret.
    public static func key(for direction: StickDirection, fn: Bool) -> VirtualKey {
        switch (direction, fn) {
        case (.left, false): return .left
        case (.right, false): return .right
        case (.up, false): return .up
        case (.down, false): return .down
        case (.left, true): return .home
        case (.right, true): return .end
        case (.up, true): return .pageUp
        case (.down, true): return .pageDown
        }
    }
}
