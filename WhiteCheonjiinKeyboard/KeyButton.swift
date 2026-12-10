import UIKit

final class KeyButton: UIControl {

    private let label = UILabel()
    private let hintLabel = UILabel()
    private let iconView = UIImageView()
    private var longPressFired = false

    var onTap: (() -> Void)?
    var onLongPress: (() -> Void)?

    init(spec: KeySpec) {
        super.init(frame: .zero)

        backgroundColor = KeyboardTheme.keyFill
        layer.cornerRadius = KeyboardTheme.keyCornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 0.5
        layer.borderColor = KeyboardTheme.keyBorder.cgColor
        layer.shadowColor = KeyboardTheme.keyShadow.cgColor
        layer.shadowOpacity = 1
        layer.shadowRadius = 1.2
        layer.shadowOffset = CGSize(width: 0, height: 1)

        isAccessibilityElement = true
        accessibilityTraits = .keyboardKey

        if let symbolName = spec.symbol {
            let configuration = UIImage.SymbolConfiguration(pointSize: spec.iconPointSize, weight: .regular)
            iconView.image = UIImage(systemName: symbolName, withConfiguration: configuration)
            iconView.tintColor = KeyboardTheme.primaryText
            iconView.contentMode = .scaleAspectFit
            iconView.isUserInteractionEnabled = false
            iconView.translatesAutoresizingMaskIntoConstraints = false
            addSubview(iconView)
            NSLayoutConstraint.activate([
                iconView.centerXAnchor.constraint(equalTo: centerXAnchor),
                iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
                iconView.widthAnchor.constraint(equalToConstant: spec.iconPointSize + 6),
                iconView.heightAnchor.constraint(equalToConstant: spec.iconPointSize + 6)
            ])
            accessibilityLabel = spec.accessibilityLabel
        } else {
            label.text = spec.label
            label.textColor = KeyboardTheme.primaryText
            label.textAlignment = .center
            label.font = .systemFont(ofSize: spec.fontSize, weight: spec.fontWeight)
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.4
            label.isUserInteractionEnabled = false
            label.translatesAutoresizingMaskIntoConstraints = false
            addSubview(label)
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: centerXAnchor),
                label.centerYAnchor.constraint(equalTo: centerYAnchor),
                label.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -6)
            ])
            accessibilityLabel = spec.accessibilityLabel.isEmpty ? spec.label : spec.accessibilityLabel
        }

        if let hint = spec.hint, !hint.isEmpty {
            hintLabel.text = hint
            hintLabel.textColor = KeyboardTheme.hintText
            hintLabel.textAlignment = .right
            hintLabel.font = .systemFont(ofSize: 11, weight: .regular)
            hintLabel.isUserInteractionEnabled = false
            hintLabel.translatesAutoresizingMaskIntoConstraints = false
            addSubview(hintLabel)
            NSLayoutConstraint.activate([
                hintLabel.topAnchor.constraint(equalTo: topAnchor, constant: 3),
                hintLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -5)
            ])
        }

        if spec.longPress != nil {
            let recognizer = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
            recognizer.minimumPressDuration = 0.42
            recognizer.cancelsTouchesInView = false
            addGestureRecognizer(recognizer)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setPressed(_ pressed: Bool) {
        let color = pressed ? KeyboardTheme.keyPressed : KeyboardTheme.keyFill
        UIView.animate(withDuration: 0.05) {
            self.backgroundColor = color
        }
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: KeyboardTheme.keyCornerRadius).cgPath
    }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        setPressed(true)
        return super.beginTracking(touch, with: event)
    }

    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        setPressed(false)
        let wasLongPress = longPressFired
        longPressFired = false
        super.endTracking(touch, with: event)
        guard !wasLongPress else { return }
        if let touch = touch, bounds.contains(touch.location(in: self)) {
            onTap?()
        }
    }

    override func cancelTracking(with event: UIEvent?) {
        setPressed(false)
        longPressFired = false
        super.cancelTracking(with: event)
    }

    @objc private func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
        guard recognizer.state == .began, onLongPress != nil else { return }
        longPressFired = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onLongPress?()
    }
}
