import Foundation

struct WorkoutLog: Codable, Identifiable {
    let id: UUID
    let user_id: UUID
    let workout_id: UUID
    var score: String?
    var scaling: ScalingType
    var notes: String?
    let created_at: Date
    var profile: UserProfile?
}

struct WorkoutLogInsert: Encodable {
    let user_id: UUID
    let workout_id: UUID
    let score: String?
    let scaling: ScalingType
    let notes: String?
}

enum ScalingType: String, Codable, CaseIterable, Hashable {
    case rx
    case scaled

    var displayName: String {
        switch self {
        case .rx: return "RX"
        case .scaled: return "Scaled"
        }
    }

    var color: String {
        switch self {
        case .rx: return "orange"
        case .scaled: return "blue"
        }
    }
}
