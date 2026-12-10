import SwiftUI

struct ContentView: View {

    private struct Step: Identifiable {
        let id: Int
        let number: String
        let text: String
    }

    @State private var sampleText: String = ""

    private let steps: [Step] = [
        Step(id: 0, number: "1", text: "이 앱을 설치한 뒤 홈 화면의 '화이트 천지인'을 한 번 열어 주세요."),
        Step(id: 1, number: "2", text: "설정 > 일반 > 키보드 > 키보드 > 새로운 키보드 추가 > '화이트 천지인' 선택"),
        Step(id: 2, number: "3", text: "키보드 목록에서 '화이트 천지인'을 누르고 '키보드 전체 접근 허용'은 켜지 않아도 됩니다."),
        Step(id: 3, number: "4", text: "메모·메시지 등에서 지구본(🌐)을 길게 눌러 '화이트 천지인'으로 전환하세요."),
        Step(id: 4, number: "5", text: "한/영 키로 한글↔영문을 바꾸고, 한/영을 길게 누르면 다음 키보드로 넘어갑니다.")
    ]

    private let softGray = Color(red: 0.95, green: 0.95, blue: 0.97)
    private let borderGray = Color(red: 0.90, green: 0.90, blue: 0.92)
    private let darkText = Color(red: 0.11, green: 0.11, blue: 0.12)
    private let mutedText = Color(red: 0.55, green: 0.55, blue: 0.58)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("화이트 천지인 키보드")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(darkText)
                    Text("천지인 확장형 한글 + 영문 쿼티 + 숫자·기호")
                        .font(.system(size: 15))
                        .foregroundColor(mutedText)
                }
                .padding(.top, 12)

                VStack(alignment: .leading, spacing: 12) {
                    Text("설치·설정 방법")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(darkText)
                    ForEach(steps) { step in
                        HStack(alignment: .top, spacing: 10) {
                            Text(step.number)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(darkText)
                                .frame(width: 22, height: 22)
                                .background(softGray)
                                .clipShape(Circle())
                            Text(step.text)
                                .font(.system(size: 14))
                                .foregroundColor(darkText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("여기서 바로 시험해 보기")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(darkText)
                    TextField("키보드를 바꾼 뒤 여기에 입력해 보세요", text: $sampleText)
                        .padding(10)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(borderGray, lineWidth: 1)
                        )
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(softGray)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text("자판 요약: ㅣ·ㅡ 세 키로 21개 모음 조합, ㅋㅌㅍㅎㅊ 두 번(또는 길게)으로 쌍자음, 숫자 힌트는 길게 눌러 바로 입력.")
                    .font(.system(size: 12))
                    .foregroundColor(mutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(softGray.edgesIgnoringSafeArea(.all))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
