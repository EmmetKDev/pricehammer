import Foundation
import SwiftUI

@MainActor
final class WorkoutListViewModel: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var isLoading = false
    @Published var error: String?

    private let workoutService = WorkoutService()
    private var gymId: UUID?

    var groupedWorkouts: [(String, [Workout])] {
        let formatter = DateFormatter.isoDate
        let grouped = Dictionary(grouping: workouts) { formatter.string(from: $0.workout_date) }
        return grouped.sorted { $0.key > $1.key }
    }

    func load(gymId: UUID) async {
        self.gymId = gymId
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            workouts = try await workoutService.fetchWorkouts(gymId: gymId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func togglePublish(workout: Workout) async {
        do {
            try await workoutService.publishWorkout(workoutId: workout.id, published: !workout.published)
            if let index = workouts.firstIndex(where: { $0.id == workout.id }) {
                workouts[index].published.toggle()
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteWorkout(_ workout: Workout) async {
        do {
            try await workoutService.deleteWorkout(workoutId: workout.id)
            workouts.removeAll { $0.id == workout.id }
        } catch {
            self.error = error.localizedDescription
        }
    }
}

@MainActor
final class WorkoutBuilderViewModel: ObservableObject {
    @Published var name = ""
    @Published var date = Date()
    @Published var sections: [WorkoutSection] = []
    @Published var isSaving = false
    @Published var error: String?
    @Published var savedWorkout: Workout?

    // Section draft state
    @Published var draftSectionType: SectionType = .metcon
    @Published var draftMovements: [String] = [""]
    @Published var draftReps = ""
    @Published var draftLoad = ""
    @Published var draftTimeCap = ""

    private let workoutService = WorkoutService()

    var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    func loadExisting(workout: Workout) {
        name = workout.name
        date = workout.workout_date
        sections = workout.sections ?? []
    }

    func saveWorkout(gymId: UUID) async {
        guard isValid else { return }
        isSaving = true
        error = nil
        defer { isSaving = false }
        do {
            let workout = try await workoutService.createWorkout(gymId: gymId, name: name, date: date)
            for section in sections {
                let insert = WorkoutSectionInsert(
                    workout_id: workout.id,
                    section_type: section.section_type,
                    movements: section.movements,
                    reps: section.reps,
                    load: section.load,
                    time_cap: section.time_cap
                )
                _ = try await workoutService.addSection(insert)
            }
            savedWorkout = try await workoutService.fetchWorkout(workoutId: workout.id)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func addDraftSection(workoutId: UUID?) async {
        let movements = draftMovements.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !movements.isEmpty else { return }

        let newSection: WorkoutSection
        if let workoutId {
            let insert = WorkoutSectionInsert(
                workout_id: workoutId,
                section_type: draftSectionType,
                movements: movements,
                reps: draftReps.isEmpty ? nil : draftReps,
                load: draftLoad.isEmpty ? nil : draftLoad,
                time_cap: Int(draftTimeCap)
            )
            do {
                newSection = try await workoutService.addSection(insert)
            } catch {
                self.error = error.localizedDescription
                return
            }
        } else {
            newSection = WorkoutSection(
                id: UUID(),
                workout_id: UUID(),
                section_type: draftSectionType,
                movements: movements,
                reps: draftReps.isEmpty ? nil : draftReps,
                load: draftLoad.isEmpty ? nil : draftLoad,
                time_cap: Int(draftTimeCap)
            )
        }
        sections.append(newSection)
        resetDraft()
    }

    func removeSection(at offsets: IndexSet) {
        sections.remove(atOffsets: offsets)
    }

    func importText(gymId: UUID, text: String) async {
        isSaving = true
        error = nil
        defer { isSaving = false }
        do {
            savedWorkout = try await workoutService.importFromText(gymId: gymId, text: text, date: date)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func resetDraft() {
        draftSectionType = .metcon
        draftMovements = [""]
        draftReps = ""
        draftLoad = ""
        draftTimeCap = ""
    }
}
