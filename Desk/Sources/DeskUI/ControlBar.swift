#if canImport(UIKit)
import DeskCore
import UIKit

/// Capsule of quick actions shown next to the handle.
final class ControlBar: UIView {
    enum Action {
        case toggleKeyboard
        case setMode(KeyboardMode)
        case systemKeyboard
        case resetZoom
        case exit
    }

    static let height: CGFloat = 44
    private static let padding: CGFloat = 6

    var onAction: ((Action) -> Void)?

    private let surface = GlassSurface(cornerRadius: ControlBar.height / 2)
    private let stack = UIStackView()
    private let modeControl = UISegmentedControl(items: ["Inteiro", "Dividido"])

    init() {
        super.init(frame: .zero)

        surface.frame = bounds
        surface.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(surface)

        modeControl.accessibilityLabel = "Modo do teclado"
        modeControl.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.onAction?(.setMode(self.modeControl.selectedSegmentIndex == 1 ? .split : .full))
        }, for: .valueChanged)

        let exit = button("xmark", label: "Sair", tint: .systemRed, action: .exit)
        let zoom = button("arrow.down.right.and.arrow.up.left", label: "Zoom normal", action: .resetZoom)
        [
            button("keyboard.chevron.compact.down", label: "Teclado", action: .toggleKeyboard),
            modeControl,
            button("globe", label: "Teclado do iOS", action: .systemKeyboard),
            zoom,
            exit,
        ].forEach(stack.addArrangedSubview)

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 2
        stack.setCustomSpacing(8, after: modeControl)
        // Keeps the destructive action apart from the others.
        stack.setCustomSpacing(12, after: zoom)
        stack.translatesAutoresizingMaskIntoConstraints = false
        surface.contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: surface.contentView.leadingAnchor, constant: Self.padding),
            stack.centerYAnchor.constraint(equalTo: surface.contentView.centerYAnchor),
            stack.heightAnchor.constraint(equalToConstant: Self.height),
        ])
        sync()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    /// Size the bar needs to show all its actions.
    var fittingSize: CGSize {
        let content = stack.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
        return CGSize(width: content.width + Self.padding * 2, height: Self.height)
    }

    /// Reflects the stored keyboard mode.
    func sync() {
        modeControl.selectedSegmentIndex = DeskDefaults.keyboardMode == .split ? 1 : 0
    }

    private func button(_ symbol: String, label: String, tint: UIColor = .white, action: Action) -> UIButton {
        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(
            systemName: symbol,
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .medium))
        configuration.baseForegroundColor = tint
        let button = UIButton(
            configuration: configuration,
            primaryAction: UIAction { [weak self] _ in self?.onAction?(action) })
        button.accessibilityLabel = label
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 44),
            button.heightAnchor.constraint(equalToConstant: Self.height),
        ])
        return button
    }
}
#endif
