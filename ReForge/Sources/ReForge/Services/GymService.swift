import Foundation
import Supabase

final class GymService {
    private let client = SupabaseConfig.client

    func createGym(name: String, location: String?) async throws -> Gym {
        let data = GymInsert(name: name, location: location, join_code: Self.generateCode())
        return try await client
            .from("gyms")
            .insert(data)
            .select()
            .single()
            .execute()
            .value
    }

    func fetchGym(gymId: UUID) async throws -> Gym {
        return try await client
            .from("gyms")
            .select()
            .eq("id", value: gymId.uuidString)
            .single()
            .execute()
            .value
    }

    func fetchGymForMember(userId: UUID) async throws -> Gym? {
        let member: GymMember? = try? await client
            .from("gym_members")
            .select()
            .eq("user_id", value: userId.uuidString)
            .limit(1)
            .single()
            .execute()
            .value
        guard let member else { return nil }
        return try await fetchGym(gymId: member.gym_id)
    }

    func updateGym(gymId: UUID, update: GymUpdate) async throws {
        try await client
            .from("gyms")
            .update(update)
            .eq("id", value: gymId.uuidString)
            .execute()
    }

    func uploadLogo(gymId: UUID, imageData: Data) async throws -> String {
        let path = "\(gymId.uuidString)/logo.jpg"
        try await client.storage
            .from("gym-logos")
            .upload(
                path: path,
                file: imageData,
                options: FileOptions(contentType: "image/jpeg", upsert: true)
            )
        let url = try client.storage
            .from("gym-logos")
            .getPublicURL(path: path)
        return url.absoluteString
    }

    func generateJoinCode(gymId: UUID) async throws -> String {
        let code = Self.generateCode()
        try await client
            .from("gyms")
            .update(GymUpdate(join_code: code))
            .eq("id", value: gymId.uuidString)
            .execute()
        return code
    }

    func disableJoinCode(gymId: UUID) async throws {
        struct DisableCode: Encodable { let join_code: String? }
        try await client
            .from("gyms")
            .update(DisableCode(join_code: nil))
            .eq("id", value: gymId.uuidString)
            .execute()
    }

    func joinGymByCode(code: String, userId: UUID) async throws {
        let gym: Gym = try await client
            .from("gyms")
            .select()
            .eq("join_code", value: code.uppercased())
            .single()
            .execute()
            .value
        let member = GymMemberInsert(gym_id: gym.id, user_id: userId, role: .athlete)
        try await client
            .from("gym_members")
            .insert(member)
            .execute()
    }

    // MARK: - Private

    private static func generateCode() -> String {
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return String((0..<6).compactMap { _ in chars.randomElement() })
    }
}
