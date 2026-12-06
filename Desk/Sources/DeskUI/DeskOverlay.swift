#if canImport(UIKit)
import DeskCore
import UIKit

/// Receives what the on-screen keyboard produces.
@objc public protocol DeskInputSink {
    func deskSendKey(_ code: Int16, down: Bool, modifiers: Int8)
    func deskSendText(_ text: String)
}

@objc public protocol DeskOverlayDelegate {
    func deskRequestSystemKeyboard()
    func deskRequestExit()
}

/// Lets touches outside its subviews reach the stream underneath.
private final class PassthroughView: UIView {
    var onLayout: (() -> Void)?

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?()
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }
}

/// The Desk controls drawn over a running stream.
@MainActor
@objc public final class DeskOverlay: NSObject {
    private let host: PassthroughView
    private let handle = HandleButton()
    private let bar = ControlBar()
    private var keyboard: KeyboardController?
    private weak var delegate: DeskOverlayDelegate?
    private weak var scrollView: UIScrollView?
    private var isBarVisible = false

    /// Returns the stream to its normal size.
    var resetZoomHandler: (() -> Void)?

    /// Adds the overlay on top of the current subviews of `container`.
    @objc public init(container: UIView, scrollView: UIScrollView?, sink: DeskInputSink, delegate: DeskOverlayDelegate) {
        host = PassthroughView(frame: container.bounds)
        self.scrollView = scrollView
        self.delegate = delegate
        super.init()

        host.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.overrideUserInterfaceStyle = .dark
        container.addSubview(host)

        keyboard = KeyboardController(host: host, sink: sink)

        bar.isHidden = true
        host.addSubview(bar)
        host.addSubview(handle)

        handle.onTap = { [weak self] in
            guard let self else { return }
            self.setBarVisible(!self.isBarVisible)
        }
        handle.onMove = { [weak self] in self?.positionBar() }
        bar.onAction = { [weak self] action in self?.perform(action) }
        host.onLayout = { [weak self] in
            guard let self else { return }
            self.handle.place(in: self.host)
        }
    }

    @objc public var isKeyboardVisible: Bool {
        keyboard?.isVisible ?? false
    }

    @objc public func toggleKeyboard() {
        keyboard?.toggle()
    }

    /// Removes the overlay and stops sending input. The overlay cannot be reused.
    @objc public func teardown() {
        keyboard?.teardown()
        keyboard = nil
        handle.stop()
        host.onLayout = nil
        host.removeFromSuperview()
    }

    // MARK: - Control bar

    private func perform(_ action: ControlBar.Action) {
        switch action {
        case .toggleKeyboard:
            keyboard?.toggle()
        case let .setMode(mode):
            DeskDefaults.keyboardMode = mode
            return
        case .systemKeyboard:
            keyboard?.setVisible(false)
            delegate?.deskRequestSystemKeyboard()
        case .resetZoom:
            resetZoomHandler?()
        case .exit:
            delegate?.deskRequestExit()
        }
        setBarVisible(false)
    }

    private func positionBar() {
        let size = bar.fittingSize
        let gap: CGFloat = 8
        let safe = host.bounds.inset(by: host.safeAreaInsets)
        let opensLeft = handle.center.x > host.bounds.midX
        var x = opensLeft ? handle.frame.minX - gap - size.width : handle.frame.maxX + gap
        x = min(max(x, safe.minX), max(safe.minX, safe.maxX - size.width))
        bar.bounds = CGRect(origin: .zero, size: size)
        bar.center = CGPoint(x: x + size.width / 2, y: handle.center.y)
    }

    private func setBarVisible(_ visible: Bool) {
        guard visible != isBarVisible else { return }
        isBarVisible = visible
        handle.staysAwake = visible
        if visible {
            bar.sync()
            positionBar()
        }

        guard !UIAccessibility.isReduceMotionEnabled else {
            bar.transform = .identity
            bar.alpha = 1
            bar.isHidden = !visible
            return
        }
        let collapsed = CGAffineTransform(scaleX: 0.9, y: 0.9)
        if visible {
            bar.isHidden = false
            bar.alpha = 0
            bar.transform = collapsed
        }
        UIView.animate(withDuration: 0.2, delay: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
            self.bar.alpha = visible ? 1 : 0
            self.bar.transform = visible ? .identity : collapsed
        } completion: { [weak self] _ in
            guard let self, !self.isBarVisible else { return }
            self.bar.isHidden = true
        }
    }
}
#endif
