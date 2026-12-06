public enum KeyboardMode: String, Sendable {
    case full, split
}

public enum KeyboardLayer: Sendable {
    case letters, symbols, fn
}

public enum PanelSide: Sendable {
    case full, left, right
}

public struct PanelLayout: Sendable {
    public let side: PanelSide
    public let rows: [[KeySpec]]
    public let hasStick: Bool
}

public enum KeyboardLayouts {
    public static func panels(mode: KeyboardMode, layer: KeyboardLayer) -> [PanelLayout] {
        switch (mode, layer) {
        case (.full, .letters):
            return [PanelLayout(side: .full, rows: [
                desktopRow,
                chars("qwertyuiop"),
                chars("asdfghjkl"),
                [shift(1.4)] + chars("zxcvbnm") + [backspace(1.4)],
                [toggle("123", 1.2), char("/"), space(5), char("-"), enter(1.6)],
            ], hasStick: true)]
        case (.full, .symbols):
            return [PanelLayout(side: .full, rows: [
                desktopRow,
                chars("1234567890"),
                chars("/\\|-_=+[]{"),
                chars("}()<>;:'\"`"),
                chars("~@#$%&*") + [backspace(1.4)],
                [toggle("ABC", 1.2), space(5), enter(1.6)],
            ], hasStick: true)]
        case (.full, .fn):
            return [PanelLayout(side: .full, rows: [
                desktopRow,
                functionKeys(1...6),
                functionKeys(7...12),
                [insert, delete, printScreen(1.4), backspace(1.4)],
                [space(5), enter(1.6)],
            ], hasStick: true)]
        case (.split, .letters):
            return [
                PanelLayout(side: .left, rows: [
                    [esc, tab, win],
                    chars("qwert"),
                    chars("asdfg"),
                    [shift(1)] + chars("zxcv"),
                    [toggle("123", 1), ctrl, alt, space(1.6)],
                ], hasStick: false),
                PanelLayout(side: .right, rows: [
                    [fn, ctrlAltDel(2)],
                    chars("yuiop"),
                    chars("hjkl") + [backspace(1)],
                    chars("bnm") + [enter(1.5)],
                ], hasStick: true),
            ]
        case (.split, .symbols):
            return [
                PanelLayout(side: .left, rows: [
                    [esc, tab, ctrl],
                    chars("12345"),
                    chars("/\\|-_"),
                    chars("[]{}("),
                    chars("~@#$%"),
                    [toggle("ABC", 1), alt, win, space(1.6)],
                ], hasStick: false),
                PanelLayout(side: .right, rows: [
                    [fn, backspace(1), enter(1.5)],
                    chars("67890"),
                    chars("=+)<>"),
                    chars(";:'\"`"),
                    chars("&*"),
                ], hasStick: true),
            ]
        case (.split, .fn):
            return [
                PanelLayout(side: .left, rows: [
                    [esc, tab, ctrl],
                    functionKeys(1...3),
                    functionKeys(4...6),
                    [insert, delete, printScreen(1.4)],
                    [alt, win, space(1.6)],
                ], hasStick: false),
                PanelLayout(side: .right, rows: [
                    [fn, backspace(1), enter(1.5)],
                    functionKeys(7...9),
                    functionKeys(10...12),
                ], hasStick: true),
            ]
        }
    }

    // MARK: - Keys

    private static let esc = KeySpec(label: "Esc", action: .key(.esc))
    private static let tab = KeySpec(label: "Tab", action: .key(.tab))
    private static let ctrl = KeySpec(label: "Ctrl", action: .modifier(.ctrl))
    private static let alt = KeySpec(label: "Alt", action: .modifier(.alt))
    private static let win = KeySpec(label: "Win", action: .modifier(.win))
    private static let fn = KeySpec(label: "Fn", action: .modifier(.fn))
    private static let insert = KeySpec(label: "Ins", action: .key(.insert))
    private static let delete = KeySpec(label: "Del", action: .key(.delete))

    private static var desktopRow: [KeySpec] {
        [esc, tab, ctrl, alt, win, fn, ctrlAltDel(1.6)]
    }

    private static func ctrlAltDel(_ weight: Double) -> KeySpec {
        KeySpec(label: "Ctrl Alt Del", action: .ctrlAltDel, weight: weight)
    }

    private static func printScreen(_ weight: Double) -> KeySpec {
        KeySpec(label: "PrtSc", action: .key(.printScreen), weight: weight)
    }

    private static func shift(_ weight: Double) -> KeySpec {
        KeySpec(label: "Shift", symbol: "shift", action: .modifier(.shift), weight: weight)
    }

    private static func backspace(_ weight: Double) -> KeySpec {
        KeySpec(label: "Backspace", symbol: "delete.left", action: .key(.backspace), weight: weight)
    }

    private static func enter(_ weight: Double) -> KeySpec {
        KeySpec(label: "Enter", symbol: "return", action: .key(.enter), weight: weight)
    }

    private static func space(_ weight: Double) -> KeySpec {
        KeySpec(label: "espaço", action: .char(" "), weight: weight)
    }

    private static func toggle(_ label: String, _ weight: Double) -> KeySpec {
        KeySpec(label: label, action: .layerToggle, weight: weight)
    }

    private static func char(_ c: String) -> KeySpec {
        KeySpec(label: c, action: .char(c))
    }

    private static func chars(_ s: String) -> [KeySpec] {
        s.map { char(String($0)) }
    }

    private static func functionKeys(_ range: ClosedRange<Int>) -> [KeySpec] {
        range.map { n in
            KeySpec(label: "F\(n)", action: .key(VirtualKey(rawValue: VirtualKey.f1.rawValue + Int16(n - 1))!))
        }
    }
}
