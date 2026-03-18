import Foundation

@MainActor
final class LeaderboardViewModel: ObservableObject {
    @Published var entries: [LeaderboardEntry] = []
    @Published var selectedPeriod: LeaderboardPeriod = .daily
    @Published var selectedScaling: ScalingType? = nil
    @Published var selectedAgeGroup: AgeGroup = .all
    @Published var selectedBenchmarkId: UUID?
    @Published var benchmarks: [Benchmark] = []
    @Published var isLoading = false
    @Published var error: String?

    private let leaderboardService = LeaderboardService()
    private let benchmarkService = BenchmarkService()
    private var gymId: UUID?

    func load(gymId: UUID) async {
        self.gymId = gymId
        async let leaderboardTask: Void = refresh()
        async let benchmarksTask = benchmarkService.fetchBenchmarks()
        do {
            await leaderboardTask
            benchmarks = try await benchmarksTask
        } catch {
            self.error = error.localizedDescription
        }
    }

    func refresh() async {
        guard let gymId else { return }
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            entries = try await leaderboardService.fetchLeaderboard(
                gymId: gymId,
                period: selectedPeriod,
                scaling: selectedScaling,
                ageGroup: selectedAgeGroup,
                benchmarkId: selectedBenchmarkId
            )
        } catch {
            self.error = error.localizedDescription
        }
    }

    func applyFilters(period: LeaderboardPeriod, scaling: ScalingType?, ageGroup: AgeGroup) async {
        selectedPeriod = period
        selectedScaling = scaling
        selectedAgeGroup = ageGroup
        await refresh()
    }
}
