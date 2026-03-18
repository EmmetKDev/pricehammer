import Foundation

struct LeaderboardEntry: Codable, Identifiable {
    let id: UUID
    let user_id: UUID
    let workout_id: UUID?
    let name: String
    let score: String
    let scaling: ScalingType
    let rank: Int
    let age_group: AgeGroup?
}

enum LeaderboardPeriod: String, CaseIterable, Hashable {
    case daily
    case weekly
    case monthly
    case benchmark

    var displayName: String {
        rawValue.capitalized
    }
}

enum AgeGroup: String, Codable, CaseIterable, Hashable {
    case all
    case under35 = "under_35"
    case thirtyFivePlus = "35_plus"
    case fortyFivePlus = "45_plus"

    var displayName: String {
        switch self {
        case .all: return "All Ages"
        case .under35: return "Under 35"
        case .thirtyFivePlus: return "35+"
        case .fortyFivePlus: return "45+"
        }
    }
}
