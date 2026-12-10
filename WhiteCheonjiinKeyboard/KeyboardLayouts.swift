import UIKit

enum KeyboardLayouts {

    // MARK: - Helpers

    private static func character(_ units: CGFloat,
                                  _ label: String,
                                  _ command: KeyCommand,
                                  hint: String? = nil,
                                  longPress: KeyCommand? = nil,
                                  fontSize: CGFloat = 22) -> KeySpec {
        KeySpec(units: units, label: label, hint: hint, command: command,
                longPress: longPress, fontSize: fontSize)
    }

    private static func function(_ units: CGFloat,
                                 _ label: String,
                                 _ command: KeyCommand,
                                 hint: String? = nil,
                                 longPress: KeyCommand? = nil,
                                 fontSize: CGFloat = 14) -> KeySpec {
        KeySpec(units: units, label: label, hint: hint, command: command,
                longPress: longPress, fontSize: fontSize)
    }

    private static func icon(_ units: CGFloat,
                             _ symbol: String,
                             _ command: KeyCommand,
                             label: String,
                             pointSize: CGFloat = 20) -> KeySpec {
        KeySpec(units: units, symbol: symbol, command: command,
                iconPointSize: pointSize, accessibilityLabel: label)
    }

    private static func spacer(_ units: CGFloat) -> KeySpec {
        KeySpec(units: units, spacer: true)
    }

    // MARK: - 한글 천지인

    static func korean(showsGlobe: Bool) -> [[KeySpec]] {
        let row1: [KeySpec] = [
            character(2, "ㅣ", .vertical, hint: "1", longPress: .insert("1"), fontSize: 26),
            character(2, "·", .dot, hint: "2", longPress: .insert("2"), fontSize: 30),
            character(2, "ㅡ", .horizontal, hint: "3", longPress: .insert("3"), fontSize: 24),
            icon(2, "delete.left", .backspace, label: "지우기")
        ]

        let row2: [KeySpec] = [
            character(1, "ㄱ", .consonant(0), hint: "4", longPress: .insert("4")),
            character(1, "ㅋ", .consonant(15), hint: "ㄲ", longPress: .consonant(1)),
            character(1, "ㄴ", .consonant(2), hint: "5", longPress: .insert("5")),
            character(1, "ㄹ", .consonant(5)),
            character(1, "ㄷ", .consonant(3), hint: "6", longPress: .insert("6")),
            character(1, "ㅌ", .consonant(16), hint: "ㄸ", longPress: .consonant(4)),
            icon(2, "return", .newline, label: "줄바꿈")
        ]

        let row3: [KeySpec] = [
            character(1, "ㅂ", .consonant(7), hint: "7", longPress: .insert("7")),
            character(1, "ㅍ", .consonant(17), hint: "ㅃ", longPress: .consonant(8)),
            character(1, "ㅅ", .consonant(9), hint: "8", longPress: .insert("8")),
            character(1, "ㅎ", .consonant(18), hint: "ㅆ", longPress: .consonant(10)),
            character(1, "ㅈ", .consonant(12), hint: "9", longPress: .insert("9")),
            character(1, "ㅊ", .consonant(14), hint: "ㅉ", longPress: .consonant(13)),
            character(1, ".,", .cycle(id: "comma-period", symbols: [",", "."]), fontSize: 20),
            character(1, "?!", .cycle(id: "question-bang", symbols: ["?", "!"]), fontSize: 20)
        ]

        let row4: [KeySpec] = [
            function(1, "!#1", .toNumbers, fontSize: 15),
            function(1, "한/영", .toggleLanguage,
                     hint: showsGlobe ? "🌐" : nil,
                     longPress: .nextInputMode,
                     fontSize: 13),
            character(1, "ㅇ", .consonant(11), hint: "0", longPress: .insert("0")),
            character(1, "ㅁ", .consonant(6)),
            function(2, "", .space, fontSize: 13),
            function(2, "한자", .hanja, fontSize: 16)
        ]

        // 스페이스 키 라벨
        var bottom = row4
        bottom[4] = KeySpec(units: 2, label: "스페이스", command: .space, fontSize: 12)

        return [row1, row2, row3, bottom]
    }

    // MARK: - 영문 쿼티

    static func english(shift: Bool, caps: Bool, showsGlobe: Bool) -> [[KeySpec]] {
        let upper = shift || caps

        func letters(_ chars: String, fontSize: CGFloat = 22) -> [KeySpec] {
            return chars.map { character in
                let lower = String(character)
                let label = upper ? lower.uppercased() : lower
                return KeySpec(units: 1, label: label, command: .insert(label), fontSize: fontSize)
            }
        }

        let row1 = letters("qwertyuiop")
        let row2: [KeySpec] = [spacer(0.5)] + letters("asdfghjkl") + [spacer(0.5)]
        let shiftSymbol = upper ? "shift.fill" : "shift"
        let row3: [KeySpec] = [
            icon(1.5, shiftSymbol, .shift, label: "쉬프트")
        ] + letters("zxcvbnm") + [
            icon(1.5, "delete.left", .backspace, label: "지우기")
        ]
        let row4: [KeySpec] = [
            function(1.5, "!#1", .toNumbers, fontSize: 15),
            function(1.5, "한/영", .toggleLanguage,
                     hint: showsGlobe ? "🌐" : nil,
                     longPress: .nextInputMode,
                     fontSize: 13),
            KeySpec(units: 5, label: "스페이스", command: .space, fontSize: 12),
            icon(2, "return", .newline, label: "줄바꿈")
        ]
        return [row1, row2, row3, row4]
    }

    // MARK: - 숫자·기호

    private static func numberBottomRow(showsGlobe: Bool) -> [KeySpec] {
        return [
            function(2, "ABC", .toLetters, fontSize: 15),
            function(1.5, "한/영", .toggleLanguage,
                     hint: showsGlobe ? "🌐" : nil,
                     longPress: .nextInputMode,
                     fontSize: 13),
            KeySpec(units: 4.5, label: "스페이스", command: .space, fontSize: 12),
            icon(2, "return", .newline, label: "줄바꿈")
        ]
    }

    static func numbers(showsGlobe: Bool) -> [[KeySpec]] {
        let digits = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"].map {
            character(1, $0, .insert($0), fontSize: 20)
        }
        let symbols = ["-", "/", ":", ";", "(", ")", "₩", "&", "@", "%"].map {
            character(1, $0, .insert($0), fontSize: 18)
        }
        let row3: [KeySpec] = [
            function(2, "#+=", .toSymbols, fontSize: 15),
            character(1, ".", .insert("."), fontSize: 18),
            character(1, ",", .insert(","), fontSize: 18),
            character(1, "?", .insert("?"), fontSize: 18),
            character(1, "!", .insert("!"), fontSize: 18),
            character(1, "'", .insert("'"), fontSize: 18),
            character(1, "\"", .insert("\""), fontSize: 18),
            icon(2, "delete.left", .backspace, label: "지우기")
        ]
        return [digits, symbols, row3, numberBottomRow(showsGlobe: showsGlobe)]
    }

    static func symbols(showsGlobe: Bool) -> [[KeySpec]] {
        let row1 = ["[", "]", "{", "}", "#", "%", "^", "*", "+", "="].map {
            character(1, $0, .insert($0), fontSize: 18)
        }
        let row2 = ["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"].map {
            character(1, $0, .insert($0), fontSize: 18)
        }
        let row3: [KeySpec] = [
            function(2, "123", .toNumbers, fontSize: 15),
            character(1, ".", .insert("."), fontSize: 18),
            character(1, ",", .insert(","), fontSize: 18),
            character(1, "…", .insert("…"), fontSize: 18),
            character(1, "·", .insert("·"), fontSize: 18),
            character(1, "°", .insert("°"), fontSize: 18),
            character(1, "¿", .insert("¿"), fontSize: 18),
            icon(2, "delete.left", .backspace, label: "지우기")
        ]
        return [row1, row2, row3, numberBottomRow(showsGlobe: showsGlobe)]
    }
}
