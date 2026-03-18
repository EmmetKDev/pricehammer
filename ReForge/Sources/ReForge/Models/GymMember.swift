import Foundation

struct GymMember: Codable, Identifiable {
    let id: UUID
    let gym_id: UUID
    let user_id: UUID
    var role: UserRole
    let joined_at: Date
    var profile: UserProfile?
}

struct GymMemberInsert: Encodable {
    let gym_id: UUID
    let user_id: UUID
    let role: UserRole
}

struct AthleteMetrics: Codable {
    let workoutsLogged: Int
    let rxPercentage: Double
    let lastActive: Date?
    let streakDays: Int

    enum CodingKeys: String, CodingKey {
        case workoutsLogged = "workouts_logged"
        case rxPercentage = "rx_percentage"
        case lastActive = "last_active"
        case streakDays = "streak_days"
    }
}
