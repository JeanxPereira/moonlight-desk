#if canImport(UIKit)
import DeskCore
import UIKit

/// One glass panel of keys, optionally with the arrow stick.
final class KeyboardPanelView: UIView {
    let side: PanelSide
    let stick: StickView?
    var onKey: ((KeySpec) -> Void)?

    private let surface = GlassSurface(cornerRadius: 22)
    private var rows: [[KeyButton]] = []

    private static let inset: CGFloat = 8
    private static let gap: CGFloat = 5
    private static let maxRowHeight: CGFloat = 48
    private static let fullStickColumn: CGFloat = 112
    private static let fullStickSize: CGFloat = 96
    private static let splitStickSize: CGFloat = 84

    init(layout: PanelLayout) {
        side = layout.side
        stick = layout.hasStick ? StickView() : nil
        super.init(frame: .zero)

        isMultipleTouchEnabled = true
        surface.frame = bounds
        surface.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        surface.contentView.isMultipleTouchEnabled = true
        addSubview(surface)
        if let stick {
            surface.contentView.addSubview(stick)
        }
        apply(layout)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    /// Replaces the keys with those of `layout`, which must be for the same side.
    func apply(_ layout: PanelLayout) {
        rows.joined().forEach { $0.removeFromSuperview() }
        rows = layout.rows.map { row in
            row.map { spec in
                let button = KeyButton(spec: spec)
                button.onPress = { [weak self] in self?.onKey?(spec) }
                surface.contentView.addSubview(button)
                return button
            }
        }
        setNeedsLayout()
    }

    func refresh(_ state: ModifierState) {
        let uppercase = state.isActive(.shift)
        for button in rows.joined() {
            if case let .modifier(m) = button.spec.action {
                button.update(phase: state.phase(m), uppercase: uppercase)
            } else {
                button.update(phase: .off, uppercase: uppercase)
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        var area = bounds.insetBy(dx: Self.inset, dy: Self.inset)

        if let stick {
            if side == .full {
                let size = Self.fullStickSize
                stick.frame = CGRect(
                    x: area.maxX - Self.fullStickColumn + (Self.fullStickColumn - size) / 2,
                    y: area.midY - size / 2, width: size, height: size)
                area.size.width -= Self.fullStickColumn
            } else {
                let size = Self.splitStickSize
                stick.frame = CGRect(x: area.midX - size / 2, y: area.maxY - size, width: size, height: size)
                area.size.height -= size + Self.gap
            }
        }

        let weights = rows.map { $0.reduce(0) { $0 + $1.spec.weight } }
        guard let widest = weights.max(), widest > 0, area.width > 0, area.height > 0 else { return }
        let unit = area.width / CGFloat(widest)
        let count = CGFloat(rows.count)
        let rowHeight = min(area.height / count, Self.maxRowHeight)
        var y = area.minY + (area.height - rowHeight * count) / 2

        for (row, weight) in zip(rows, weights) {
            var x = area.minX + (area.width - unit * CGFloat(weight)) / 2
            for button in row {
                let width = unit * CGFloat(button.spec.weight)
                button.frame = CGRect(x: x, y: y, width: width, height: rowHeight)
                    .insetBy(dx: Self.gap / 2, dy: Self.gap / 2)
                x += width
            }
            y += rowHeight
        }
    }
}
#endif
