import SwiftUI

struct BenchmarkRecordsView: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @EnvironmentObject private var authViewModel: AuthViewModel
    @StateObject private var viewModel = BenchmarkViewModel()
    @State private var selectedTab: BenchmarkTab = .gymRecords
    @State private var showLogSheet = false
    @State private var logScore = ""
    @State private var logBenchmark: Benchmark?

    enum BenchmarkTab: String, CaseIterable {
        case gymRecords = "Gym Records"
        case myHistory = "My History"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Tab", selection: $selectedTab) {
                    ForEach(BenchmarkTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if viewModel.isLoading {
                    LoadingView()
                } else {
                    Group {
                        switch selectedTab {
                        case .gymRecords:
                            GymRecordsTab(records: viewModel.gymRecords, benchmarks: viewModel.benchmarks) { benchmark in
                                logBenchmark = benchmark
                                showLogSheet = true
                            }
                        case .myHistory:
                            MyHistoryTab(
                                benchmarks: viewModel.benchmarks,
                                history: viewModel.athleteHistory,
                                selectedBenchmark: $viewModel.selectedBenchmark
                            ) { benchmark in
                                if let userId = authViewModel.currentUser?.id {
                                    Task { await viewModel.loadAthleteHistory(userId: userId, benchmarkId: benchmark.id) }
                                }
                            } onLog: { benchmark in
                                logBenchmark = benchmark
                                showLogSheet = true
                            }
                        }
                    }
                }
            }
            .navigationTitle("Benchmarks")
            .sheet(isPresented: $showLogSheet) {
                if let benchmark = logBenchmark {
                    NavigationStack {
                        Form {
                            Section("Log \(benchmark.name)") {
                                TextField("Score (e.g. 5:32, 225 lbs)", text: $logScore)
                            }
                        }
                        .navigationTitle("Log Benchmark")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") {
                                    showLogSheet = false
                                    logScore = ""
                                }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save") {
                                    if let userId = authViewModel.currentUser?.id {
                                        Task {
                                            await viewModel.logResult(userId: userId, benchmarkId: benchmark.id, score: logScore)
                                            showLogSheet = false
                                            logScore = ""
                                        }
                                    }
                                }
                                .disabled(logScore.isBlank)
                            }
                        }
                    }
                }
            }
            .task {
                if let gymId = dashboardVM.gym?.id {
                    await viewModel.load(gymId: gymId)
                }
            }
        }
    }
}

private struct GymRecordsTab: View {
    let records: [BenchmarkLog]
    let benchmarks: [Benchmark]
    let onLog: (Benchmark) -> Void

    var body: some View {
        List {
            if records.isEmpty {
                ContentUnavailableView(
                    "No Records Yet",
                    systemImage: "trophy",
                    description: Text("Benchmark scores will appear here.")
                )
            } else {
                ForEach(records) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(log.benchmark?.name ?? "Benchmark")
                                .font(.subheadline.bold())
                            Spacer()
                            Text(log.score)
                                .font(.subheadline.bold())
                                .foregroundStyle(.rfAccent)
                        }
                        HStack {
                            Text(log.profile?.name ?? "")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(log.created_at.displayString)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

private struct MyHistoryTab: View {
    let benchmarks: [Benchmark]
    let history: [BenchmarkLog]
    @Binding var selectedBenchmark: Benchmark?
    let onSelect: (Benchmark) -> Void
    let onLog: (Benchmark) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(benchmarks) { benchmark in
                        Button {
                            selectedBenchmark = benchmark
                            onSelect(benchmark)
                        } label: {
                            Text(benchmark.name)
                                .font(.caption.bold())
                                .foregroundStyle(selectedBenchmark?.id == benchmark.id ? .white : .primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(selectedBenchmark?.id == benchmark.id ? Color.rfAccent : Color.rfCard)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding()
            }

            if let benchmark = selectedBenchmark {
                HStack {
                    Spacer()
                    Button {
                        onLog(benchmark)
                    } label: {
                        Label("Log \(benchmark.name)", systemImage: "plus.circle.fill")
                            .font(.subheadline)
                    }
                    .padding(.horizontal)
                }

                List {
                    if history.isEmpty {
                        Text("No history for this benchmark.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(history) { log in
                            HStack {
                                Text(log.created_at.displayString)
                                    .font(.subheadline)
                                Spacer()
                                Text(log.score)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.rfAccent)
                            }
                        }
                    }
                }
            } else {
                ContentUnavailableView("Select a Benchmark", systemImage: "list.bullet.clipboard")
            }
        }
    }
}
