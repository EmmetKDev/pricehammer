import Foundation

struct WorkoutSection: Codable, Identifiable {
    let id: UUID
    let workout_id: UUID
    var section_type: SectionType
    var movements: [String]
    var reps: String?
    var load: String?
    var time_cap: Int?
}

struct WorkoutSectionInsert: Encodable {
    let workout_id: UUID
    let section_type: SectionType
    let movements: [String]
    let reps: String?
    let load: String?
    let time_cap: Int?
}

enum SectionType: String, Codable, CaseIterable, Hashable {
    case warmup
    case strength
    case metcon
    case cooldown
    case skill
    case amrap
    case emom
    case forTime = "for_time"

    var displayName: String {
        switch self {
        case .warmup: return "Warm-Up"
        case .strength: return "Strength"
        case .metcon: return "MetCon"
        case .cooldown: return "Cool-Down"
        case .skill: return "Skill"
        case .amrap: return "AMRAP"
        case .emom: return "EMOM"
        case .forTime: return "For Time"
        }
    }

    var systemImage: String {
        switch self {
        case .warmup: return "flame"
        case .strength: return "dumbbell.fill"
        case .metcon: return "timer"
        case .cooldown: return "wind"
        case .skill: return "star.fill"
        case .amrap: return "arrow.clockwise"
        case .emom: return "clock.fill"
        case .forTime: return "stopwatch.fill"
        }
    }
}
