#if canImport(UIKit)
import AudioToolbox
import DeskCore
import UIKit

/// One key of the on-screen keyboard. Fires on touch down, like a hardware key.
final class KeyButton: UIControl {
    let spec: KeySpec
    var onPress: (() -> Void)?

    private let titleLabel = UILabel()
    private let iconView = UIImageView()
    private var phase: ModifierPhase = .off

    private static let impact = UIImpactFeedbackGenerator(style: .light)
    private static let keyClickSound: SystemSoundID = 1104

    init(spec: KeySpec) {
        self.spec = spec
        super.init(frame: .zero)

        isExclusiveTouch = false
        layer.cornerRadius = 9
        layer.cornerCurve = .continuous

        if let symbol = spec.symbol {
            iconView.image = UIImage(
                systemName: symbol,
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .medium))
            iconView.tintColor = .white
            iconView.contentMode = .center
            addSubview(iconView)
        } else {
            titleLabel.text = spec.label
            titleLabel.textColor = .white
            titleLabel.textAlignment = .center
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.minimumScaleFactor = 0.6
            titleLabel.font = isCharacter
                ? .systemFont(ofSize: 18, weight: .regular)
                : .systemFont(ofSize: 13, weight: .semibold)
            addSubview(titleLabel)
        }

        isAccessibilityElement = true
        accessibilityLabel = spec.label
        accessibilityTraits = [.keyboardKey]

        addAction(UIAction { [weak self] _ in self?.pressed() }, for: .touchDown)
        applyStyle()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private var isCharacter: Bool {
        if case let .char(c) = spec.action { return c != " " }
        return false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        titleLabel.frame = bounds.insetBy(dx: 3, dy: 0)
        iconView.frame = bounds
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        applyStyle()
    }

    /// `phase` only matters for modifier keys; `uppercase` only for letters.
    func update(phase: ModifierPhase, uppercase: Bool) {
        if case let .char(c) = spec.action, c != " " {
            titleLabel.text = uppercase ? c.uppercased() : c
        }
        guard phase != self.phase else { return }
        self.phase = phase
        applyStyle()
        accessibilityValue = phase == .off ? nil : (phase == .locked ? "travado" : "ativo")
    }

    private func applyStyle() {
        switch phase {
        case .off:
            backgroundColor = UIColor(white: 1, alpha: isCharacter ? 0.16 : 0.09)
            layer.borderWidth = 0
        case .oneShot:
            backgroundColor = tintColor.withAlphaComponent(0.85)
            layer.borderWidth = 0
        case .locked:
            backgroundColor = tintColor
            layer.borderWidth = 2
            layer.borderColor = UIColor.white.cgColor
        }
    }

    private func pressed() {
        onPress?()

        AudioServicesPlaySystemSound(Self.keyClickSound)
        Self.impact.impactOccurred()

        guard !UIAccessibility.isReduceMotionEnabled else { return }
        transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        UIView.animate(
            withDuration: 0.11, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            self.transform = .identity
        }
    }
}
#endif
