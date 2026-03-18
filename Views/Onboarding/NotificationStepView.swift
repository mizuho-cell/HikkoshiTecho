import SwiftUI

struct NotificationStepView: View {
    @Binding var notificationEnabled: Bool
    var onRequestPermission: () async -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("通知設定")
                .font(.title2.bold())
            Text("期限の3日前・1日前・当日にリマインドします。許可しなくても先へ進めます。")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Toggle("リマインダー通知を有効にする", isOn: $notificationEnabled)

            if notificationEnabled {
                Button("通知許可をリクエスト") {
                    Task { await onRequestPermission() }
                }
                .buttonStyle(.borderedProminent)
                .tint(.appSecondary)
            }

            Spacer()
        }
        .padding()
    }
}

