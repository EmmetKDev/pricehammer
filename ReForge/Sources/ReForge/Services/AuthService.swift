import Foundation
import Supabase

final class AuthService {
    private let client = SupabaseConfig.client

    func signUp(email: String, password: String, name: String, role: UserRole) async throws {
        try await client.auth.signUp(
            email: email,
            password: password,
            data: [
                "name": .string(name),
                "role": .string(role.rawValue)
            ]
        )
    }

    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    var currentUser: Supabase.User? {
        client.auth.currentUser
    }

    var currentSession: Session? {
        client.auth.currentSession
    }
}
