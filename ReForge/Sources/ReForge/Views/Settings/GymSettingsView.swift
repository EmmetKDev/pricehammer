import SwiftUI
import PhotosUI

struct GymSettingsView: View {
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @EnvironmentObject private var authViewModel: AuthViewModel
    @StateObject private var viewModel = GymSettingsViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showBenchmarks = false
    @State private var showAnnouncement = false

    var body: some View {
        NavigationStack {
            Form {
                // Gym Profile
                Section("Gym Profile") {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        // Logo
                        HStack {
                            if let logoURL = dashboardVM.gym?.logo_url, let url = URL(string: logoURL) {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    Image(systemName: "building.2.fill")
                                        .foregroundStyle(.rfAccent)
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            } else {
                                Image(systemName: "building.2.fill")
                                    .font(.title)
                                    .foregroundStyle(.rfAccent)
                                    .frame(width: 60, height: 60)
                                    .background(Color.rfCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                Text("Change Logo")
                                    .foregroundStyle(.rfAccent)
                            }
                        }
                        .onChange(of: selectedPhoto) {
                            Task {
                                if let data = try? await selectedPhoto?.loadTransferable(type: Data.self) {
                                    await viewModel.uploadLogo(imageData: data)
                                }
                            }
                        }

                        TextField("Gym Name", text: $viewModel.gymName)
                        TextField("Location", text: $viewModel.gymLocation)

                        Button("Save Profile") {
                            Task { await viewModel.saveProfile() }
                        }
                        .disabled(viewModel.isSaving || viewModel.gymName.isBlank)
                    }
                }

                // Join Code
                Section {
                    if viewModel.joinCode.isEmpty {
                        Text("Join code is disabled")
                            .foregroundStyle(.secondary)
                    } else {
                        HStack {
                            Text(viewModel.joinCode)
                                .font(.title2.bold().monospaced())
                                .foregroundStyle(.rfAccent)
                            Spacer()
                            Button {
                                UIPasteboard.general.string = viewModel.joinCode
                            } label: {
                                Image(systemName: "doc.on.doc")
                                    .foregroundStyle(.rfAccent)
                            }
                        }
                    }

                    Button("Regenerate Join Code") {
                        Task { await viewModel.regenerateJoinCode() }
                    }

                    if !viewModel.joinCode.isEmpty {
                        Button("Disable Join Code", role: .destructive) {
                            Task { await viewModel.disableJoinCode() }
                        }
                    }
                } header: {
                    Text("Join Code")
                } footer: {
                    Text("Share this code with athletes to let them join your gym.")
                }

                // Announcements
                Section("Communications") {
                    Button {
                        showAnnouncement = true
                    } label: {
                        Label("Create Announcement", systemImage: "megaphone.fill")
                    }

                    NavigationLink {
                        BenchmarkRecordsView()
                            .environmentObject(dashboardVM)
                            .environmentObject(authViewModel)
                    } label: {
                        Label("Benchmark Records", systemImage: "trophy.fill")
                    }
                }

                // Account
                Section("Account") {
                    Button("Sign Out", role: .destructive) {
                        Task { await authViewModel.signOut() }
                    }
                }

                if let error = viewModel.error {
                    Section {
                        ErrorBanner(message: error) { viewModel.error = nil }
                            .listRowInsets(EdgeInsets())
                    }
                }

                if let success = viewModel.successMessage {
                    Section {
                        Label(success, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showAnnouncement) {
                AnnouncementSheet(gymName: dashboardVM.gym?.name ?? "Gym")
            }
            .task {
                if let gymId = dashboardVM.gym?.id {
                    await viewModel.load(gymId: gymId)
                }
            }
        }
    }
}

private struct AnnouncementSheet: View {
    let gymName: String
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var body = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Announcement") {
                    TextField("Title", text: $title)
                    TextEditor(text: $body)
                        .frame(minHeight: 100)
                }
                Section {
                    Text("Announcements will be broadcast to all \(gymName) athletes.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("New Announcement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        // Push notification delivery requires APNs setup
                        dismiss()
                    }
                    .disabled(title.isBlank || body.isBlank)
                }
            }
        }
    }
}
