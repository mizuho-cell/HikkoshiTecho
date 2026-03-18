import Foundation

struct TaskGenerator {
    static func generate(for profile: UserProfile) -> [MoveTask] {
        let templates = loadTemplates()
        return templates
            .filter { shouldInclude($0, for: profile) }
            .map { template in
                MoveTask(
                    id: template.id,
                    category: template.category,
                    title: template.title,
                    subtitle: template.subtitle,
                    dueOffsetDays: template.dueOffsetDays,
                    absoluteDueDate: profile.moveDate.adding(days: template.dueOffsetDays),
                    estimatedMinutes: template.estimatedMinutes,
                    requiredDocuments: template.requiredDocuments,
                    officialLinks: template.officialLinks,
                    status: .notStarted,
                    notes: template.notes ?? "",
                    hasOfferSlot: template.hasOfferSlot,
                    isConditional: template.conditions != nil
                )
            }
            .sorted { lhs, rhs in
                if lhs.category.sortOrder != rhs.category.sortOrder {
                    return lhs.category.sortOrder < rhs.category.sortOrder
                }
                return (lhs.absoluteDueDate ?? .distantFuture) < (rhs.absoluteDueDate ?? .distantFuture)
            }
    }

    static func recalculateDueDates(tasks: [MoveTask], newMoveDate: Date) {
        tasks.forEach { task in
            task.absoluteDueDate = newMoveDate.adding(days: task.dueOffsetDays)
        }
    }

    private static func shouldInclude(_ template: TaskTemplate, for profile: UserProfile) -> Bool {
        if template.category == .pet, profile.hasPet == false { return false }
        if template.category == .vehicle, profile.hasVehicle == false, profile.hasBike == false { return false }

        guard let conditions = template.conditions else { return true }

        if let requiresVehicle = conditions.requiresVehicle, requiresVehicle, profile.hasVehicle == false {
            return false
        }
        if let requiresBike = conditions.requiresBike, requiresBike, profile.hasBike == false {
            return false
        }
        if let requiresPet = conditions.requiresPet, requiresPet, profile.hasPet == false {
            return false
        }
        if let requiresDog = conditions.requiresDog, requiresDog, profile.petType != .dog {
            return false
        }
        if let allowedHouseholdTypes = conditions.allowedHouseholdTypes,
           allowedHouseholdTypes.contains(profile.householdType) == false {
            return false
        }
        if let samePrefecture = conditions.samePrefecture {
            let current = profile.fromPrefecture == profile.toPrefecture
            if current != samePrefecture { return false }
        }
        if let sameMunicipality = conditions.sameMunicipality {
            if profile.isSameMunicipality != sameMunicipality { return false }
        }

        return true
    }

    private static func loadTemplates() -> [TaskTemplate] {
        guard let data = loadResourceData(named: "TaskTemplates") else { return fallbackTemplates() }
        do {
            return try JSONDecoder().decode([TaskTemplate].self, from: data)
        } catch {
            return fallbackTemplates()
        }
    }

    private static func loadResourceData(named fileName: String) -> Data? {
        let bundleCandidates: [Bundle] = [
            .main,
            Bundle(for: BundleToken.self)
        ]

        for bundle in bundleCandidates {
            if let url = bundle.url(forResource: fileName, withExtension: "json"),
               let data = try? Data(contentsOf: url) {
                return data
            }
        }

        let fileManager = FileManager.default
        let cwd = URL(fileURLWithPath: fileManager.currentDirectoryPath)
        let localURL = cwd.appendingPathComponent("Resources/\(fileName).json")
        return try? Data(contentsOf: localURL)
    }

    private static func fallbackTemplates() -> [TaskTemplate] {
        [
            TaskTemplate(
                id: "admin_tenshutsu",
                category: .administrative,
                title: "転出届を提出する",
                subtitle: "旧住所の役所で手続き",
                dueOffsetDays: -14,
                estimatedMinutes: 30,
                requiredDocuments: ["本人確認書類"],
                officialLinks: [],
                conditions: TaskTemplateConditions(
                    requiresVehicle: nil,
                    requiresBike: nil,
                    requiresPet: nil,
                    requiresDog: nil,
                    allowedHouseholdTypes: nil,
                    sameMunicipality: false,
                    samePrefecture: nil
                ),
                notes: nil,
                hasOfferSlot: false
            ),
            TaskTemplate(
                id: "admin_tenkyo",
                category: .administrative,
                title: "転居届を提出する",
                subtitle: "同一市区町村内の引っ越し時に必要",
                dueOffsetDays: 14,
                estimatedMinutes: 25,
                requiredDocuments: ["本人確認書類"],
                officialLinks: [],
                conditions: TaskTemplateConditions(
                    requiresVehicle: nil,
                    requiresBike: nil,
                    requiresPet: nil,
                    requiresDog: nil,
                    allowedHouseholdTypes: nil,
                    sameMunicipality: true,
                    samePrefecture: true
                ),
                notes: nil,
                hasOfferSlot: false
            ),
            TaskTemplate(
                id: "vehicle_parking_certificate",
                category: .vehicle,
                title: "車庫証明を取得する",
                subtitle: "新住所の警察署で手続き",
                dueOffsetDays: -14,
                estimatedMinutes: 40,
                requiredDocuments: ["車両情報"],
                officialLinks: [],
                conditions: TaskTemplateConditions(
                    requiresVehicle: true,
                    requiresBike: nil,
                    requiresPet: nil,
                    requiresDog: nil,
                    allowedHouseholdTypes: nil,
                    sameMunicipality: nil,
                    samePrefecture: nil
                ),
                notes: nil,
                hasOfferSlot: false
            ),
            TaskTemplate(
                id: "pet_dog_registration",
                category: .pet,
                title: "犬の畜犬登録変更届",
                subtitle: "犬の場合は法的に必要",
                dueOffsetDays: 30,
                estimatedMinutes: 20,
                requiredDocuments: ["鑑札"],
                officialLinks: [],
                conditions: TaskTemplateConditions(
                    requiresVehicle: nil,
                    requiresBike: nil,
                    requiresPet: true,
                    requiresDog: true,
                    allowedHouseholdTypes: nil,
                    sameMunicipality: nil,
                    samePrefecture: nil
                ),
                notes: nil,
                hasOfferSlot: false
            ),
            TaskTemplate(
                id: "pet_clinic",
                category: .pet,
                title: "かかりつけ動物病院の変更",
                subtitle: "新居近くの病院を調べる",
                dueOffsetDays: 5,
                estimatedMinutes: 15,
                requiredDocuments: [],
                officialLinks: [],
                conditions: TaskTemplateConditions(
                    requiresVehicle: nil,
                    requiresBike: nil,
                    requiresPet: true,
                    requiresDog: nil,
                    allowedHouseholdTypes: nil,
                    sameMunicipality: nil,
                    samePrefecture: nil
                ),
                notes: nil,
                hasOfferSlot: false
            ),
            TaskTemplate(
                id: "internet_new",
                category: .internet,
                title: "新居のネット回線を手配する",
                subtitle: "開通まで時間がかかる場合あり",
                dueOffsetDays: -30,
                estimatedMinutes: 20,
                requiredDocuments: ["新住所"],
                officialLinks: [],
                conditions: nil,
                notes: nil,
                hasOfferSlot: true
            )
        ]
    }
}

private final class BundleToken {}

private struct TaskTemplate: Codable {
    let id: String
    let category: TaskCategory
    let title: String
    let subtitle: String
    let dueOffsetDays: Int
    let estimatedMinutes: Int
    let requiredDocuments: [String]
    let officialLinks: [OfficialLink]
    let conditions: TaskTemplateConditions?
    let notes: String?
    let hasOfferSlot: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case category
        case title
        case subtitle
        case dueOffsetDays
        case estimatedMinutes
        case requiredDocuments
        case officialLinks
        case conditions
        case notes
        case hasOfferSlot
    }

    init(
        id: String,
        category: TaskCategory,
        title: String,
        subtitle: String,
        dueOffsetDays: Int,
        estimatedMinutes: Int,
        requiredDocuments: [String],
        officialLinks: [OfficialLink],
        conditions: TaskTemplateConditions?,
        notes: String?,
        hasOfferSlot: Bool
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.subtitle = subtitle
        self.dueOffsetDays = dueOffsetDays
        self.estimatedMinutes = estimatedMinutes
        self.requiredDocuments = requiredDocuments
        self.officialLinks = officialLinks
        self.conditions = conditions
        self.notes = notes
        self.hasOfferSlot = hasOfferSlot
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        let categoryName = try container.decode(String.self, forKey: .category)
        category = TaskCategory(rawValue: categoryName) ?? .administrative
        title = try container.decode(String.self, forKey: .title)
        subtitle = try container.decode(String.self, forKey: .subtitle)
        dueOffsetDays = try container.decode(Int.self, forKey: .dueOffsetDays)
        estimatedMinutes = try container.decode(Int.self, forKey: .estimatedMinutes)
        requiredDocuments = try container.decode([String].self, forKey: .requiredDocuments)
        officialLinks = try container.decode([OfficialLink].self, forKey: .officialLinks)
        conditions = try container.decodeIfPresent(TaskTemplateConditions.self, forKey: .conditions)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        hasOfferSlot = try container.decodeIfPresent(Bool.self, forKey: .hasOfferSlot) ?? false
    }
}

private struct TaskTemplateConditions: Codable {
    let requiresVehicle: Bool?
    let requiresBike: Bool?
    let requiresPet: Bool?
    let requiresDog: Bool?
    let allowedHouseholdTypes: [UserProfile.HouseholdType]?
    let sameMunicipality: Bool?
    let samePrefecture: Bool?
}
