#if canImport(UIKit)
import UIKit

/// Small floating button that opens the control bar. It can be dragged and
/// rests against the nearest side edge.
final class HandleButton: UIView {
    static let size: CGFloat = 44
    private static let margin: CGFloat = 8
    private static let idleDelay: TimeInterval = 4
    private static let idleAlpha: CGFloat = 0.25

    var onTap: (() -> Void)?
    /// Called whenever the button moves.
    var onMove: (() -> Void)?
    /// While true the button does not fade.
    var staysAwake = false {
        didSet { wake() }
    }

    private let surface = GlassSurface(cornerRadius: HandleButton.size / 2)
    private var idleTimer: Timer?
    private var isDragging = false

    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: Self.size, height: Self.size))

        surface.frame = bounds
        surface.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(surface)

        let icon = UIImageView(image: UIImage(
            systemName: "keyboard",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)))
        icon.tintColor = .white
        icon.contentMode = .center
        icon.frame = bounds
        icon.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        surface.contentView.addSubview(icon)

        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
        addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(panned)))

        isAccessibilityElement = true
        accessibilityLabel = "Controles do Desk"
        accessibilityTraits = [.button]
        wake()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    // MARK: - Position

    /// Puts the button at its saved position, or the top right corner, inside `host`.
    func place(in host: UIView) {
        guard !isDragging else { return }
        let limits = Self.limits(in: host)
        let wanted = DeskDefaults.handlePosition ?? CGPoint(x: limits.maxX, y: limits.minY)
        center = Self.resting(wanted, limits: limits)
        onMove?()
    }

    /// Area the centre may occupy.
    private static func limits(in host: UIView) -> CGRect {
        let inset = margin + size / 2
        let safe = host.bounds.inset(by: host.safeAreaInsets)
        let area = safe.insetBy(dx: inset, dy: inset)
        return area.width > 0 && area.height > 0 ? area : host.bounds
    }

    private static func resting(_ p: CGPoint, limits: CGRect) -> CGPoint {
        CGPoint(
            x: p.x < limits.midX ? limits.minX : limits.maxX,
            y: min(max(p.y, limits.minY), limits.maxY))
    }

    @objc private func panned(_ pan: UIPanGestureRecognizer) {
        guard let host = superview else { return }
        wake()
        switch pan.state {
        case .began:
            isDragging = true
        case .changed:
            let move = pan.translation(in: host)
            pan.setTranslation(.zero, in: host)
            let bounds = host.bounds.insetBy(dx: Self.size / 2, dy: Self.size / 2)
            center = CGPoint(
                x: min(max(center.x + move.x, bounds.minX), bounds.maxX),
                y: min(max(center.y + move.y, bounds.minY), bounds.maxY))
            onMove?()
        case .ended, .cancelled, .failed:
            isDragging = false
            let target = Self.resting(center, limits: Self.limits(in: host))
            DeskDefaults.handlePosition = target
            guard !UIAccessibility.isReduceMotionEnabled else {
                center = target
                onMove?()
                return
            }
            UIView.animate(
                withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.75, initialSpringVelocity: 0,
                options: [.allowUserInteraction, .beginFromCurrentState]
            ) {
                self.center = target
                self.onMove?()
            }
        default:
            break
        }
    }

    @objc private func tapped() {
        wake()
        onTap?()
    }

    override func accessibilityActivate() -> Bool {
        tapped()
        return true
    }

    // MARK: - Idle fade

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        wake()
        super.touchesBegan(touches, with: event)
    }

    private func wake() {
        idleTimer?.invalidate()
        idleTimer = nil
        if alpha != 1 {
            UIView.animate(withDuration: 0.15, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]) {
                self.alpha = 1
            }
        }
        guard !staysAwake else { return }
        let timer = Timer(
            timeInterval: Self.idleDelay, target: self, selector: #selector(fade), userInfo: nil, repeats: false)
        RunLoop.main.add(timer, forMode: .common)
        idleTimer = timer
    }

    @objc private func fade() {
        idleTimer = nil
        UIView.animate(withDuration: 0.4, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]) {
            self.alpha = Self.idleAlpha
        }
    }

    func stop() {
        idleTimer?.invalidate()
        idleTimer = nil
    }
}
#endif
