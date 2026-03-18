import SwiftUI

struct WorkoutListView: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var viewModel = WorkoutListViewModel()
    @State private var showBuilder = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    LoadingView()
                } else if viewModel.workouts.isEmpty {
                    ContentUnavailableView(
                        "No Workouts",
                        systemImage: "calendar.badge.plus",
                        description: Text("Create your first workout to get started.")
                    )
                } else {
                    List {
                        if let error = viewModel.error {
                            ErrorBanner(message: error) { viewModel.error = nil }
                                .listRowInsets(EdgeInsets())
                        }

                        ForEach(viewModel.groupedWorkouts, id: \.0) { dateStr, workouts in
                            Section(header: Text(formattedSection(dateStr))) {
                                ForEach(workouts) { workout in
                                    NavigationLink {
                                        WorkoutBuilderView(existingWorkout: workout)
                                            .environmentObject(dashboardVM)
                                    } label: {
                                        WorkoutRow(workout: workout) {
                                            Task { await viewModel.togglePublish(workout: workout) }
                                        }
                                    }
                                }
                                .onDelete { offsets in
                                    let toDelete = offsets.map { workouts[$0] }
                                    toDelete.forEach { workout in
                                        Task { await viewModel.deleteWorkout(workout) }
                                    }
                                }
                            }
                        }
                    }
                    .refreshable {
                        if let gymId = dashboardVM.gym?.id {
                            await viewModel.load(gymId: gymId)
                        }
                    }
                }
            }
            .navigationTitle("Workouts")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showBuilder = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showBuilder) {
                WorkoutBuilderView()
                    .environmentObject(dashboardVM)
                    .onDisappear {
                        if let gymId = dashboardVM.gym?.id {
                            Task { await viewModel.load(gymId: gymId) }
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

    private func formattedSection(_ dateStr: String) -> String {
        guard let date = DateFormatter.isoDate.date(from: dateStr) else { return dateStr }
        if date.isToday { return "Today" }
        return date.displayString
    }
}

private struct WorkoutRow: View {
    let workout: Workout
    let onTogglePublish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(workout.name)
                    .font(.subheadline.bold())
                Spacer()
                Button {
                    onTogglePublish()
                } label: {
                    Label(
                        workout.published ? "Published" : "Draft",
                        systemImage: workout.published ? "checkmark.circle.fill" : "circle"
                    )
                    .font(.caption)
                    .foregroundStyle(workout.published ? .green : .secondary)
                }
                .buttonStyle(.plain)
            }

            if let sections = workout.sections, !sections.isEmpty {
                Text(sections.map { $0.section_type.displayName }.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
