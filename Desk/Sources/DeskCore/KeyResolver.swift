/// Keyboard layout configured on the host PC. It decides which virtual key
/// carries each symbol when a shortcut such as Ctrl+/ is sent.
public enum HostLayout: String, Sendable {
    case abnt2, us
}

public enum OutputEvent: Equatable, Sendable {
    /// Text delivered as typed, independent of the host layout.
    case text(String)
    case key(code: Int16, down: Bool, modifiers: UInt8)
}

/// Turns a key press into the events sent to the host.
///
/// Characters go out as text so that the host layout cannot change them.
/// When Ctrl, Alt or Win is active the host expects a key code instead, so
/// the character is mapped to its virtual key and wrapped in the modifiers.
public struct KeyResolver: Sendable {
    private let hostLayout: HostLayout

    public init(hostLayout: HostLayout) {
        self.hostLayout = hostLayout
    }

    public func resolve(_ action: KeyAction, state: ModifierState) -> [OutputEvent] {
        switch action {
        case .modifier, .layerToggle:
            return []
        case .ctrlAltDel:
            return Self.framed(VirtualKey.delete.rawValue, by: [.ctrl, .alt])
        case let .key(key):
            return Self.framed(key.rawValue, by: Self.heldModifiers(in: state))
        case let .char(c):
            let held = Self.heldModifiers(in: state)
            let isShortcut = held.contains { $0 != .shift }
            guard isShortcut, let code = virtualKey(for: c) else {
                return [.text(state.isActive(.shift) ? c.uppercased() : c)]
            }
            return Self.framed(code, by: held)
        }
    }

    // MARK: - Modifiers

    /// Press order. Release happens in reverse.
    private static let pressOrder: [Modifier] = [.ctrl, .alt, .win, .shift]

    private static func heldModifiers(in state: ModifierState) -> [Modifier] {
        pressOrder.filter(state.isActive)
    }

    private static func flag(_ m: Modifier) -> UInt8 {
        switch m {
        case .shift: return 0x01
        case .ctrl: return 0x02
        case .alt: return 0x04
        case .win: return 0x08
        case .fn: return 0
        }
    }

    private static func code(_ m: Modifier) -> Int16 {
        switch m {
        case .shift: return VirtualKey.lShift.rawValue
        case .ctrl: return VirtualKey.lCtrl.rawValue
        case .alt: return VirtualKey.lAlt.rawValue
        case .win: return VirtualKey.lWin.rawValue
        case .fn: return 0
        }
    }

    private static func framed(_ key: Int16, by modifiers: [Modifier]) -> [OutputEvent] {
        var events: [OutputEvent] = []
        var flags: UInt8 = 0
        for m in modifiers {
            flags |= flag(m)
            events.append(.key(code: code(m), down: true, modifiers: flags))
        }
        events.append(.key(code: key, down: true, modifiers: flags))
        events.append(.key(code: key, down: false, modifiers: flags))
        for m in modifiers.reversed() {
            flags &= ~flag(m)
            events.append(.key(code: code(m), down: false, modifiers: flags))
        }
        return events
    }

    // MARK: - Virtual keys

    private func virtualKey(for c: String) -> Int16? {
        guard c.unicodeScalars.count == 1, let scalar = c.unicodeScalars.first, scalar.isASCII else {
            return nil
        }
        let v = Int16(scalar.value)
        switch scalar {
        case "a"..."z": return v - 0x20
        case "A"..."Z", "0"..."9", " ": return v
        default: return Self.symbolKeys[hostLayout]?[c]
        }
    }

    /// Symbols that sit on a key of their own, without Shift, in each layout.
    private static let symbolKeys: [HostLayout: [String: Int16]] = [
        .us: [
            ";": 0xBA, "=": 0xBB, ",": 0xBC, "-": 0xBD, ".": 0xBE, "/": 0xBF,
            "`": 0xC0, "[": 0xDB, "\\": 0xDC, "]": 0xDD, "'": 0xDE,
        ],
        .abnt2: [
            "=": 0xBB, ",": 0xBC, "-": 0xBD, ".": 0xBE, ";": 0xBF, "/": 0xC1,
            "'": 0xC0, "[": 0xDD, "]": 0xDC, "\\": 0xE2,
        ],
    ]
}
