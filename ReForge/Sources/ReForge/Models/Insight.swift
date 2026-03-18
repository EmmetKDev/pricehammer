import Foundation

struct Insight: Codable, Identifiable {
    let id: UUID
    let gym_id: UUID
    var insight_type: InsightType
    var description: String
    let created_at: Date
}

enum InsightType: String, Codable, CaseIterable, Hashable {
    case performance = "athlete_performance"
    case trainingLoad = "training_load"
    case recovery = "recovery_warning"
    case programming = "programming_analysis"
    case dropout = "dropout_risk"
    case engagement = "engagement_alert"

    var displayName: String {
        switch self {
        case .performance: return "Performance"
        case .trainingLoad: return "Training Load"
        case .recovery: return "Recovery Warning"
        case .programming: return "Programming"
        case .dropout: return "Dropout Risk"
        case .engagement: return "Engagement Alert"
        }
    }

    var systemImage: String {
        switch self {
        case .performance: return "chart.line.uptrend.xyaxis"
        case .trainingLoad: return "bolt.fill"
        case .recovery: return "heart.fill"
        case .programming: return "calendar.badge.checkmark"
        case .dropout: return "exclamationmark.triangle.fill"
        case .engagement: return "person.2.fill"
        }
    }

    var isAlert: Bool {
        self == .dropout || self == .recovery
    }
}

struct EngagementMetrics: Codable {
    let activeAthletes: Int
    let totalAthletes: Int
    let workoutsLoggedThisWeek: Int
    let leaderboardParticipationRate: Double
    let attendanceTrend: [AttendancePoint]

    enum CodingKeys: String, CodingKey {
        case activeAthletes = "active_athletes"
        case totalAthletes = "total_athletes"
        case workoutsLoggedThisWeek = "workouts_logged_this_week"
        case leaderboardParticipationRate = "leaderboard_participation_rate"
        case attendanceTrend = "attendance_trend"
    }
}

struct AttendancePoint: Codable, Identifiable {
    var id: String { date }
    let date: String
    let count: Int
}
