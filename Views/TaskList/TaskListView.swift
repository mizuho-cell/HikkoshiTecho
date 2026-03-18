import SwiftData
import SwiftUI

struct TaskListView: View {
    let category: TaskCategory

    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [MoveTask]

    var body: some View {
        List {
            ForEach(filteredTasks) { task in
                NavigationLink(destination: TaskDetailView(task: task)) {
                    TaskRowView(task: task)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button("完了") {
                        markCompleted(task)
                    }
                    .tint(.green)
                }
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    Button("スキップ") {
                        markSkipped(task)
                    }
                    .tint(.orange)
                }
            }
        }
        .navigationTitle(category.rawValue)
    }

    private var filteredTasks: [MoveTask] {
        tasks
            .filter { $0.category == category }
            .sorted { lhs, rhs in
                if lhs.status.sortOrder != rhs.status.sortOrder {
                    return lhs.status.sortOrder < rhs.status.sortOrder
                }
                return (lhs.absoluteDueDate ?? .distantFuture) < (rhs.absoluteDueDate ?? .distantFuture)
            }
    }

    private func markCompleted(_ task: MoveTask) {
        task.status = .completed
        task.completedAt = Date()
        AnalyticsService.track(.taskCompleted, params: ["task_id": task.id])
        try? modelContext.save()
    }

    private func markSkipped(_ task: MoveTask) {
        task.status = .skipped
        task.completedAt = nil
        AnalyticsService.track(.taskSkipped, params: ["task_id": task.id])
        try? modelContext.save()
    }
}

