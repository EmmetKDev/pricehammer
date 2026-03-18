import SwiftUI

struct LeaderboardView: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var viewModel = LeaderboardViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Period picker
                Picker("Period", selection: $viewModel.selectedPeriod) {
                    ForEach(LeaderboardPeriod.allCases, id: \.self) { period in
                        Text(period.displayName).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .onChange(of: viewModel.selectedPeriod) {
                    Task { await viewModel.refresh() }
                }

                // Filters
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        // Scaling filter
                        FilterChip(
                            label: "All",
                            isSelected: viewModel.selectedScaling == nil
                        ) { viewModel.selectedScaling = nil; Task { await viewModel.refresh() } }

                        FilterChip(
                            label: "RX",
                            isSelected: viewModel.selectedScaling == .rx
                        ) { viewModel.selectedScaling = .rx; Task { await viewModel.refresh() } }

                        FilterChip(
                            label: "Scaled",
                            isSelected: viewModel.selectedScaling == .scaled
                        ) { viewModel.selectedScaling = .scaled; Task { await viewModel.refresh() } }

                        Divider().frame(height: 20)

                        // Age group filter
                        ForEach(AgeGroup.allCases, id: \.self) { group in
                            FilterChip(
                                label: group.displayName,
                                isSelected: viewModel.selectedAgeGroup == group
                            ) {
                                viewModel.selectedAgeGroup = group
                                Task { await viewModel.refresh() }
                            }
                        }

                        // Benchmark picker
                        if viewModel.selectedPeriod == .benchmark {
                            Divider().frame(height: 20)
                            Menu {
                                ForEach(viewModel.benchmarks) { benchmark in
                                    Button(benchmark.name) {
                                        viewModel.selectedBenchmarkId = benchmark.id
                                        Task { await viewModel.refresh() }
                                    }
                                }
                            } label: {
                                FilterChip(
                                    label: viewModel.benchmarks.first(where: { $0.id == viewModel.selectedBenchmarkId })?.name ?? "Select Benchmark",
                                    isSelected: viewModel.selectedBenchmarkId != nil
                                ) {}
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }

                Divider()

                Group {
                    if viewModel.isLoading {
                        LoadingView()
                    } else if viewModel.entries.isEmpty {
                        ContentUnavailableView(
                            "No Results",
                            systemImage: "trophy",
                            description: Text("No workout logs found for this period.")
                        )
                    } else {
                        List {
                            if let error = viewModel.error {
                                ErrorBanner(message: error) { viewModel.error = nil }
                                    .listRowInsets(EdgeInsets())
                            }
                            ForEach(viewModel.entries) { entry in
                                LeaderboardRow(entry: entry)
                            }
                        }
                        .listStyle(.plain)
                    }
                }
            }
            .navigationTitle("Leaderboard")
            .task {
                if let gymId = dashboardVM.gym?.id {
                    await viewModel.load(gymId: gymId)
                }
            }
        }
    }
}

private struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.rfAccent : Color.rfCard)
                .clipShape(Capsule())
        }
    }
}

private struct LeaderboardRow: View {
    let entry: LeaderboardEntry

    var rankColor: Color {
        switch entry.rank {
        case 1: return Color(red: 1, green: 0.84, blue: 0)   // gold
        case 2: return Color(red: 0.75, green: 0.75, blue: 0.75)  // silver
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2)     // bronze
        default: return .secondary
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Text("#\(entry.rank)")
                .font(.headline)
                .foregroundStyle(rankColor)
                .frame(width: 40)

            Text(entry.name)
                .font(.subheadline.bold())

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(entry.score)
                    .font(.subheadline.bold())
                Text(entry.scaling.displayName)
                    .font(.caption)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(entry.scaling == .rx ? Color.rfAccent : Color.blue)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 6)
    }
}
