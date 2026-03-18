import SwiftUI

struct TaskRowView: View {
    let task: MoveTask

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: statusIcon)
                .foregroundStyle(statusColor)
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body.weight(.medium))
                DueDateLabel(dueDate: task.absoluteDueDate, status: task.status)
            }
            Spacer()
            Text(task.status.rawValue)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.15))
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
    }

    private var statusIcon: String {
        switch task.status {
        case .notStarted:
            return "circle"
        case .inProgress:
            return "clock"
        case .completed:
            return "checkmark.circle.fill"
        case .skipped:
            return "slash.circle"
        }
    }

    private var statusColor: Color {
        switch task.status {
        case .notStarted:
            return .secondary
        case .inProgress:
            return .orange
        case .completed:
            return .green
        case .skipped:
            return .gray
        }
    }
}

