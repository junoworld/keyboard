import Foundation

protocol HangulComposerDelegate: AnyObject {
    /// Replace the text currently shown as "composing" (in-progress syllable).
    func composerReplaceComposing(_ text: String)
    /// The composing text is finished: keep it in the document, stop tracking it.
    func composerCommitComposing()
    /// Nothing is composing: delete one character backwards in the document.
    func composerDeleteBackward()
}

/// 천지인 확장형 한글 오토마타.
/// ㅣ · ㅡ 세 키로 21개 모음 조합, 쌍자음·겹받침·연음(도깨비불) 지원.
final class HangulComposer {

    struct State: Equatable {
        var cho: Int?
        var jung: Int?
        var jong: Int?
        var vowelSequence: String = ""

        var isEmpty: Bool {
            cho == nil && jung == nil && jong == nil && vowelSequence.isEmpty
        }
    }

    static let choseongList = ["ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ",
                               "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]
    static let jungseongList = ["ㅏ", "ㅐ", "ㅑ", "ㅒ", "ㅓ", "ㅔ", "ㅕ", "ㅖ", "ㅗ", "ㅘ", "ㅙ",
                                "ㅚ", "ㅛ", "ㅜ", "ㅝ", "ㅞ", "ㅟ", "ㅠ", "ㅡ", "ㅢ", "ㅣ"]
    static let jongseongList = ["", "ㄱ", "ㄲ", "ㄳ", "ㄴ", "ㄵ", "ㄶ", "ㄷ", "ㄹ", "ㄺ", "ㄻ",
                                "ㄼ", "ㄽ", "ㄾ", "ㄿ", "ㅀ", "ㅁ", "ㅂ", "ㅄ", "ㅅ", "ㅆ", "ㅇ",
                                "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]

    /// key sequence -> jungseong index. i = ㅣ, d = ·, u = ㅡ
    private static let vowelTable: [String: Int] = [
        "i": 20, "u": 18,
        "id": 0, "idd": 2, "di": 4, "ddi": 6,
        "du": 8, "ddu": 12, "ud": 13, "udd": 17,
        "idi": 1, "iddi": 3, "dii": 5, "ddii": 7,
        "duid": 9, "duidi": 10, "dui": 11,
        "uddi": 14, "uddii": 15, "udi": 16, "ui": 19,
        // ㅓ·ㅗ 를 먼저 누른 뒤 · 를 더해도 되도록(ㅕ·ㅛ·ㅖ)
        "did": 6, "didi": 7, "dud": 12
    ]

    /// 아직 모음이 완성되지 않은 조합(예: "dd", "dui")도 받아들인다.
    private static let vowelPrefixes: Set<String> = {
        var prefixes = Set<String>()
        for sequence in vowelTable.keys {
            var prefix = ""
            for character in sequence {
                prefix.append(character)
                prefixes.insert(prefix)
            }
        }
        return prefixes
    }()

    /// choseong index -> jongseong index (쌍자음 ㄸㅃㅉ 은 종성 불가)
    private static let jongFromCho: [Int: Int] = [
        0: 1, 1: 2, 2: 4, 3: 7, 5: 8, 6: 16, 7: 17, 9: 19, 10: 20,
        11: 21, 12: 22, 14: 23, 15: 24, 16: 25, 17: 26, 18: 27
    ]

    /// jongseong index -> choseong index (홑받침)
    private static let choFromJong: [Int: Int] = [
        1: 0, 2: 1, 4: 2, 7: 3, 8: 5, 16: 6, 17: 7, 19: 9, 20: 10,
        21: 11, 22: 12, 23: 14, 24: 15, 25: 16, 26: 17, 27: 18
    ]

    /// 같은 자음을 두 번 눌렀을 때 만들어지는 쌍자음 (ㅋ→ㄲ, ㅌ→ㄸ, ㅍ→ㅃ, ㅎ→ㅆ, ㅊ→ㅉ 포함)
    private static let doubleCho: [Int: Int] = [
        0: 1, 3: 4, 7: 8, 9: 10, 12: 13,
        15: 1, 16: 4, 17: 8, 18: 10, 14: 13
    ]

    /// 겹받침: (기존 종성 * 100 + 새 자음의 종성) -> 겹받침 종성
    private static let compoundJong: [Int: Int] = [
        1 * 100 + 19: 3,    // ㄱ + ㅅ = ㄳ
        4 * 100 + 22: 5,    // ㄴ + ㅈ = ㄵ
        4 * 100 + 27: 6,    // ㄴ + ㅎ = ㄶ
        8 * 100 + 1: 9,     // ㄹ + ㄱ = ㄺ
        8 * 100 + 16: 10,   // ㄹ + ㅁ = ㄻ
        8 * 100 + 17: 11,   // ㄹ + ㅂ = ㄼ
        8 * 100 + 19: 12,   // ㄹ + ㅅ = ㄽ
        8 * 100 + 25: 13,   // ㄹ + ㅌ = ㄾ
        8 * 100 + 26: 14,   // ㄹ + ㅍ = ㄿ
        8 * 100 + 27: 15,   // ㄹ + ㅎ = ㅀ
        17 * 100 + 19: 18   // ㅂ + ㅅ = ㅄ
    ]

    /// 겹받침을 (남는 종성, 다음 음절 초성) 으로 나눈다.
    private static let splitJong: [Int: (Int, Int)] = [
        3: (1, 9),    // ㄳ -> ㄱ / ㅅ
        5: (4, 12),   // ㄵ -> ㄴ / ㅈ
        6: (4, 18),   // ㄶ -> ㄴ / ㅎ
        9: (8, 0),    // ㄺ -> ㄹ / ㄱ
        10: (8, 6),   // ㄻ -> ㄹ / ㅁ
        11: (8, 7),   // ㄼ -> ㄹ / ㅂ
        12: (8, 9),   // ㄽ -> ㄹ / ㅅ
        13: (8, 16),  // ㄾ -> ㄹ / ㅌ
        14: (8, 17),  // ㄿ -> ㄹ / ㅍ
        15: (8, 18),  // ㅀ -> ㄹ / ㅎ
        18: (17, 9)   // ㅄ -> ㅂ / ㅅ
    ]

    weak var delegate: HangulComposerDelegate?

    private var state = State()
    private var history: [State] = []

    // MARK: - Reading

    var currentText: String {
        if let jung = state.jung {
            if let cho = state.cho {
                let code = 0xAC00 + (cho * 21 + jung) * 28 + (state.jong ?? 0)
                if let scalar = UnicodeScalar(UInt32(code)) {
                    return String(Character(scalar))
                }
                return ""
            }
            return HangulComposer.jungseongList[jung]
        }
        // 아직 완성되지 않은 모음(예: ·, ··)은 ㆍ 로 보여 준다.
        let pendingDots = String(repeating: "\u{318D}", count: state.vowelSequence.filter { $0 == "d" }.count)
        if let cho = state.cho {
            return HangulComposer.choseongList[cho] + pendingDots
        }
        return pendingDots
    }

    var hasComposing: Bool { !state.isEmpty }

    // MARK: - Input

    func inputConsonant(_ cho: Int) {
        // 1) 종성이 있는 상태에서 자음이 오면 겹받침을 시도한다.
        if let jong = state.jong {
            if let jongIndex = HangulComposer.jongFromCho[cho],
               let compound = HangulComposer.compoundJong[jong * 100 + jongIndex] {
                var next = state
                next.jong = compound
                apply(next)
                return
            }
            startNewSyllable(withCho: cho)
            return
        }

        // 2) 중성이 있는 상태에서 자음이 오면 종성이 된다.
        if state.jung != nil {
            if state.cho == nil {
                // 홀로 있던 모음 자모 뒤: 자모를 확정하고 새 음절을 시작한다.
                startNewSyllable(withCho: cho)
                return
            }
            if let jongIndex = HangulComposer.jongFromCho[cho] {
                var next = state
                next.jong = jongIndex
                apply(next)
            } else {
                startNewSyllable(withCho: cho)
            }
            return
        }

        // 3) 초성이 있는 상태에서 같은 자음이 또 오면 쌍자음이 된다.
        if let currentCho = state.cho {
            if currentCho == cho, let doubled = HangulComposer.doubleCho[cho], doubled != currentCho {
                var next = state
                next.cho = doubled
                apply(next)
                return
            }
            startNewSyllable(withCho: cho)
            return
        }

        // 4) 비어 있는 상태(또는 홀로 눌린 ·): 새 음절 시작.
        var next = State()
        next.cho = cho
        state = next
        history.removeAll()
        render()
    }

    func inputVowel(_ key: String) {
        // 종성이 있으면 다음 음절 초성으로 넘긴다 (연음/도깨비불).
        if let jong = state.jong {
            var newCho: Int = 11
            var remaining: Int? = nil
            if let split = HangulComposer.splitJong[jong] {
                remaining = split.0
                newCho = split.1
            } else if let single = HangulComposer.choFromJong[jong] {
                newCho = single
            }
            var reduced = state
            reduced.jong = remaining
            state = reduced
            history.removeAll()
            render()
            delegate?.composerCommitComposing()

            var next = State()
            next.cho = newCho
            state = next
            beginVowel(key)
            return
        }

        // 이미 중성이 있으면 모음을 확장한다.
        if state.jung != nil || !state.vowelSequence.isEmpty {
            let sequence = state.vowelSequence + key
            if let medial = HangulComposer.vowelTable[sequence] {
                var next = state
                next.vowelSequence = sequence
                next.jung = medial
                apply(next)
                return
            }
            if HangulComposer.vowelPrefixes.contains(sequence) {
                var next = state
                next.vowelSequence = sequence
                next.jung = nil
                apply(next)
            }
            return
        }

        beginVowel(key)
    }

    func backspace() {
        if let previous = history.popLast() {
            state = previous
            render()
            return
        }
        if state.isEmpty {
            delegate?.composerDeleteBackward()
            return
        }
        state = State()
        render()
    }

    func endComposing() {
        guard !state.isEmpty else { return }
        delegate?.composerCommitComposing()
        state = State()
        history.removeAll()
    }

    func reset() {
        state = State()
        history.removeAll()
    }

    // MARK: - Internals

    private func beginVowel(_ key: String) {
        var next = state
        history.append(state)
        next.vowelSequence = key
        if let medial = HangulComposer.vowelTable[key] {
            next.jung = medial
        }
        state = next
        render()
    }

    private func apply(_ newState: State) {
        history.append(state)
        state = newState
        render()
    }

    private func startNewSyllable(withCho cho: Int) {
        delegate?.composerCommitComposing()
        var next = State()
        next.cho = cho
        state = next
        history.removeAll()
        render()
    }

    private func render() {
        delegate?.composerReplaceComposing(currentText)
    }
}
