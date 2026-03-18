import Foundation
import Supabase

final class LeaderboardService {
    private let client = SupabaseConfig.client

    func fetchLeaderboard(
        gymId: UUID,
        period: LeaderboardPeriod,
        scaling: ScalingType? = nil,
        ageGroup: AgeGroup = .all,
        benchmarkId: UUID? = nil
    ) async throws -> [LeaderboardEntry] {
        switch period {
        case .benchmark:
            return try await fetchBenchmarkLeaderboard(
                gymId: gymId,
                benchmarkId: benchmarkId,
                scaling: scaling
            )
        default:
            return try await fetchWorkoutLeaderboard(
                gymId: gymId,
                period: period,
                scaling: scaling
            )
        }
    }

    // MARK: - Private

    private func fetchWorkoutLeaderboard(
        gymId: UUID,
        period: LeaderboardPeriod,
        scaling: ScalingType?
    ) async throws -> [LeaderboardEntry] {
        let dateRange = period.dateRange

        // Fetch workout IDs for this gym within the period
        let workouts: [Workout] = try await client
            .from("workouts")
            .select("id")
            .eq("gym_id", value: gymId.uuidString)
            .eq("published", value: true)
            .gte("workout_date", value: DateFormatter.isoDate.string(from: dateRange.start))
            .lte("workout_date", value: DateFormatter.isoDate.string(from: dateRange.end))
            .execute()
            .value

        guard !workouts.isEmpty else { return [] }

        let workoutIds = workouts.map { $0.id.uuidString }

        var query = client
            .from("workout_logs")
            .select("*, profile:users(id, email, name, role, created_at)")
            .in("workout_id", values: workoutIds)

        if let scaling {
            query = query.eq("scaling", value: scaling.rawValue)
        }

        let logs: [WorkoutLog] = try await query
            .order("created_at", ascending: false)
            .execute()
            .value

        return logs.enumerated().compactMap { index, log in
            guard let profile = log.profile else { return nil }
            return LeaderboardEntry(
                id: log.id,
                user_id: log.user_id,
                workout_id: log.workout_id,
                name: profile.name,
                score: log.score ?? "",
                scaling: log.scaling,
                rank: index + 1,
                age_group: nil
            )
        }
    }

    private func fetchBenchmarkLeaderboard(
        gymId: UUID,
        benchmarkId: UUID?,
        scaling: ScalingType?
    ) async throws -> [LeaderboardEntry] {
        guard let benchmarkId else { return [] }

        let logs: [BenchmarkLog] = try await client
            .from("benchmark_logs")
            .select("*, profile:users(id, email, name, role, created_at)")
            .eq("benchmark_id", value: benchmarkId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value

        return logs.enumerated().compactMap { index, log in
            guard let profile = log.profile else { return nil }
            return LeaderboardEntry(
                id: log.id,
                user_id: log.user_id,
                workout_id: nil,
                name: profile.name,
                score: log.score,
                scaling: .rx,
                rank: index + 1,
                age_group: nil
            )
        }
    }
}

private extension LeaderboardPeriod {
    var dateRange: (start: Date, end: Date) {
        let calendar = Calendar.current
        let now = Date()
        switch self {
        case .daily:
            let start = calendar.startOfDay(for: now)
            let end = calendar.date(byAdding: .day, value: 1, to: start)!
            return (start, end)
        case .weekly:
            let start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            let end = calendar.date(byAdding: .day, value: 7, to: start)!
            return (start, end)
        case .monthly:
            let comps = calendar.dateComponents([.year, .month], from: now)
            let start = calendar.date(from: comps)!
            let end = calendar.date(byAdding: .month, value: 1, to: start)!
            return (start, end)
        case .benchmark:
            return (Date.distantPast, Date.distantFuture)
        }
    }
}
