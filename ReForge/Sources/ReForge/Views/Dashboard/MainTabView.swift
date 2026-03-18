import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @StateObject private var dashboardVM = GymDashboardViewModel()

    var body: some View {
        TabView {
            GymDashboardView()
                .environmentObject(dashboardVM)
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }

            AthleteListView()
                .environmentObject(dashboardVM)
                .tabItem {
                    Label("Athletes", systemImage: "person.3.fill")
                }

            WorkoutListView()
                .environmentObject(dashboardVM)
                .tabItem {
                    Label("Workouts", systemImage: "calendar")
                }

            LeaderboardView()
                .environmentObject(dashboardVM)
                .tabItem {
                    Label("Leaderboard", systemImage: "trophy.fill")
                }

            GymSettingsView()
                .environmentObject(dashboardVM)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(.rfAccent)
        .task {
            if let userId = authViewModel.currentUser?.id {
                await dashboardVM.load(userId: userId)
            }
        }
    }
}
