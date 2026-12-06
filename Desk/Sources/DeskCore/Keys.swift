/// Windows virtual-key codes for the keys the keyboard sends by code.
public enum VirtualKey: Int16, Sendable {
    case backspace = 0x08, tab = 0x09, enter = 0x0D, esc = 0x1B, space = 0x20
    case pageUp = 0x21, pageDown = 0x22, end = 0x23, home = 0x24
    case left = 0x25, up = 0x26, right = 0x27, down = 0x28
    case printScreen = 0x2C, insert = 0x2D, delete = 0x2E
    case lWin = 0x5B
    case f1 = 0x70, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12
    case lShift = 0xA0, lCtrl = 0xA2, lAlt = 0xA4
}

public enum KeyAction: Equatable, Sendable {
    /// A character, sent as text unless Ctrl, Alt or Win is active.
    case char(String)
    case key(VirtualKey)
    case modifier(Modifier)
    /// Switches between the letters and the symbols layer.
    case layerToggle
    case ctrlAltDel
}

public struct KeySpec: Equatable, Sendable {
    public let label: String
    /// SF Symbols name shown instead of the label, when set.
    public let symbol: String?
    public let action: KeyAction
    /// Width relative to a letter key.
    public let weight: Double

    public init(label: String, symbol: String? = nil, action: KeyAction, weight: Double = 1) {
        self.label = label
        self.symbol = symbol
        self.action = action
        self.weight = weight
    }
}
