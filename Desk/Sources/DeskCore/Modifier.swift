public enum Modifier: String, CaseIterable, Sendable {
    case shift, ctrl, alt, win, fn
}

public enum ModifierPhase: Sendable {
    case off, oneShot, locked
}

/// Tracks which modifier keys apply to the next key press.
///
/// One tap arms a modifier for a single key. A second tap inside
/// `doubleTapWindow` locks it until it is tapped again.
public struct ModifierState: Equatable, Sendable {
    private let doubleTapWindow: Double
    private var phases: [Modifier: ModifierPhase] = [:]
    private var lastTap: [Modifier: Double] = [:]

    public init(doubleTapWindow: Double = 0.35) {
        self.doubleTapWindow = doubleTapWindow
    }

    public func phase(_ m: Modifier) -> ModifierPhase {
        phases[m] ?? .off
    }

    public func isActive(_ m: Modifier) -> Bool {
        phase(m) != .off
    }

    public mutating func tap(_ m: Modifier, at time: Double) {
        switch phase(m) {
        case .off:
            phases[m] = .oneShot
        case .oneShot:
            let previous = lastTap[m] ?? -Double.infinity
            phases[m] = time - previous <= doubleTapWindow ? .locked : .off
        case .locked:
            phases[m] = .off
        }
        lastTap[m] = time
    }

    public mutating func consumeOneShots() {
        for (m, phase) in phases where phase == .oneShot {
            phases[m] = .off
        }
    }
}
