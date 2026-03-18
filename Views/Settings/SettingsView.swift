import SwiftData
import SwiftUI

struct SettingsView: View {
    let profile: UserProfile

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appState: AppState
    @Query private var tasks: [MoveTask]

    @State private var moveDate: Date = .now
    @State private var householdType: UserProfile.HouseholdType = .single
    @State private var notificationEnabled = false
    @State private var showRegenerateConfirm = false
    @State private var showResetConfirm = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("基本設定") {
                    DatePicker("引っ越し予定日", selection: $moveDate, displayedComponents: .date)
                    Picker("世帯構成", selection: $householdType) {
                        ForEach(UserProfile.HouseholdType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    Toggle("通知を有効にする", isOn: $notificationEnabled)
                }

                Section("このアプリについて") {
                    Button("説明を表示") {
                        appState.reopenDisclaimer()
                    }
                    HStack {
                        Text("バージョン")
                        Spacer()
                        Text(versionText)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("プライバシー") {
                    Link("サポートページ", destination: URL(string: "https://mizuho-cell.github.io/HikkoshiTecho/support.html")!)
                    Link("プライバシーポリシー", destination: URL(string: "https://mizuho-cell.github.io/HikkoshiTecho/privacy.html")!)
                }

                Section {
                    Button("データを全て削除", role: .destructive) {
                        showResetConfirm = true
                    }
                }
            }
            .navigationTitle("設定")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        if householdType != profile.householdType {
                            showRegenerateConfirm = true
                        } else {
                            saveChanges(regenerate: false)
                        }
                    }
                }
            }
            .confirmationDialog(
                "世帯構成を変更するとタスクを再生成します",
                isPresented: $showRegenerateConfirm,
                titleVisibility: .visible
            ) {
                Button("完了タスクを保持して再生成する") {
                    saveChanges(regenerate: true)
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("完了済みタスクは同じIDがあるものだけ保持します。")
            }
            .alert("データを全削除しますか？", isPresented: $showResetConfirm) {
                Button("削除", role: .destructive) {
                    resetAllData()
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("この操作は取り消せません。")
            }
            .alert("エラー", isPresented: errorBinding) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "不明なエラー")
            }
        }
        .onAppear {
            moveDate = profile.moveDate
            householdType = profile.householdType
            notificationEnabled = profile.notificationEnabled
        }
    }

    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "-"
        return "\(version) (\(build))"
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if $0 == false { errorMessage = nil } }
        )
    }

    private func saveChanges(regenerate: Bool) {
        profile.moveDate = moveDate
        profile.notificationEnabled = notificationEnabled
        profile.householdType = householdType

        var notificationTasks = tasks

        if regenerate {
            let completedMap = Dictionary(uniqueKeysWithValues: tasks.map { task in
                (task.id, (task.status, task.completedAt, task.notes, task.checkedDocuments))
            })

            tasks.forEach { modelContext.delete($0) }
            let generated = TaskGenerator.generate(for: profile)
            for task in generated {
                if let old = completedMap[task.id] {
                    task.status = old.0
                    task.completedAt = old.1
                    task.notes = old.2
                    task.checkedDocuments = old.3
                }
                modelContext.insert(task)
            }
            notificationTasks = generated
        } else {
            TaskGenerator.recalculateDueDates(tasks: tasks, newMoveDate: moveDate)
        }

        if notificationEnabled {
            NotificationService.rescheduleAll(tasks: notificationTasks)
        } else {
            NotificationService.cancelAll()
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func resetAllData() {
        tasks.forEach { modelContext.delete($0) }
        modelContext.delete(profile)
        NotificationService.cancelAll()
        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
