import Foundation

struct UserProfile: Codable, Identifiable, Hashable {
    let id: UUID
    let email: String
    let name: String
    let role: UserRole
    let created_at: Date
}

enum UserRole: String, Codable, CaseIterable, Hashable {
    case owner
    case coach
    case athlete

    var displayName: String {
        rawValue.capitalized
    }

    var systemImage: String {
        switch self {
        case .owner: return "building.2.fill"
        case .coach: return "whistle.fill"
        case .athlete: return "figure.run"
        }
    }
}
