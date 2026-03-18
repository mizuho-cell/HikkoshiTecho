import SwiftData
import SwiftUI

struct TaskDetailView: View {
    let task: MoveTask

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appState: AppState
    @State private var offerSlot: OfferSlot?

    var body: some View {
        Form {
            Section("タスク情報") {
                VStack(alignment: .leading, spacing: 8) {
                    CategoryBadge(category: task.category)
                    Text(task.title)
                        .font(.title3.bold())
                    Text(task.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Text("所要目安")
                        Spacer()
                        Text("\(task.estimatedMinutes)分")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("期限")
                        Spacer()
                        DueDateLabel(dueDate: task.absoluteDueDate, status: task.status)
                    }
                }

                Button(nextStatusTitle) {
                    advanceStatus()
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.appPrimary)

                VStack(alignment: .leading, spacing: 6) {
                    Text("メモ")
                        .font(.subheadline.weight(.semibold))
                    TextEditor(text: notesBinding)
                        .frame(minHeight: 100)
                }
            }

            if task.requiredDocuments.isEmpty == false {
                Section("必要書類") {
                    RequiredDocsView(
                        requiredDocuments: task.requiredDocuments,
                        checkedDocuments: checkedDocsBinding
                    )
                }
            }

            if task.officialLinks.isEmpty == false {
                Section("公式リンク") {
                    OfficialLinkSection(links: task.officialLinks, isOnline: appState.isOnline)
                }
            }

            if task.hasOfferSlot, let offerSlot {
                Section("提携枠") {
                    OfferSlotSection(slot: offerSlot, isOnline: appState.isOnline)
                }
            }
        }
        .navigationTitle("タスク詳細")
        .onAppear {
            if task.hasOfferSlot {
                offerSlot = OfferProvider.loadOffers()
            }
        }
        .onDisappear {
            try? modelContext.save()
        }
    }

    private var notesBinding: Binding<String> {
        Binding(
            get: { task.notes },
            set: { task.notes = $0 }
        )
    }

    private var checkedDocsBinding: Binding<[String]> {
        Binding(
            get: { task.checkedDocuments },
            set: { task.checkedDocuments = $0 }
        )
    }

    private var nextStatusTitle: String {
        switch task.status {
        case .notStarted:
            return "進行中にする"
        case .inProgress:
            return "完了にする"
        case .completed:
            return "未着手に戻す"
        case .skipped:
            return "未着手に戻す"
        }
    }

    private func advanceStatus() {
        switch task.status {
        case .notStarted:
            task.status = .inProgress
            task.completedAt = nil
        case .inProgress:
            task.status = .completed
            task.completedAt = Date()
            AnalyticsService.track(.taskCompleted, params: ["task_id": task.id])
        case .completed, .skipped:
            task.status = .notStarted
            task.completedAt = nil
        }
        try? modelContext.save()
    }
}

