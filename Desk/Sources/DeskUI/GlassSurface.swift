#if canImport(UIKit)
import UIKit

/// Background for floating controls: Liquid Glass when the user wants it and
/// the system allows it, an opaque dark surface otherwise.
public final class GlassSurface: UIView {
    /// Subviews go here, never on the surface itself.
    public let contentView = UIView()

    private let cornerRadius: CGFloat
    private var background: UIView?

    public var usesGlass: Bool {
        DeskDefaults.glassEnabled && !UIAccessibility.isReduceTransparencyEnabled
    }

    public init(cornerRadius: CGFloat) {
        self.cornerRadius = cornerRadius
        super.init(frame: .zero)

        contentView.frame = bounds
        contentView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(contentView)
        rebuild()

        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(rebuild), name: DeskDefaults.didChange, object: nil)
        center.addObserver(
            self, selector: #selector(rebuild),
            name: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    @objc private func rebuild() {
        let wantsGlass = usesGlass
        if let background, (background is UIVisualEffectView) == wantsGlass {
            return
        }
        background?.removeFromSuperview()

        let view: UIView
        if wantsGlass {
            let effectView = UIVisualEffectView(effect: UIGlassEffect())
            effectView.cornerConfiguration = .corners(radius: .fixed(Double(cornerRadius)))
            view = effectView
        } else {
            view = UIView()
            view.backgroundColor = UIColor(white: 0.11, alpha: 1)
            view.layer.cornerRadius = cornerRadius
            view.layer.cornerCurve = .continuous
            view.layer.borderWidth = 1
            view.layer.borderColor = UIColor(white: 0.18, alpha: 1).cgColor
        }
        view.isUserInteractionEnabled = false
        view.frame = bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(view, at: 0)
        background = view
    }
}
#endif
