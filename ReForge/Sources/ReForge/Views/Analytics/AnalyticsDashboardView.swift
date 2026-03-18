import SwiftUI
import Charts

struct AnalyticsDashboardView: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var viewModel = AnalyticsDashboardViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if viewModel.isLoading {
                    LoadingView()
                        .frame(height: 300)
                } else {
                    if let error = viewModel.error {
                        ErrorBanner(message: error) { viewModel.error = nil }
                    }

                    if let metrics = viewModel.metrics {
                        // Stat grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatCard(icon: "person.fill.checkmark",
                                     title: "Active Athletes",
                                     value: "\(metrics.activeAthletes) / \(metrics.totalAthletes)")

                            StatCard(icon: "checkmark.seal.fill",
                                     title: "Logged This Week",
                                     value: "\(metrics.workoutsLoggedThisWeek)")

                            StatCard(icon: "chart.pie.fill",
                                     title: "Participation Rate",
                                     value: String(format: "%.0f%%", metrics.leaderboardParticipationRate),
                                     accent: metrics.leaderboardParticipationRate > 60 ? .green : .rfAccent)
                        }
                        .padding(.horizontal)

                        // Attendance bar chart
                        if !metrics.attendanceTrend.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("30-Day Attendance")
                                    .font(.headline)
                                    .padding(.horizontal)

                                Chart(metrics.attendanceTrend) { point in
                                    BarMark(
                                        x: .value("Date", point.date),
                                        y: .value("Count", point.count)
                                    )
                                    .foregroundStyle(Color.rfAccent)
                                }
                                .frame(height: 180)
                                .chartXAxis(.hidden)
                                .padding(.horizontal)
                            }
                            .cardStyle()
                            .padding(.horizontal)
                        }
                    }

                    // Retention signals
                    if !viewModel.retentionSignals.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Retention Signals")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(viewModel.retentionSignals) { insight in
                                HStack(spacing: 12) {
                                    Image(systemName: insight.insight_type.systemImage)
                                        .foregroundStyle(.red)
                                        .font(.title3)
                                        .frame(width: 36)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(insight.insight_type.displayName)
                                            .font(.subheadline.bold())
                                        Text(insight.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .cardStyle()
                                .padding(.horizontal)
                            }
                        }
                    }

                    // AI Insights
                    if !viewModel.insights.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("AI Insights")
                                    .font(.headline)
                                Spacer()
                                Button {
                                    if let gymId = dashboardVM.gym?.id {
                                        Task { await viewModel.triggerAnalysis(gymId: gymId) }
                                    }
                                } label: {
                                    Label("Refresh", systemImage: "arrow.clockwise")
                                        .font(.caption)
                                }
                            }
                            .padding(.horizontal)

                            ForEach(viewModel.insights) { insight in
                                HStack(spacing: 12) {
                                    Image(systemName: insight.insight_type.systemImage)
                                        .foregroundStyle(.rfAccent)
                                        .font(.title3)
                                        .frame(width: 36)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(insight.insight_type.displayName)
                                            .font(.subheadline.bold())
                                        Text(insight.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        Text(insight.created_at.displayString)
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .cardStyle()
                                .padding(.horizontal)
                            }
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Analytics")
        .task {
            if let gymId = dashboardVM.gym?.id {
                await viewModel.load(gymId: gymId)
            }
        }
    }
}
