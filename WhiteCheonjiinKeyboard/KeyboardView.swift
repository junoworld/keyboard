import UIKit

final class KeyboardView: UIView {

    struct RowItem {
        let spec: KeySpec
        let button: KeyButton?
    }

    var onCommand: ((KeyCommand, Bool) -> Void)?
    var onCandidate: ((String) -> Void)?

    private(set) var columns: CGFloat = 8
    private var rowItems: [[RowItem]] = []

    private let candidateBar = UIView()
    private let candidateScroll = UIScrollView()
    private let candidateStack = UIStackView()
    private var candidateVisible = false

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = KeyboardTheme.background
        setupCandidateBar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = KeyboardTheme.background
        setupCandidateBar()
    }

    private func setupCandidateBar() {
        candidateBar.isHidden = true
        addSubview(candidateBar)

        candidateScroll.showsHorizontalScrollIndicator = false
        candidateScroll.translatesAutoresizingMaskIntoConstraints = false
        candidateBar.addSubview(candidateScroll)

        candidateStack.axis = .horizontal
        candidateStack.spacing = 6
        candidateStack.alignment = .fill
        candidateStack.translatesAutoresizingMaskIntoConstraints = false
        candidateScroll.addSubview(candidateStack)

        NSLayoutConstraint.activate([
            candidateScroll.leadingAnchor.constraint(equalTo: candidateBar.leadingAnchor, constant: 6),
            candidateScroll.trailingAnchor.constraint(equalTo: candidateBar.trailingAnchor, constant: -6),
            candidateScroll.topAnchor.constraint(equalTo: candidateBar.topAnchor, constant: 4),
            candidateScroll.bottomAnchor.constraint(equalTo: candidateBar.bottomAnchor, constant: -4),
            candidateStack.leadingAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.leadingAnchor),
            candidateStack.trailingAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.trailingAnchor),
            candidateStack.topAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.topAnchor),
            candidateStack.bottomAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.bottomAnchor),
            candidateStack.heightAnchor.constraint(equalTo: candidateScroll.frameLayoutGuide.heightAnchor)
        ])
    }

    // MARK: - Rows

    func setRows(_ rows: [[KeySpec]], columns: CGFloat) {
        self.columns = columns
        for row in rowItems {
            for item in row {
                item.button?.removeFromSuperview()
            }
        }
        rowItems.removeAll()

        for row in rows {
            var items: [RowItem] = []
            for spec in row {
                if spec.spacer {
                    items.append(RowItem(spec: spec, button: nil))
                    continue
                }
                let button = KeyButton(spec: spec)
                let command = spec.command
                button.onTap = { [weak self] in
                    self?.onCommand?(command, false)
                }
                if let longPress = spec.longPress {
                    button.onLongPress = { [weak self] in
                        self?.onCommand?(longPress, true)
                    }
                }
                addSubview(button)
                items.append(RowItem(spec: spec, button: button))
            }
            rowItems.append(items)
        }
        setNeedsLayout()
    }

    // MARK: - Candidates (한자)

    func showCandidates(_ candidates: [String]) {
        for view in candidateStack.arrangedSubviews {
            candidateStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        for candidate in candidates {
            let button = UIButton(type: .system)
            button.setTitle(candidate, for: .normal)
            button.setTitleColor(KeyboardTheme.primaryText, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 20)
            button.backgroundColor = KeyboardTheme.keyFill
            button.layer.cornerRadius = 6
            button.layer.cornerCurve = .continuous
            button.layer.borderWidth = 0.5
            button.layer.borderColor = KeyboardTheme.keyBorder.cgColor
            button.contentEdgeInsets = UIEdgeInsets(top: 2, left: 12, bottom: 2, right: 12)
            button.addAction(UIAction { [weak self] _ in
                self?.onCandidate?(candidate)
                self?.hideCandidates()
            }, for: .touchUpInside)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.heightAnchor.constraint(equalToConstant: 28).isActive = true
            candidateStack.addArrangedSubview(button)
        }
        candidateVisible = true
        candidateBar.isHidden = false
        setNeedsLayout()
    }

    func hideCandidates() {
        guard candidateVisible else { return }
        candidateVisible = false
        candidateBar.isHidden = true
        setNeedsLayout()
    }

    var isShowingCandidates: Bool { candidateVisible }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()

        let padding = KeyboardTheme.horizontalPadding
        let spacing = KeyboardTheme.keySpacing

        var top = padding
        if candidateVisible {
            candidateBar.frame = CGRect(x: 0, y: 0, width: bounds.width, height: KeyboardTheme.candidateBarHeight)
            top = KeyboardTheme.candidateBarHeight
        } else {
            candidateBar.frame = .zero
        }

        guard !rowItems.isEmpty else { return }

        let unit = (bounds.width - padding * 2 - spacing * (columns - 1)) / columns
        let rowCount = CGFloat(rowItems.count)
        let availableHeight = bounds.height - top - padding - spacing * (rowCount - 1)
        let rowHeight = max(24, availableHeight / rowCount)

        for (rowIndex, items) in rowItems.enumerated() {
            var x = padding
            let y = top + CGFloat(rowIndex) * (rowHeight + spacing)
            for item in items {
                let width = unit * item.spec.units + spacing * (item.spec.units - 1)
                item.button?.frame = CGRect(x: x, y: y, width: width, height: rowHeight)
                x += width + spacing
            }
        }
    }
}
