import SwiftUI

struct AddressStepView: View {
    @Binding var fromPrefecture: String
    @Binding var toPrefecture: String
    @Binding var isSameMunicipality: Bool

    private let prefectures = [
        "北海道", "青森県", "岩手県", "宮城県", "秋田県", "山形県", "福島県",
        "茨城県", "栃木県", "群馬県", "埼玉県", "千葉県", "東京都", "神奈川県",
        "新潟県", "富山県", "石川県", "福井県", "山梨県", "長野県",
        "岐阜県", "静岡県", "愛知県", "三重県",
        "滋賀県", "京都府", "大阪府", "兵庫県", "奈良県", "和歌山県",
        "鳥取県", "島根県", "岡山県", "広島県", "山口県",
        "徳島県", "香川県", "愛媛県", "高知県",
        "福岡県", "佐賀県", "長崎県", "熊本県", "大分県", "宮崎県", "鹿児島県", "沖縄県"
    ]

    var body: some View {
        Form {
            Section("旧住所") {
                Picker("都道府県", selection: $fromPrefecture) {
                    ForEach(prefectures, id: \.self) { pref in
                        Text(pref).tag(pref)
                    }
                }
            }
            Section("新住所") {
                Picker("都道府県", selection: $toPrefecture) {
                    ForEach(prefectures, id: \.self) { pref in
                        Text(pref).tag(pref)
                    }
                }
            }

            if fromPrefecture == toPrefecture {
                Section("確認") {
                    Toggle("同じ市区町村内の引っ越しですか？", isOn: $isSameMunicipality)
                    Text("同じ市区町村の場合は「転居届」、異なる場合は「転出届/転入届」が必要です。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

