import Foundation

@MainActor
final class GymDashboardViewModel: ObservableObject {
    @Published var gym: Gym?
    @Published var metrics: EngagementMetrics?
    @Published var recentInsights: [Insight] = []
    @Published var isLoading = false
    @Published var error: String?

    private let gymService = GymService()
    private let analyticsService = AnalyticsService()
    private let insightService = AIInsightService()

    func load(userId: UUID) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            gym = try await gymService.fetchGymForMember(userId: userId)
            guard let gym else { return }

            async let metricsTask = analyticsService.fetchEngagementMetrics(gymId: gym.id)
            async let insightsTask = insightService.fetchInsights(gymId: gym.id)

            metrics = try await metricsTask
            recentInsights = Array((try await insightsTask).prefix(3))
        } catch {
            self.error = error.localizedDescription
        }
    }

    func createGym(name: String, location: String?) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            gym = try await gymService.createGym(name: name, location: location)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
