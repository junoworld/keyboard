import UIKit

/// Everything a single key can do. The view controller interprets these.
enum KeyCommand {
    case noop
    /// Input a choseong (초성) consonant by index into HangulComposer.choseongList.
    case consonant(Int)
    case vertical      // ㅣ
    case dot           // ·
    case horizontal    // ㅡ
    /// Insert literal text (numbers, punctuation, latin letters).
    case insert(String)
    /// Two-or-more-way cycling key such as `.,` and `?!`.
    case cycle(id: String, symbols: [String])
    case backspace
    case newline
    case space
    case shift
    case toggleLanguage
    case toNumbers
    case toLetters
    case toSymbols
    case nextInputMode
    case hanja
}

struct KeySpec {
    let units: CGFloat
    let label: String
    let hint: String?
    let symbol: String?
    let command: KeyCommand
    let longPress: KeyCommand?
    let fontSize: CGFloat
    let fontWeight: UIFont.Weight
    let iconPointSize: CGFloat
    let accessibilityLabel: String
    let spacer: Bool

    init(units: CGFloat,
         label: String = "",
         hint: String? = nil,
         symbol: String? = nil,
         command: KeyCommand = .noop,
         longPress: KeyCommand? = nil,
         fontSize: CGFloat = 22,
         fontWeight: UIFont.Weight = .regular,
         iconPointSize: CGFloat = 20,
         accessibilityLabel: String = "",
         spacer: Bool = false) {
        self.units = units
        self.label = label
        self.hint = hint
        self.symbol = symbol
        self.command = command
        self.longPress = longPress
        self.fontSize = fontSize
        self.fontWeight = fontWeight
        self.iconPointSize = iconPointSize
        self.accessibilityLabel = accessibilityLabel
        self.spacer = spacer
    }
}
