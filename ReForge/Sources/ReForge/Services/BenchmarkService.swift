import Foundation
import Supabase

final class BenchmarkService {
    private let client = SupabaseConfig.client

    func fetchBenchmarks() async throws -> [Benchmark] {
        return try await client
            .from("benchmarks")
            .select()
            .order("name", ascending: true)
            .execute()
            .value
    }

    func fetchAthleteHistory(userId: UUID, benchmarkId: UUID) async throws -> [BenchmarkLog] {
        return try await client
            .from("benchmark_logs")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("benchmark_id", value: benchmarkId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func logBenchmark(_ log: BenchmarkLogInsert) async throws -> BenchmarkLog {
        return try await client
            .from("benchmark_logs")
            .insert(log)
            .select()
            .single()
            .execute()
            .value
    }

    func fetchGymRecords(gymId: UUID) async throws -> [BenchmarkLog] {
        // Fetch member user IDs
        let members: [GymMember] = try await client
            .from("gym_members")
            .select("user_id")
            .eq("gym_id", value: gymId.uuidString)
            .execute()
            .value

        guard !members.isEmpty else { return [] }

        let userIds = members.map { $0.user_id.uuidString }

        return try await client
            .from("benchmark_logs")
            .select("*, profile:users(id, email, name, role, created_at), benchmark:benchmarks(*)")
            .in("user_id", values: userIds)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
}
