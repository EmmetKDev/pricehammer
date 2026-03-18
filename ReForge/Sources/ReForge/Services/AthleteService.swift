import Foundation
import Supabase

final class AthleteService {
    private let client = SupabaseConfig.client

    func fetchMembers(gymId: UUID) async throws -> [GymMember] {
        return try await client
            .from("gym_members")
            .select("*, profile:users(id, email, name, role, created_at)")
            .eq("gym_id", value: gymId.uuidString)
            .order("joined_at", ascending: true)
            .execute()
            .value
    }

    func removeMember(memberId: UUID) async throws {
        try await client
            .from("gym_members")
            .delete()
            .eq("id", value: memberId.uuidString)
            .execute()
    }

    func changeRole(memberId: UUID, role: UserRole) async throws {
        struct RoleUpdate: Encodable { let role: UserRole }
        try await client
            .from("gym_members")
            .update(RoleUpdate(role: role))
            .eq("id", value: memberId.uuidString)
            .execute()
    }

    func fetchMetrics(userId: UUID, gymId: UUID) async throws -> AthleteMetrics {
        // Aggregate from workout_logs
        let logs: [WorkoutLog] = try await client
            .from("workout_logs")
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value

        let total = logs.count
        let rxCount = logs.filter { $0.scaling == .rx }.count
        let rxPercentage = total > 0 ? Double(rxCount) / Double(total) * 100 : 0
        let lastActive = logs.first?.created_at

        return AthleteMetrics(
            workoutsLogged: total,
            rxPercentage: rxPercentage,
            lastActive: lastActive,
            streakDays: calculateStreak(logs: logs)
        )
    }

    func fetchRecentLogs(userId: UUID, limit: Int = 10) async throws -> [WorkoutLog] {
        return try await client
            .from("workout_logs")
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .limit(limit)
            .execute()
            .value
    }

    // MARK: - Private

    private func calculateStreak(logs: [WorkoutLog]) -> Int {
        guard !logs.isEmpty else { return 0 }
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())

        let logDates = Set(logs.map { calendar.startOfDay(for: $0.created_at) })
        while logDates.contains(checkDate) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = prev
        }
        return streak
    }
}
