import Foundation

@MainActor
final class BenchmarkViewModel: ObservableObject {
    @Published var benchmarks: [Benchmark] = []
    @Published var gymRecords: [BenchmarkLog] = []
    @Published var athleteHistory: [BenchmarkLog] = []
    @Published var selectedBenchmark: Benchmark?
    @Published var isLoading = false
    @Published var error: String?

    private let benchmarkService = BenchmarkService()
    private var gymId: UUID?

    func load(gymId: UUID) async {
        self.gymId = gymId
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            async let benchmarksTask = benchmarkService.fetchBenchmarks()
            async let recordsTask = benchmarkService.fetchGymRecords(gymId: gymId)
            benchmarks = try await benchmarksTask
            gymRecords = try await recordsTask
        } catch {
            self.error = error.localizedDescription
        }
    }

    func loadAthleteHistory(userId: UUID, benchmarkId: UUID) async {
        do {
            athleteHistory = try await benchmarkService.fetchAthleteHistory(userId: userId, benchmarkId: benchmarkId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func logResult(userId: UUID, benchmarkId: UUID, score: String) async {
        do {
            let log = BenchmarkLogInsert(user_id: userId, benchmark_id: benchmarkId, score: score)
            let result = try await benchmarkService.logBenchmark(log)
            athleteHistory.insert(result, at: 0)
            if let gymId {
                gymRecords = try await benchmarkService.fetchGymRecords(gymId: gymId)
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}
