#if canImport(UIKit)
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// Watches touches on a view without ever taking them from it.
final class TouchObserver: UIGestureRecognizer {
    var onMove: ((UITouch, UIEvent) -> Void)?

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        cancelsTouchesInView = false
        delaysTouchesEnded = false
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        if let touch = touches.first {
            onMove?(touch, event)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        let remaining = event.allTouches?.subtracting(touches) ?? []
        if remaining.isEmpty {
            state = .failed
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        state = .failed
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }
}
#endif
