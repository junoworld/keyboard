# 화이트 천지인 키보드 (White Cheonjiin Keyboard)

iOS 커스텀 키보드 — **흰색 테마**의 **천지인 확장형 한글 자판** + **영문 쿼티** + **숫자·기호** 자판.
호스트 앱(`WhiteCheonjiinApp`)과 키보드 확장(`WhiteCheonjiinKeyboard`)으로 구성되어 있고,
GitHub Actions(`macos-latest`)에서 **미서명 `.ipa`** 를 빌드합니다.

## 자판

### 한글 (천지인 확장형, 8열 그리드)

| 행 | 키 |
| --- | --- |
| 1 | `ㅣ`(1) · `·`(2) · `ㅡ`(3) · `⌫` |
| 2 | `ㄱ`(4) `ㅋ`(ㄲ) `ㄴ`(5) `ㄹ` `ㄷ`(6) `ㅌ`(ㄸ) `⏎` |
| 3 | `ㅂ`(7) `ㅍ`(ㅃ) `ㅅ`(8) `ㅎ`(ㅆ) `ㅈ`(9) `ㅊ`(ㅉ) `.,` `?!` |
| 4 | `!#1` `한/영` `ㅇ`(0) `ㅁ` `스페이스` `한자` |

- 모음 21자: `ㅣ`·`·`·`ㅡ` 조합으로 `ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ`
- 쌍자음: `ㅋㅌㅍㅎㅊ` 두 번 누르기 또는 길게 누르기 → `ㄲㄸㅃㅆㅉ` (일반 `ㄱㄷㅂㅅㅈ` 두 번도 동작)
- 겹받침 `ㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ`, 연음(도깨비불), 자모 단위 백스페이스
- 숫자 힌트 `1~0` 길게 누르기 → 숫자 바로 입력
- `.,` `?!` 는 연달아 누르면 다음 기호로 순환
- `한자` — 자주 쓰는 음절의 한자 후보 바 표시

### 영문 (일반 쿼티)

`qwertyuiop` / `asdfghjkl` / `⇧ zxcvbnm ⌫` / `!#1` `한/영` `스페이스` `⏎`
(쉬프트 두 번 → Caps Lock)

### 숫자·기호

`1~0`, `- / : ; ( ) ₩ & @ %`, `#+=` 특수기호 페이지, `ABC` 복귀.

### 전환

- `한/영` — 한글↔영문 토글
- `한/영` 길게 누르기 — 다음 입력 모드(다른 키보드)로 전환 (`advanceToNextInputMode`)

## 빌드

CI가 `.github/workflows/build-ipa.yml` 에서 다음을 수행합니다.

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project WhiteCheonjiin.xcodeproj -scheme WhiteCheonjiinApp \
  -configuration Release -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
```

산출물: `WhiteCheonjiinKeyboard.ipa` (Payload/WhiteCheonjiinApp.app + PlugIns/WhiteCheonjiinKeyboard.appex)

## 설치 (Sideloadly / AltStore)

1. `.ipa` 를 PC로 내려받습니다.
2. **Sideloadly**: iPhone을 연결하고 `.ipa` 를 끌어다 놓고 본인 Apple ID로 서명 → 설치.
   **AltStore**: `My Apps` → `+` → `.ipa` 선택 → 설치.
3. 아이폰 **설정 > 일반 > 키보드 > 키보드 > 새로운 키보드 추가 > 화이트 천지인**.
4. 키보드에서 지구본(🌐)을 길게 눌러 전환.
5. 무료 Apple ID 서명은 7일마다 재설치가 필요합니다(AltStore는 자동 갱신).
