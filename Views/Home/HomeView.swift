import SwiftData
import SwiftUI

struct HomeView: View {
    let profile: UserProfile

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appState: AppState
    @Query private var tasks: [MoveTask]

    @State private var showMoveDateSheet = false
    @State private var showSettings = false
    @State private var tempMoveDate = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack(spacing: 20) {
                        ProgressRingView(progress: completionRate)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("進捗")
                                .font(.headline)
                            Text(moveCountdownText)
                                .font(.title3.bold())
                            if appState.isOnline == false {
                                Label("オフライン", systemImage: "wifi.slash")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if nextTasks.isEmpty == false {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("次にやること")
                                .font(.headline)
                            ForEach(nextTasks) { task in
                                NavigationLink(destination: TaskDetailView(task: task)) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(task.title)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            DueDateLabel(dueDate: task.absoluteDueDate, status: task.status)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding()
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("カテゴリ")
                            .font(.headline)
                        ForEach(TaskCategory.allCases.sorted(by: { $0.sortOrder < $1.sortOrder }), id: \.id) { category in
                            NavigationLink(destination: TaskListView(category: category)) {
                                HStack(spacing: 12) {
                                    Image(systemName: category.iconName)
                                        .foregroundStyle(Color.appSecondary)
                                        .frame(width: 22)
                                    Text(category.rawValue)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    let summary = summary(for: category)
                                    Text("\(summary.completed)/\(summary.total)")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                                .padding()
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("ひっこし手帖")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        tempMoveDate = profile.moveDate
                        showMoveDateSheet = true
                    } label: {
                        Image(systemName: "calendar")
                    }
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showMoveDateSheet) {
                NavigationStack {
                    VStack {
                        DatePicker("引っ越し予定日", selection: $tempMoveDate, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .padding()
                        Spacer()
                    }
                    .navigationTitle("日付変更")
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("キャンセル") { showMoveDateSheet = false }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("保存") {
                                profile.moveDate = tempMoveDate
                                TaskGenerator.recalculateDueDates(tasks: tasks, newMoveDate: tempMoveDate)
                                if profile.notificationEnabled {
                                    NotificationService.rescheduleAll(tasks: tasks)
                                }
                                AnalyticsService.track(
                                    .moveDateChanged,
                                    params: ["new_move_date": tempMoveDate.shortJapaneseDate]
                                )
                                try? modelContext.save()
                                showMoveDateSheet = false
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(profile: profile)
                    .environmentObject(appState)
            }
        }
    }

    private var completionRate: Double {
        guard tasks.isEmpty == false else { return 0 }
        let doneCount = tasks.filter { $0.status == .completed }.count
        return Double(doneCount) / Double(tasks.count)
    }

    private var moveCountdownText: String {
        let diff = Calendar.current.dateComponents([.day], from: Date().startOfDay, to: profile.moveDate.startOfDay).day ?? 0
        if diff >= 0 {
            return "引っ越しまであと\(diff)日"
        }
        return "引っ越し日を\(abs(diff))日経過"
    }

    private var nextTasks: [MoveTask] {
        tasks
            .filter { $0.status == .notStarted || $0.status == .inProgress }
            .sorted { ($0.absoluteDueDate ?? .distantFuture) < ($1.absoluteDueDate ?? .distantFuture) }
            .prefix(3)
            .map { $0 }
    }

    private func summary(for category: TaskCategory) -> (completed: Int, total: Int) {
        let target = tasks.filter { $0.category == category }
        let completed = target.filter { $0.status == .completed }.count
        return (completed, target.count)
    }
}

