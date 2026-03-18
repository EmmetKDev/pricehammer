import Foundation
import SwiftUI

@MainActor
final class GymSettingsViewModel: ObservableObject {
    @Published var gym: Gym?
    @Published var gymName = ""
    @Published var gymLocation = ""
    @Published var joinCode = ""
    @Published var isSaving = false
    @Published var isLoading = false
    @Published var error: String?
    @Published var successMessage: String?

    // Announcement draft
    @Published var announcementTitle = ""
    @Published var announcementBody = ""

    private let gymService = GymService()

    func load(gymId: UUID) async {
        isLoading = true
        defer { isLoading = false }
        do {
            gym = try await gymService.fetchGym(gymId: gymId)
            gymName = gym?.name ?? ""
            gymLocation = gym?.location ?? ""
            joinCode = gym?.join_code ?? ""
        } catch {
            self.error = error.localizedDescription
        }
    }

    func saveProfile() async {
        guard let gym else { return }
        isSaving = true
        error = nil
        defer { isSaving = false }
        do {
            let update = GymUpdate(name: gymName, location: gymLocation)
            try await gymService.updateGym(gymId: gym.id, update: update)
            self.gym?.name = gymName
            self.gym?.location = gymLocation
            successMessage = "Profile saved."
        } catch {
            self.error = error.localizedDescription
        }
    }

    func regenerateJoinCode() async {
        guard let gym else { return }
        do {
            joinCode = try await gymService.generateJoinCode(gymId: gym.id)
            self.gym?.join_code = joinCode
            successMessage = "Join code regenerated."
        } catch {
            self.error = error.localizedDescription
        }
    }

    func disableJoinCode() async {
        guard let gym else { return }
        do {
            try await gymService.disableJoinCode(gymId: gym.id)
            joinCode = ""
            self.gym?.join_code = nil
            successMessage = "Join code disabled."
        } catch {
            self.error = error.localizedDescription
        }
    }

    func uploadLogo(imageData: Data) async {
        guard let gym else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            let url = try await gymService.uploadLogo(gymId: gym.id, imageData: imageData)
            let update = GymUpdate(logo_url: url)
            try await gymService.updateGym(gymId: gym.id, update: update)
            self.gym?.logo_url = url
            successMessage = "Logo uploaded."
        } catch {
            self.error = error.localizedDescription
        }
    }
}
