import Foundation

enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case administrative = "行政手続"
    case postal = "郵便・転送"
    case utilities = "電気・ガス・水道"
    case internet = "ネット回線"
    case privateAddress = "民間住所変更"
    case vehicle = "車・バイク"
    case pet = "ペット関連"
    case movingDay = "引っ越し当日"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .administrative:
            return "building.columns"
        case .postal:
            return "envelope"
        case .utilities:
            return "bolt.fill"
        case .internet:
            return "wifi"
        case .privateAddress:
            return "creditcard"
        case .vehicle:
            return "car.fill"
        case .pet:
            return "pawprint.fill"
        case .movingDay:
            return "shippingbox.fill"
        }
    }

    var sortOrder: Int {
        switch self {
        case .administrative:
            return 0
        case .postal:
            return 1
        case .utilities:
            return 2
        case .internet:
            return 3
        case .vehicle:
            return 4
        case .pet:
            return 5
        case .privateAddress:
            return 6
        case .movingDay:
            return 7
        }
    }
}

