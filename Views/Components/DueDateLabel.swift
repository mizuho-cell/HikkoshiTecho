import SwiftUI

struct DueDateLabel: View {
    let dueDate: Date?
    let status: MoveTask.TaskStatus

    var body: some View {
        if let dueDate {
            Text("\(duePrefix(date: dueDate)) \(dueDate.shortJapaneseDate)")
                .font(.caption)
                .foregroundStyle(color(for: dueDate))
        } else {
            Text("期限未設定")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func duePrefix(date: Date) -> String {
        if status == .completed { return "完了日" }
        return "期限"
    }

    private func color(for date: Date) -> Color {
        if status == .completed { return .green }
        if status == .skipped { return .secondary }
        if date < Date() { return .red }
        if Calendar.current.isDate(date, inSameDayAs: Date()) { return .orange }
        return .secondary
    }
}

