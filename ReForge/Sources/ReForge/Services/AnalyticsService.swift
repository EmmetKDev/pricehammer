import Foundation
import Supabase

final class AnalyticsService {
    private let client = SupabaseConfig.client

    func fetchEngagementMetrics(gymId: UUID) async throws -> EngagementMetrics {
        let members: [GymMember] = try await client
            .from("gym_members")
            .select("id")
            .eq("gym_id", value: gymId.uuidString)
            .execute()
            .value

        let totalAthletes = members.count

        // Workouts logged this week
        let weekStart = Calendar.current.date(
            from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
        )!

        let workouts: [Workout] = try await client
            .from("workouts")
            .select("id")
            .eq("gym_id", value: gymId.uuidString)
            .execute()
            .value

        let workoutIds = workouts.map { $0.id.uuidString }

        var weeklyLogsCount = 0
        var activeUserIds = Set<UUID>()

        if !workoutIds.isEmpty {
            let weeklyLogs: [WorkoutLog] = try await client
                .from("workout_logs")
                .select()
                .in("workout_id", values: workoutIds)
                .gte("created_at", value: ISO8601DateFormatter().string(from: weekStart))
                .execute()
                .value

            weeklyLogsCount = weeklyLogs.count
            activeUserIds = Set(weeklyLogs.map { $0.user_id })
        }

        let attendanceTrend = try await fetchAttendanceTrend(gymId: gymId, days: 30)
        let participationRate = totalAthletes > 0 ? Double(activeUserIds.count) / Double(totalAthletes) * 100 : 0

        return EngagementMetrics(
            activeAthletes: activeUserIds.count,
            totalAthletes: totalAthletes,
            workoutsLoggedThisWeek: weeklyLogsCount,
            leaderboardParticipationRate: participationRate,
            attendanceTrend: attendanceTrend
        )
    }

    func fetchAttendanceTrend(gymId: UUID, days: Int) async throws -> [AttendancePoint] {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -days, to: endDate)!

        let workouts: [Workout] = try await client
            .from("workouts")
            .select("id")
            .eq("gym_id", value: gymId.uuidString)
            .execute()
            .value

        guard !workouts.isEmpty else { return [] }

        let workoutIds = workouts.map { $0.id.uuidString }

        let logs: [WorkoutLog] = try await client
            .from("workout_logs")
            .select("created_at")
            .in("workout_id", values: workoutIds)
            .gte("created_at", value: ISO8601DateFormatter().string(from: startDate))
            .execute()
            .value

        // Group by day
        var countsByDay: [String: Int] = [:]
        for log in logs {
            let day = DateFormatter.isoDate.string(from: log.created_at)
            countsByDay[day, default: 0] += 1
        }

        return countsByDay.map { AttendancePoint(date: $0.key, count: $0.value) }
            .sorted { $0.date < $1.date }
    }
}
