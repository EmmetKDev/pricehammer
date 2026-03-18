import Foundation

struct Workout: Codable, Identifiable {
    let id: UUID
    let gym_id: UUID
    var workout_date: Date
    var name: String
    var published: Bool
    var sections: [WorkoutSection]?
}

struct WorkoutInsert: Encodable {
    let gym_id: UUID
    let workout_date: String   // ISO date string YYYY-MM-DD
    let name: String
    let published: Bool
}

struct WorkoutUpdate: Encodable {
    var workout_date: String?
    var name: String?
    var published: Bool?
}
