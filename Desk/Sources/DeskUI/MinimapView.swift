#if canImport(UIKit)
import UIKit

/// Shows which part of the stream is on screen and moves the view when touched.
final class MinimapView: UIView {
    static let width: CGFloat = 120

    /// Called with the touched point, in 0...1 of the stream.
    var onPick: ((CGPoint) -> Void)?

    /// Visible part of the stream, in 0...1.
    var viewport = CGRect(x: 0, y: 0, width: 1, height: 1) {
        didSet { setNeedsLayout() }
    }

    private let surface = GlassSurface(cornerRadius: 10)
    private let indicator = UIView()

    init() {
        super.init(frame: .zero)

        surface.frame = bounds
        surface.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(surface)

        indicator.isUserInteractionEnabled = false
        indicator.backgroundColor = UIColor(white: 1, alpha: 0.22)
        indicator.layer.borderColor = UIColor.white.cgColor
        indicator.layer.borderWidth = 1.5
        indicator.layer.cornerRadius = 3
        surface.contentView.addSubview(indicator)
        surface.contentView.clipsToBounds = true
        surface.contentView.layer.cornerRadius = 10

        isAccessibilityElement = true
        accessibilityLabel = "Mini-mapa"
        accessibilityHint = "Toque para mover a área visível"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        indicator.frame = CGRect(
            x: viewport.minX * bounds.width, y: viewport.minY * bounds.height,
            width: viewport.width * bounds.width, height: viewport.height * bounds.height)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        pick(touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        pick(touches)
    }

    private func pick(_ touches: Set<UITouch>) {
        guard let touch = touches.first, bounds.width > 0, bounds.height > 0 else { return }
        let p = touch.location(in: self)
        onPick?(CGPoint(
            x: min(max(p.x / bounds.width, 0), 1),
            y: min(max(p.y / bounds.height, 0), 1)))
    }
}
#endif
