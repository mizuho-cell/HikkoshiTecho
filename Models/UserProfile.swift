import Foundation
import SwiftData

@Model
final class UserProfile {
    var moveDate: Date
    var householdType: HouseholdType
    var hasVehicle: Bool
    var hasBike: Bool
    var hasPet: Bool
    var petType: PetType?
    var fromPrefecture: String
    var toPrefecture: String
    var isSameMunicipality: Bool
    var notificationEnabled: Bool
    var createdAt: Date
    var onboardingCompleted: Bool

    init(
        moveDate: Date,
        householdType: HouseholdType,
        hasVehicle: Bool,
        hasBike: Bool,
        hasPet: Bool,
        petType: PetType?,
        fromPrefecture: String,
        toPrefecture: String,
        isSameMunicipality: Bool = false,
        notificationEnabled: Bool
    ) {
        self.moveDate = moveDate
        self.householdType = householdType
        self.hasVehicle = hasVehicle
        self.hasBike = hasBike
        self.hasPet = hasPet
        self.petType = petType
        self.fromPrefecture = fromPrefecture
        self.toPrefecture = toPrefecture
        self.isSameMunicipality = isSameMunicipality
        self.notificationEnabled = notificationEnabled
        self.createdAt = Date()
        self.onboardingCompleted = false
    }

    enum HouseholdType: String, Codable, CaseIterable, Identifiable {
        case single = "単身"
        case couple = "夫婦"
        case family = "家族"

        var id: String { rawValue }
    }

    enum PetType: String, Codable, CaseIterable, Identifiable {
        case dog = "犬"
        case cat = "猫"
        case bird = "鳥"
        case other = "その他"

        var id: String { rawValue }
    }
}

