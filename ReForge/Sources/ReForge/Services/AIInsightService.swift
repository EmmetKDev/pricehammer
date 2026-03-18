import Foundation
import Supabase

final class AIInsightService {
    private let client = SupabaseConfig.client

    func fetchInsights(gymId: UUID) async throws -> [Insight] {
        return try await client
            .from("insights")
            .select()
            .eq("gym_id", value: gymId.uuidString)
            .order("created_at", ascending: false)
            .limit(20)
            .execute()
            .value
    }

    func fetchRetentionSignals(gymId: UUID) async throws -> [Insight] {
        return try await client
            .from("insights")
            .select()
            .eq("gym_id", value: gymId.uuidString)
            .in("insight_type", values: [InsightType.dropout.rawValue, InsightType.engagement.rawValue])
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    /// Triggers AI analysis via Supabase Edge Function.
    /// The Edge Function processes gym data and writes results to the insights table.
    func triggerAnalysis(gymId: UUID) async throws {
        struct AnalysisRequest: Encodable {
            let gym_id: UUID
        }
        _ = try await client.functions.invoke(
            "analyze-gym",
            options: FunctionInvokeOptions(body: AnalysisRequest(gym_id: gymId))
        )
    }

    /// Triggers training load analysis for a specific athlete.
    func analyzeAthleteLoad(gymId: UUID, userId: UUID) async throws {
        struct LoadRequest: Encodable {
            let gym_id: UUID
            let user_id: UUID
            let insight_types: [String]
        }
        _ = try await client.functions.invoke(
            "analyze-athlete",
            options: FunctionInvokeOptions(
                body: LoadRequest(
                    gym_id: gymId,
                    user_id: userId,
                    insight_types: [InsightType.trainingLoad.rawValue, InsightType.recovery.rawValue]
                )
            )
        )
    }
}
