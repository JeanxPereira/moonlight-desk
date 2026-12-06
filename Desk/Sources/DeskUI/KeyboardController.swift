#if canImport(UIKit)
import DeskCore
import UIKit

/// Owns the keyboard panels and turns key presses into events for the host.
@MainActor
final class KeyboardController: NSObject {
    private let host: UIView
    private var sink: DeskInputSink?

    private var state = ModifierState()
    private var showsSymbols = false
    private var mode: KeyboardMode
    private var panels: [KeyboardPanelView] = []
    private(set) var isVisible = false

    /// Called after the keyboard is shown, hidden or changes mode.
    var onChange: (() -> Void)?

    /// Height of the stream hidden behind the keyboard. Only the full keyboard covers it.
    var coveredHeight: CGFloat {
        guard isVisible, mode == .full, let panel = panels.first else { return 0 }
        host.layoutIfNeeded()
        return panel.bounds.height + 6
    }

    init(host: UIView, sink: DeskInputSink) {
        self.host = host
        self.sink = sink
        mode = DeskDefaults.keyboardMode
        super.init()
        build()
        NotificationCenter.default.addObserver(
            self, selector: #selector(defaultsChanged), name: DeskDefaults.didChange, object: nil)
    }

    private var layer: KeyboardLayer {
        if state.isActive(.fn) { return .fn }
        return showsSymbols ? .symbols : .letters
    }

    // MARK: - Panels

    private func build() {
        panels.forEach {
            $0.stick?.stop()
            $0.removeFromSuperview()
        }
        panels = KeyboardLayouts.panels(mode: mode, layer: layer).map { layout in
            let panel = KeyboardPanelView(layout: layout)
            panel.onKey = { [weak self] spec in self?.press(spec) }
            panel.stick?.onStep = { [weak self] direction in self?.step(direction) }
            panel.stick?.onRelease = { [weak self] didStep in self?.stickReleased(didStep: didStep) }
            panel.translatesAutoresizingMaskIntoConstraints = false
            panel.isHidden = !isVisible
            // Below the handle and the control bar.
            host.insertSubview(panel, at: 0)
            NSLayoutConstraint.activate(constraints(for: panel))
            panel.refresh(state)
            return panel
        }
    }

    private func constraints(for panel: KeyboardPanelView) -> [NSLayoutConstraint] {
        let safe = host.safeAreaLayoutGuide
        switch panel.side {
        case .full:
            return [
                panel.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
                panel.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
                panel.bottomAnchor.constraint(equalTo: host.bottomAnchor, constant: -6),
                panel.heightAnchor.constraint(equalTo: host.heightAnchor, multiplier: 0.5),
            ]
        case .left, .right:
            let edge = panel.side == .left
                ? panel.leadingAnchor.constraint(equalTo: safe.leadingAnchor)
                : panel.trailingAnchor.constraint(equalTo: safe.trailingAnchor)
            return [
                edge,
                panel.widthAnchor.constraint(equalTo: host.widthAnchor, multiplier: 0.25),
                panel.topAnchor.constraint(equalTo: host.topAnchor, constant: 52),
                panel.bottomAnchor.constraint(equalTo: host.bottomAnchor, constant: -8),
            ]
        }
    }

    /// Shows the keys of the current layer on the existing panels.
    private func reload() {
        for (panel, layout) in zip(panels, KeyboardLayouts.panels(mode: mode, layer: layer)) {
            panel.apply(layout)
            panel.refresh(state)
        }
    }

    @objc private func defaultsChanged() {
        let wanted = DeskDefaults.keyboardMode
        guard wanted != mode else { return }
        mode = wanted
        build()
        onChange?()

        guard isVisible, !UIAccessibility.isReduceMotionEnabled else { return }
        let panels = panels
        panels.forEach { $0.alpha = 0 }
        UIView.animate(withDuration: 0.2) {
            panels.forEach { $0.alpha = 1 }
        }
    }

    // MARK: - Visibility

    func toggle() {
        setVisible(!isVisible)
    }

    func setVisible(_ visible: Bool) {
        guard visible != isVisible else { return }
        isVisible = visible
        host.layoutIfNeeded()
        let animated = !UIAccessibility.isReduceMotionEnabled

        for panel in panels {
            if visible {
                if panel.isHidden {
                    panel.transform = animated ? offscreen(panel) : .identity
                }
                panel.isHidden = false
            } else {
                panel.stick?.stop()
            }
            let target = visible ? CGAffineTransform.identity : offscreen(panel)
            guard animated else {
                panel.transform = .identity
                panel.isHidden = !visible
                continue
            }
            UIView.animate(
                withDuration: 0.25, delay: 0, options: [.beginFromCurrentState, .curveEaseOut]
            ) {
                panel.transform = target
            } completion: { [weak self] _ in
                if self?.isVisible == false {
                    panel.isHidden = true
                }
            }
        }
        onChange?()
    }

    private func offscreen(_ panel: KeyboardPanelView) -> CGAffineTransform {
        let margin: CGFloat = 12
        switch panel.side {
        case .full:
            return CGAffineTransform(translationX: 0, y: panel.bounds.height + margin)
        case .left:
            return CGAffineTransform(translationX: -(panel.bounds.width + host.safeAreaInsets.left + margin), y: 0)
        case .right:
            return CGAffineTransform(translationX: panel.bounds.width + host.safeAreaInsets.right + margin, y: 0)
        }
    }

    // MARK: - Input

    private func press(_ spec: KeySpec) {
        let before = layer
        switch spec.action {
        case let .modifier(m):
            state.tap(m, at: CACurrentMediaTime())
        case .layerToggle:
            showsSymbols.toggle()
        case .char, .key, .ctrlAltDel:
            send(resolver.resolve(spec.action, state: state))
            state.consumeOneShots()
        }
        refresh(from: before)
    }

    private func step(_ direction: StickDirection) {
        let key = StickRepeater.key(for: direction, fn: state.isActive(.fn))
        send(resolver.resolve(.key(key), state: state))
    }

    /// One-shot modifiers last for the whole drag, so they are spent on release.
    private func stickReleased(didStep: Bool) {
        guard didStep else { return }
        let before = layer
        state.consumeOneShots()
        refresh(from: before)
    }

    private func refresh(from before: KeyboardLayer) {
        if layer != before {
            reload()
        } else {
            panels.forEach { $0.refresh(state) }
        }
    }

    private var resolver: KeyResolver {
        KeyResolver(hostLayout: DeskDefaults.hostLayout)
    }

    private func send(_ events: [OutputEvent]) {
        guard let sink else { return }
        for event in events {
            switch event {
            case let .text(text):
                sink.deskSendText(text)
            case let .key(code, down, modifiers):
                sink.deskSendKey(code, down: down, modifiers: Int8(bitPattern: modifiers))
            }
        }
    }

    func teardown() {
        NotificationCenter.default.removeObserver(self)
        panels.forEach {
            $0.stick?.stop()
            $0.removeFromSuperview()
        }
        panels = []
        sink = nil
    }
}
#endif
