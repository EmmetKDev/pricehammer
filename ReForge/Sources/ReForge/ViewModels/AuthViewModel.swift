import Foundation
import Supabase

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: Supabase.User?
    @Published var isLoading = false
    @Published var error: String?

    private let authService = AuthService()

    func checkSession() async {
        currentUser = authService.currentUser
        isAuthenticated = currentUser != nil
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            try await authService.signIn(email: email, password: password)
            currentUser = authService.currentUser
            isAuthenticated = true
        } catch {
            self.error = error.localizedDescription
        }
    }

    func signUp(email: String, password: String, name: String, role: UserRole) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            try await authService.signUp(email: email, password: password, name: name, role: role)
            currentUser = authService.currentUser
            isAuthenticated = currentUser != nil
        } catch {
            self.error = error.localizedDescription
        }
    }

    func signOut() async {
        do {
            try await authService.signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            self.error = error.localizedDescription
        }
    }
}
