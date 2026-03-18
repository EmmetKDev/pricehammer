import Foundation
import Supabase

final class WorkoutService {
    private let client = SupabaseConfig.client

    func fetchWorkouts(gymId: UUID) async throws -> [Workout] {
        return try await client
            .from("workouts")
            .select("*, sections:workout_sections(*)")
            .eq("gym_id", value: gymId.uuidString)
            .order("workout_date", ascending: false)
            .execute()
            .value
    }

    func fetchWorkout(workoutId: UUID) async throws -> Workout {
        return try await client
            .from("workouts")
            .select("*, sections:workout_sections(*)")
            .eq("id", value: workoutId.uuidString)
            .single()
            .execute()
            .value
    }

    func createWorkout(gymId: UUID, name: String, date: Date) async throws -> Workout {
        let dateStr = DateFormatter.isoDate.string(from: date)
        let data = WorkoutInsert(gym_id: gymId, workout_date: dateStr, name: name, published: false)
        return try await client
            .from("workouts")
            .insert(data)
            .select()
            .single()
            .execute()
            .value
    }

    func updateWorkout(workoutId: UUID, update: WorkoutUpdate) async throws {
        try await client
            .from("workouts")
            .update(update)
            .eq("id", value: workoutId.uuidString)
            .execute()
    }

    func deleteWorkout(workoutId: UUID) async throws {
        // Sections deleted via cascade
        try await client
            .from("workouts")
            .delete()
            .eq("id", value: workoutId.uuidString)
            .execute()
    }

    func publishWorkout(workoutId: UUID, published: Bool) async throws {
        try await client
            .from("workouts")
            .update(WorkoutUpdate(published: published))
            .eq("id", value: workoutId.uuidString)
            .execute()
    }

    func addSection(_ section: WorkoutSectionInsert) async throws -> WorkoutSection {
        return try await client
            .from("workout_sections")
            .insert(section)
            .select()
            .single()
            .execute()
            .value
    }

    func updateSection(sectionId: UUID, movements: [String], reps: String?, load: String?, timeCap: Int?) async throws {
        struct SectionUpdate: Encodable {
            let movements: [String]
            let reps: String?
            let load: String?
            let time_cap: Int?
        }
        try await client
            .from("workout_sections")
            .update(SectionUpdate(movements: movements, reps: reps, load: load, time_cap: timeCap))
            .eq("id", value: sectionId.uuidString)
            .execute()
    }

    func deleteSection(sectionId: UUID) async throws {
        try await client
            .from("workout_sections")
            .delete()
            .eq("id", value: sectionId.uuidString)
            .execute()
    }

    func logWorkout(_ log: WorkoutLogInsert) async throws -> WorkoutLog {
        return try await client
            .from("workout_logs")
            .insert(log)
            .select()
            .single()
            .execute()
            .value
    }

    func fetchLogs(workoutId: UUID) async throws -> [WorkoutLog] {
        return try await client
            .from("workout_logs")
            .select("*, profile:users(id, email, name, role, created_at)")
            .eq("workout_id", value: workoutId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func importFromText(gymId: UUID, text: String, date: Date) async throws -> Workout {
        // Parse structured text into a workout; basic line-by-line parsing
        let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let name = lines.first ?? "Imported Workout"
        let workout = try await createWorkout(gymId: gymId, name: name, date: date)

        // Treat remaining lines as a single metcon section
        if lines.count > 1 {
            let movements = Array(lines.dropFirst())
            let section = WorkoutSectionInsert(
                workout_id: workout.id,
                section_type: .metcon,
                movements: movements,
                reps: nil,
                load: nil,
                time_cap: nil
            )
            _ = try await addSection(section)
        }
        return try await fetchWorkout(workoutId: workout.id)
    }
}
