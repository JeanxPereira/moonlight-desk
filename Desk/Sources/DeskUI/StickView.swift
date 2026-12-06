#if canImport(UIKit)
import DeskCore
import UIKit

/// Arrow stick: drag the knob to repeat an arrow key, faster near the rim.
final class StickView: UIView {
    /// Called once per repeated step.
    var onStep: ((StickDirection) -> Void)?
    /// Called when the finger lifts. The argument tells whether any step fired.
    var onRelease: ((Bool) -> Void)?

    private let knob = UIView()
    private var offset = CGPoint.zero
    private var current: (direction: StickDirection, interval: Double)?
    private var timer: Timer?
    private var didStep = false
    private let feedback = UISelectionFeedbackGenerator()

    override init(frame: CGRect) {
        super.init(frame: frame)

        backgroundColor = UIColor(white: 1, alpha: 0.08)
        layer.borderWidth = 1
        layer.borderColor = UIColor(white: 1, alpha: 0.18).cgColor

        knob.backgroundColor = UIColor(white: 1, alpha: 0.55)
        knob.isUserInteractionEnabled = false
        addSubview(knob)

        isAccessibilityElement = true
        accessibilityLabel = "Setas"
        accessibilityTraits = [.adjustable]
        accessibilityCustomActions = [
            ("Seta para cima", StickDirection.up), ("Seta para baixo", .down),
            ("Seta para a esquerda", .left), ("Seta para a direita", .right),
        ].map { name, direction in
            UIAccessibilityCustomAction(name: name) { [weak self] _ in
                self?.onStep?(direction)
                self?.onRelease?(true)
                return true
            }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func accessibilityIncrement() {
        onStep?(.up)
        onRelease?(true)
    }

    override func accessibilityDecrement() {
        onStep?(.down)
        onRelease?(true)
    }

    private var knobSize: CGFloat { bounds.width * 0.44 }
    private var travel: CGFloat { (bounds.width - knobSize) / 2 }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.width / 2
        knob.bounds = CGRect(x: 0, y: 0, width: knobSize, height: knobSize)
        knob.layer.cornerRadius = knobSize / 2
        placeKnob()
    }

    private func placeKnob() {
        knob.center = CGPoint(x: bounds.midX + offset.x, y: bounds.midY + offset.y)
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        didStep = false
        feedback.prepare()
        track(touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        track(touches)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        release()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        release()
    }

    private func track(_ touches: Set<UITouch>) {
        guard let touch = touches.first, travel > 0 else { return }
        let p = touch.location(in: self)
        var dx = p.x - bounds.midX
        var dy = p.y - bounds.midY
        let distance = (dx * dx + dy * dy).squareRoot()
        if distance > travel {
            dx *= travel / distance
            dy *= travel / distance
        }
        offset = CGPoint(x: dx, y: dy)
        placeKnob()
        apply(StickRepeater.sample(dx: Double(dx / travel), dy: Double(dy / travel)))
    }

    private func apply(_ sample: (direction: StickDirection, interval: Double)?) {
        guard let sample else {
            current = nil
            stopTimer()
            return
        }
        let previous = current
        current = sample
        if previous?.direction != sample.direction {
            step()
            schedule(sample.interval)
        } else if previous?.interval != sample.interval {
            schedule(sample.interval)
        }
    }

    private func schedule(_ interval: Double) {
        stopTimer()
        let timer = Timer(timeInterval: interval, target: self, selector: #selector(step), userInfo: nil, repeats: true)
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    @objc private func step() {
        guard let current else { return }
        didStep = true
        onStep?(current.direction)
        feedback.selectionChanged()
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func release() {
        stop()
        onRelease?(didStep)
        didStep = false
    }

    /// Stops repeating and recentres the knob.
    func stop() {
        stopTimer()
        current = nil
        offset = .zero
        if UIAccessibility.isReduceMotionEnabled || window == nil {
            placeKnob()
        } else {
            UIView.animate(
                withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0,
                options: [.allowUserInteraction, .beginFromCurrentState]
            ) {
                self.placeKnob()
            }
        }
    }
}
#endif
