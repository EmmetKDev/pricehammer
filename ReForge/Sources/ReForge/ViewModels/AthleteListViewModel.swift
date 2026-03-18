import Foundation

@MainActor
final class AthleteListViewModel: ObservableObject {
    @Published var members: [GymMember] = []
    @Published var searchText = ""
    @Published var isLoading = false
    @Published var error: String?

    private let athleteService = AthleteService()
    private var gymId: UUID?

    var filteredMembers: [GymMember] {
        guard !searchText.isEmpty else { return members }
        return members.filter {
            $0.profile?.name.localizedCaseInsensitiveContains(searchText) == true ||
            $0.profile?.email.localizedCaseInsensitiveContains(searchText) == true
        }
    }

    func load(gymId: UUID) async {
        self.gymId = gymId
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            members = try await athleteService.fetchMembers(gymId: gymId)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func removeMember(_ member: GymMember) async {
        do {
            try await athleteService.removeMember(memberId: member.id)
            members.removeAll { $0.id == member.id }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func changeRole(member: GymMember, role: UserRole) async {
        do {
            try await athleteService.changeRole(memberId: member.id, role: role)
            if let index = members.firstIndex(where: { $0.id == member.id }) {
                members[index].role = role
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}

@MainActor
final class AthleteDetailViewModel: ObservableObject {
    @Published var metrics: AthleteMetrics?
    @Published var recentLogs: [WorkoutLog] = []
    @Published var isLoading = false
    @Published var error: String?

    private let athleteService = AthleteService()

    func load(userId: UUID, gymId: UUID) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            async let metricsTask = athleteService.fetchMetrics(userId: userId, gymId: gymId)
            async let logsTask = athleteService.fetchRecentLogs(userId: userId)
            metrics = try await metricsTask
            recentLogs = try await logsTask
        } catch {
            self.error = error.localizedDescription
        }
    }
}
