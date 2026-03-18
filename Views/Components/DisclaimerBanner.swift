import SwiftUI

struct DisclaimerBanner: View {
    var onClose: (() -> Void)?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("このアプリについて")
                    .font(.title2.bold())
                Text(
                    "ひっこし手帖は引っ越し手続きを整理する支援ツールです。\n実際の申請・届出は各公式サイトまたは窓口で行ってください。"
                )
                .font(.body)

                Spacer()

                if let onClose {
                    Button("わかりました", action: onClose)
                        .buttonStyle(.borderedProminent)
                        .tint(.appPrimary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(24)
        }
    }
}

