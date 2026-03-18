import Foundation

struct Gym: Codable, Identifiable {
    let id: UUID
    var name: String
    var location: String?
    var logo_url: String?
    var join_code: String?
    let created_at: Date
}

struct GymInsert: Encodable {
    let name: String
    let location: String?
    let join_code: String
}

struct GymUpdate: Encodable {
    var name: String?
    var location: String?
    var logo_url: String?
    var join_code: String?
}
