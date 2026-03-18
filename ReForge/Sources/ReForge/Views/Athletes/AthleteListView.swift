import SwiftUI

struct AthleteListView: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var viewModel = AthleteListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    LoadingView()
                } else {
                    List {
                        if let error = viewModel.error {
                            ErrorBanner(message: error) { viewModel.error = nil }
                                .listRowInsets(EdgeInsets())
                        }

                        ForEach(viewModel.filteredMembers) { member in
                            NavigationLink {
                                AthleteDetailView(member: member)
                                    .environmentObject(dashboardVM)
                            } label: {
                                AthleteRow(member: member)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    Task { await viewModel.removeMember(member) }
                                } label: {
                                    Label("Remove", systemImage: "person.badge.minus")
                                }
                            }
                            .contextMenu {
                                ForEach(UserRole.allCases, id: \.self) { role in
                                    if role != member.role {
                                        Button {
                                            Task { await viewModel.changeRole(member: member, role: role) }
                                        } label: {
                                            Label("Set as \(role.displayName)", systemImage: role.systemImage)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .searchable(text: $viewModel.searchText, prompt: "Search athletes")
                    .refreshable {
                        if let gymId = dashboardVM.gym?.id {
                            await viewModel.load(gymId: gymId)
                        }
                    }
                }
            }
            .navigationTitle("Athletes")
            .task {
                if let gymId = dashboardVM.gym?.id {
                    await viewModel.load(gymId: gymId)
                }
            }
        }
    }
}

private struct AthleteRow: View {
    let member: GymMember

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.rfAccent.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay {
                    Text(member.profile?.name.prefix(1).uppercased() ?? "?")
                        .font(.headline)
                        .foregroundStyle(.rfAccent)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(member.profile?.name ?? "Unknown")
                    .font(.subheadline.bold())
                Text(member.profile?.email ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(member.role.displayName)
                .font(.caption)
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(roleColor(member.role))
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
    }

    private func roleColor(_ role: UserRole) -> Color {
        switch role {
        case .owner: return .rfAccent
        case .coach: return .blue
        case .athlete: return .secondary
        }
    }
}
