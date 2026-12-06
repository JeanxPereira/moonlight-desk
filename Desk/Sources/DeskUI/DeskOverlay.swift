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

    private let minimap = MinimapView()
    private var minimapTimer: Timer?
    private var edgeObserver: TouchObserver?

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

        keyboard?.onChange = { [weak self] in self?.updateInset() }

        minimap.alpha = 0
        minimap.isHidden = true
        minimap.onPick = { [weak self] p in self?.centerStream(on: p) }
        host.addSubview(minimap)

        // A scroll view that pans is in direct touch mode, where the cursor follows the finger.
        if let scrollView, scrollView.panGestureRecognizer.isEnabled {
            let observer = TouchObserver(target: nil, action: nil)
            observer.onMove = { [weak self] touch, event in self?.scrollAtEdge(touch, event) }
            scrollView.addGestureRecognizer(observer)
            edgeObserver = observer
        }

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
            self.placeMinimap()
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
        minimapTimer?.invalidate()
        minimapTimer = nil
        if let edgeObserver {
            edgeObserver.view?.removeGestureRecognizer(edgeObserver)
        }
        edgeObserver = nil
        scrollView?.contentInset.bottom = 0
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
            scrollView?.setZoomScale(1, animated: !UIAccessibility.isReduceMotionEnabled)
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

    // MARK: - Zoom

    /// Call when the stream's scroll view zooms or scrolls.
    @objc public func scrollViewDidChange() {
        updateMinimap()
    }

    /// Size of the zoomed stream. A scroll view that never zoomed reports none.
    private func contentSize(of scrollView: UIScrollView) -> CGSize {
        let size = scrollView.contentSize
        return size.width > 0 && size.height > 0 ? size : scrollView.bounds.size
    }

    /// Lets the stream scroll up by the height the full keyboard covers.
    private func updateInset() {
        guard let scrollView else { return }
        let inset = keyboard?.coveredHeight ?? 0
        if scrollView.contentInset.bottom != inset {
            let content = contentSize(of: scrollView)
            scrollView.contentSize = content
            scrollView.contentInset.bottom = inset
            let target = ZoomMath.clampedOffset(
                scrollView.contentOffset, contentSize: content,
                boundsSize: scrollView.bounds.size, bottomInset: inset)
            if target != scrollView.contentOffset {
                scrollView.setContentOffset(target, animated: !UIAccessibility.isReduceMotionEnabled)
            }
        }
        updateMinimap()
    }

    private func centerStream(on p: CGPoint) {
        guard let scrollView else { return }
        scrollView.contentOffset = ZoomMath.offset(
            centeringOn: p, contentSize: contentSize(of: scrollView),
            boundsSize: scrollView.bounds.size, bottomInset: scrollView.contentInset.bottom)
    }

    /// In direct touch mode, a finger near an edge of a zoomed stream pulls the view that way.
    private func scrollAtEdge(_ touch: UITouch, _ event: UIEvent) {
        guard let scrollView, scrollView.zoomScale > 1, event.allTouches?.count == 1 else { return }
        let reach: CGFloat = 24
        let step: CGFloat = 12
        let frame = scrollView.frame
        let p = touch.location(in: scrollView.superview)

        var offset = scrollView.contentOffset
        if p.x < frame.minX + reach { offset.x -= step }
        if p.x > frame.maxX - reach { offset.x += step }
        if p.y < frame.minY + reach { offset.y -= step }
        if p.y > frame.maxY - reach { offset.y += step }
        guard offset != scrollView.contentOffset else { return }

        scrollView.contentOffset = ZoomMath.clampedOffset(
            offset, contentSize: contentSize(of: scrollView),
            boundsSize: scrollView.bounds.size, bottomInset: scrollView.contentInset.bottom)
    }

    // MARK: - Minimap

    private func placeMinimap() {
        guard let scrollView else { return }
        let size = scrollView.bounds.size
        guard size.width > 0 else { return }
        let margin: CGFloat = 8
        minimap.frame = CGRect(
            x: host.safeAreaInsets.left + margin, y: host.safeAreaInsets.top + margin,
            width: MinimapView.width, height: MinimapView.width * size.height / size.width)
    }

    private func updateMinimap() {
        guard let scrollView else { return }
        minimap.viewport = ZoomMath.viewport(
            contentSize: contentSize(of: scrollView), offset: scrollView.contentOffset,
            boundsSize: scrollView.bounds.size)

        minimapTimer?.invalidate()
        minimapTimer = nil

        // With the full keyboard open the minimap is the only way to move an
        // unzoomed stream in trackpad mode, so it stays.
        let keyboardCovers = scrollView.contentInset.bottom > 0
        guard scrollView.zoomScale > 1.01 || keyboardCovers else {
            setMinimapVisible(false)
            return
        }
        setMinimapVisible(true)
        guard !keyboardCovers else { return }

        let timer = Timer(timeInterval: 2, target: self, selector: #selector(minimapIdle), userInfo: nil, repeats: false)
        RunLoop.main.add(timer, forMode: .common)
        minimapTimer = timer
    }

    @objc private func minimapIdle() {
        minimapTimer = nil
        setMinimapVisible(false)
    }

    private func setMinimapVisible(_ visible: Bool) {
        guard visible == minimap.isHidden || (visible && minimap.alpha < 1) else { return }
        if visible {
            minimap.isHidden = false
        }
        guard !UIAccessibility.isReduceMotionEnabled else {
            minimap.alpha = visible ? 1 : 0
            minimap.isHidden = !visible
            return
        }
        UIView.animate(
            withDuration: 0.3, delay: 0, options: [.beginFromCurrentState, .allowUserInteraction]
        ) {
            self.minimap.alpha = visible ? 1 : 0
        } completion: { [weak self] finished in
            guard let self, finished, !visible else { return }
            self.minimap.isHidden = true
        }
    }
}
#endif
