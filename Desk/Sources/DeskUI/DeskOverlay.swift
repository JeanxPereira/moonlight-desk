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
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

/// The Desk controls drawn over a running stream.
@MainActor
@objc public final class DeskOverlay: NSObject {
    private let host: UIView
    private var keyboard: KeyboardController?
    private weak var delegate: DeskOverlayDelegate?
    private weak var scrollView: UIScrollView?

    /// Adds the overlay on top of the current subviews of `container`.
    @objc public init(container: UIView, scrollView: UIScrollView?, sink: DeskInputSink, delegate: DeskOverlayDelegate) {
        let host = PassthroughView(frame: container.bounds)
        host.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.overrideUserInterfaceStyle = .dark
        container.addSubview(host)

        self.host = host
        self.scrollView = scrollView
        self.delegate = delegate
        keyboard = KeyboardController(host: host, sink: sink)
        super.init()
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
        host.removeFromSuperview()
    }
}
#endif
