import UIKit

final class KeyboardViewController: UIInputViewController {

    private enum Language {
        case korean
        case english
        case numbers
        case symbols
    }

    private let composer = HangulComposer()
    private var keyboardView: KeyboardView!
    private var language: Language = .korean
    private var shiftOn = false
    private var capsLock = false
    private var lastShiftTap: TimeInterval = 0
    private var cycleIdentifier: String?
    private var cycleIndex = 0

    /// UTF-16 length of the text currently inserted as in-progress composing.
    private var composingLength = 0

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = KeyboardTheme.background
        composer.delegate = self

        let keyboard = KeyboardView()
        keyboard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keyboard)
        NSLayoutConstraint.activate([
            keyboard.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            keyboard.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            keyboard.topAnchor.constraint(equalTo: view.topAnchor),
            keyboard.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        let heightConstraint = view.heightAnchor.constraint(equalToConstant: KeyboardTheme.preferredTotalHeight)
        heightConstraint.priority = UILayoutPriority(999)
        heightConstraint.isActive = true

        keyboard.onCommand = { [weak self] command, isLongPress in
            self?.handle(command, isLongPress: isLongPress)
        }
        keyboard.onCandidate = { [weak self] hanja in
            self?.applyHanja(hanja)
        }

        keyboardView = keyboard
        rebuild()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
    }

    override func textWillChange(_ textInput: UITextInput?) {
        super.textWillChange(textInput)
        cycleIdentifier = nil
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        cycleIdentifier = nil
    }

    // MARK: - Layout

    private func rebuild() {
        let showsGlobe = needsInputModeSwitchKey
        switch language {
        case .korean:
            keyboardView.setRows(KeyboardLayouts.korean(showsGlobe: showsGlobe), columns: 8)
        case .english:
            keyboardView.setRows(KeyboardLayouts.english(shift: shiftOn, caps: capsLock, showsGlobe: showsGlobe), columns: 10)
        case .numbers:
            keyboardView.setRows(KeyboardLayouts.numbers(showsGlobe: showsGlobe), columns: 10)
        case .symbols:
            keyboardView.setRows(KeyboardLayouts.symbols(showsGlobe: showsGlobe), columns: 10)
        }
    }

    // MARK: - Command handling

    private func handle(_ command: KeyCommand, isLongPress: Bool) {
        if case .cycle(let id, let symbols) = command {
            composer.endComposing()
            let index: Int
            if cycleIdentifier == id {
                index = (cycleIndex + 1) % symbols.count
            } else {
                index = 0
            }
            cycleIdentifier = id
            cycleIndex = index
            textDocumentProxy.insertText(symbols[index])
            return
        }

        cycleIdentifier = nil

        switch command {
        case .noop:
            break

        case .consonant(let cho):
            composer.inputConsonant(cho)

        case .vertical:
            composer.inputVowel("i")

        case .dot:
            composer.inputVowel("d")

        case .horizontal:
            composer.inputVowel("u")

        case .insert(let text):
            composer.endComposing()
            textDocumentProxy.insertText(text)

        case .cycle(_, _):
            break

        case .backspace:
            keyboardView.hideCandidates()
            composer.backspace()
            if !composer.hasComposing {
                composingLength = 0
            }

        case .newline:
            keyboardView.hideCandidates()
            composer.endComposing()
            textDocumentProxy.insertText("\n")

        case .space:
            keyboardView.hideCandidates()
            composer.endComposing()
            textDocumentProxy.insertText(" ")

        case .shift:
            keyboardView.hideCandidates()
            let now = Date().timeIntervalSince1970
            if now - lastShiftTap < 0.35 {
                capsLock.toggle()
                shiftOn = capsLock
            } else {
                shiftOn.toggle()
                if !shiftOn { capsLock = false }
            }
            lastShiftTap = now
            rebuild()

        case .toggleLanguage:
            keyboardView.hideCandidates()
            composer.endComposing()
            if language == .korean {
                language = .english
                shiftOn = false
                capsLock = false
            } else {
                language = .korean
            }
            rebuild()

        case .toNumbers:
            keyboardView.hideCandidates()
            composer.endComposing()
            language = .numbers
            rebuild()

        case .toSymbols:
            keyboardView.hideCandidates()
            composer.endComposing()
            language = .symbols
            rebuild()

        case .toLetters:
            keyboardView.hideCandidates()
            composer.endComposing()
            language = .korean
            rebuild()

        case .nextInputMode:
            keyboardView.hideCandidates()
            composer.endComposing()
            advanceToNextInputMode()

        case .hanja:
            showHanjaCandidates()
        }
    }

    // MARK: - 한자

    private func showHanjaCandidates() {
        composer.endComposing()
        composingLength = 0

        guard let context = textDocumentProxy.documentContextBeforeInput,
              let lastCharacter = context.last,
              let scalar = lastCharacter.unicodeScalars.first,
              (0xAC00...0xD7A3).contains(scalar.value) else {
            keyboardView.hideCandidates()
            return
        }

        let syllable = String(lastCharacter)
        let candidates = HanjaTable.candidates(for: syllable)
        if candidates.isEmpty {
            keyboardView.hideCandidates()
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        } else {
            keyboardView.showCandidates(candidates)
        }
    }

    private func applyHanja(_ hanja: String) {
        textDocumentProxy.deleteBackward()
        textDocumentProxy.insertText(hanja)
    }
}

// MARK: - HangulComposerDelegate

extension KeyboardViewController: HangulComposerDelegate {

    func composerReplaceComposing(_ text: String) {
        if composingLength > 0 {
            for _ in 0..<composingLength {
                textDocumentProxy.deleteBackward()
            }
        }
        if !text.isEmpty {
            textDocumentProxy.insertText(text)
        }
        composingLength = text.utf16.count
    }

    func composerCommitComposing() {
        composingLength = 0
    }

    func composerDeleteBackward() {
        composingLength = 0
        textDocumentProxy.deleteBackward()
    }
}
