import SwiftUI

struct AthleteDetailView: View {
    let member: GymMember
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var viewModel = AthleteDetailViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header card
                HStack(spacing: 16) {
                    Circle()
                        .fill(Color.rfAccent.opacity(0.15))
                        .frame(width: 64, height: 64)
                        .overlay {
                            Text(member.profile?.name.prefix(1).uppercased() ?? "?")
                                .font(.title2.bold())
                                .foregroundStyle(.rfAccent)
                        }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(member.profile?.name ?? "Unknown")
                            .font(.title3.bold())
                        Text(member.role.displayName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Joined \(member.joined_at.displayString)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()
                .padding(.horizontal)

                if viewModel.isLoading {
                    LoadingView(message: "Loading metrics...")
                } else {
                    // Metrics
                    if let metrics = viewModel.metrics {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Performance")
                                .font(.headline)
                                .padding(.horizontal)

                            VStack(spacing: 0) {
                                MetricRow(label: "Workouts Logged", value: "\(metrics.workoutsLogged)")
                                    .padding(.horizontal)
                                    .padding(.vertical, 10)
                                Divider().padding(.leading)
                                MetricRow(label: "RX Rate",
                                          value: String(format: "%.0f%%", metrics.rxPercentage),
                                          valueColor: .rfAccent)
                                    .padding(.horizontal)
                                    .padding(.vertical, 10)
                                Divider().padding(.leading)
                                MetricRow(label: "Current Streak",
                                          value: "\(metrics.streakDays) days")
                                    .padding(.horizontal)
                                    .padding(.vertical, 10)
                                Divider().padding(.leading)
                                MetricRow(label: "Last Active",
                                          value: metrics.lastActive.map { $0.displayString } ?? "Never")
                                    .padding(.horizontal)
                                    .padding(.vertical, 10)
                            }
                            .background(Color.rfCard)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal)
                        }
                    }

                    // Recent logs
                    if !viewModel.recentLogs.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Workouts")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(viewModel.recentLogs) { log in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(log.created_at.displayString)
                                            .font(.subheadline.bold())
                                        if let score = log.score {
                                            Text("Score: \(score)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Text(log.scaling.displayName)
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(log.scaling == .rx ? Color.rfAccent : Color.blue)
                                        .clipShape(Capsule())
                                }
                                .cardStyle()
                                .padding(.horizontal)
                            }
                        }
                    }
                }

                if let error = viewModel.error {
                    ErrorBanner(message: error) { viewModel.error = nil }
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(member.profile?.name ?? "Athlete")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(userId: member.user_id, gymId: member.gym_id)
        }
    }
}
