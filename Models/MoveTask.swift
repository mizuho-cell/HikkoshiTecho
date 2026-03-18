import Foundation
import SwiftData

@Model
final class MoveTask {
    @Attribute(.unique) var id: String
    var category: TaskCategory
    var title: String
    var subtitle: String
    var dueOffsetDays: Int
    var absoluteDueDate: Date?
    var estimatedMinutes: Int
    var requiredDocuments: [String]
    var checkedDocuments: [String]
    var officialLinks: [OfficialLink]
    var status: TaskStatus
    var notes: String
    var hasOfferSlot: Bool
    var isConditional: Bool
    var completedAt: Date?

    init(
        id: String,
        category: TaskCategory,
        title: String,
        subtitle: String,
        dueOffsetDays: Int,
        absoluteDueDate: Date?,
        estimatedMinutes: Int,
        requiredDocuments: [String],
        checkedDocuments: [String] = [],
        officialLinks: [OfficialLink],
        status: TaskStatus = .notStarted,
        notes: String = "",
        hasOfferSlot: Bool = false,
        isConditional: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.subtitle = subtitle
        self.dueOffsetDays = dueOffsetDays
        self.absoluteDueDate = absoluteDueDate
        self.estimatedMinutes = estimatedMinutes
        self.requiredDocuments = requiredDocuments
        self.checkedDocuments = checkedDocuments
        self.officialLinks = officialLinks
        self.status = status
        self.notes = notes
        self.hasOfferSlot = hasOfferSlot
        self.isConditional = isConditional
        self.completedAt = completedAt
    }

    enum TaskStatus: String, Codable, CaseIterable {
        case notStarted = "未着手"
        case inProgress = "進行中"
        case completed = "完了"
        case skipped = "スキップ"

        var sortOrder: Int {
            switch self {
            case .notStarted:
                return 0
            case .inProgress:
                return 1
            case .completed:
                return 2
            case .skipped:
                return 3
            }
        }
    }
}

struct OfficialLink: Codable, Identifiable, Hashable {
    let id: String
    let label: String
    let url: URL
    let isGovernment: Bool
}

