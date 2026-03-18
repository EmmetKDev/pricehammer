import SwiftUI

struct GymDashboardView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var analyticsVM = AnalyticsDashboardViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if dashboardVM.isLoading {
                    LoadingView()
                } else if let gym = dashboardVM.gym {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            if let error = dashboardVM.error {
                                ErrorBanner(message: error) { dashboardVM.error = nil }
                            }

                            // Stat cards
                            if let metrics = dashboardVM.metrics {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                    StatCard(icon: "person.3.fill",
                                             title: "Total Athletes",
                                             value: "\(metrics.totalAthletes)")

                                    StatCard(icon: "figure.run",
                                             title: "Active This Week",
                                             value: "\(metrics.activeAthletes)")

                                    StatCard(icon: "checkmark.circle.fill",
                                             title: "Workouts Logged",
                                             value: "\(metrics.workoutsLoggedThisWeek)")

                                    StatCard(icon: "chart.line.uptrend.xyaxis",
                                             title: "Participation Rate",
                                             value: String(format: "%.0f%%", metrics.leaderboardParticipationRate))
                                }
                                .padding(.horizontal)
                            }

                            // AI Insights
                            if !dashboardVM.recentInsights.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Recent Insights")
                                        .font(.headline)
                                        .padding(.horizontal)

                                    ForEach(dashboardVM.recentInsights) { insight in
                                        InsightRow(insight: insight)
                                            .padding(.horizontal)
                                    }
                                }
                            }

                            // Analytics shortcut
                            NavigationLink {
                                AnalyticsDashboardView()
                                    .environmentObject(dashboardVM)
                            } label: {
                                HStack {
                                    Label("View Full Analytics", systemImage: "chart.bar.doc.horizontal")
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.secondary)
                                }
                                .cardStyle()
                                .padding(.horizontal)
                            }
                            .foregroundStyle(.primary)
                        }
                        .padding(.vertical)
                    }
                    .navigationTitle(gym.name)
                    .navigationBarTitleDisplayMode(.large)
                } else {
                    CreateGymPrompt()
                        .environmentObject(dashboardVM)
                        .navigationTitle("Welcome")
                }
            }
        }
    }
}

// MARK: - Sub-views

private struct InsightRow: View {
    let insight: Insight

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: insight.insight_type.systemImage)
                .foregroundStyle(insight.insight_type.isAlert ? .red : .rfAccent)
                .font(.title3)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(insight.insight_type.displayName)
                    .font(.subheadline.bold())
                Text(insight.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer()
        }
        .cardStyle()
    }
}

private struct CreateGymPrompt: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @State private var gymName = ""
    @State private var gymLocation = ""
    @State private var showForm = false

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "building.2.fill")
                .font(.system(size: 64))
                .foregroundStyle(.rfAccent)
            Text("No Gym Found")
                .font(.title2.bold())
            Text("Create your gym to get started, or ask your gym owner for a join code.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button {
                showForm = true
            } label: {
                Text("Create My Gym").primaryButton()
            }
            .padding(.horizontal, 48)
        }
        .sheet(isPresented: $showForm) {
            NavigationStack {
                Form {
                    Section {
                        TextField("Gym Name", text: $gymName)
                        TextField("Location (optional)", text: $gymLocation)
                    }
                }
                .navigationTitle("Create Gym")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            Task {
                                await dashboardVM.createGym(name: gymName, location: gymLocation.isEmpty ? nil : gymLocation)
                                showForm = false
                            }
                        }
                        .disabled(gymName.isBlank)
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showForm = false }
                    }
                }
            }
        }
    }
}
