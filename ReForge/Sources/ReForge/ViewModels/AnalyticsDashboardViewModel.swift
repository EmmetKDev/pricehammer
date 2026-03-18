import Foundation

@MainActor
final class AnalyticsDashboardViewModel: ObservableObject {
    @Published var metrics: EngagementMetrics?
    @Published var insights: [Insight] = []
    @Published var retentionSignals: [Insight] = []
    @Published var isLoading = false
    @Published var error: String?

    private let analyticsService = AnalyticsService()
    private let insightService = AIInsightService()

    func load(gymId: UUID) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            async let metricsTask = analyticsService.fetchEngagementMetrics(gymId: gymId)
            async let insightsTask = insightService.fetchInsights(gymId: gymId)
            async let retentionTask = insightService.fetchRetentionSignals(gymId: gymId)

            metrics = try await metricsTask
            insights = try await insightsTask
            retentionSignals = try await retentionTask
        } catch {
            self.error = error.localizedDescription
        }
    }

    func triggerAnalysis(gymId: UUID) async {
        do {
            try await insightService.triggerAnalysis(gymId: gymId)
            await load(gymId: gymId)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
