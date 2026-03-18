import SwiftUI

struct WorkoutBuilderView: View {
    var existingWorkout: Workout? = nil
    @EnvironmentObject private var dashboardVM: GymDashboardViewModel
    @StateObject private var viewModel = WorkoutBuilderViewModel()
    @Environment(\.dismiss) private var dismiss

    @State private var showSectionEditor = false
    @State private var showImportSheet = false
    @State private var importText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Workout Name", text: $viewModel.name)
                    DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
                }

                Section {
                    ForEach(viewModel.sections) { section in
                        SectionPreviewRow(section: section)
                    }
                    .onDelete { viewModel.removeSection(at: $0) }

                    Button {
                        showSectionEditor = true
                    } label: {
                        Label("Add Section", systemImage: "plus.circle")
                    }
                } header: {
                    Text("Sections")
                }

                Section {
                    Button {
                        showImportSheet = true
                    } label: {
                        Label("Import from Text", systemImage: "text.badge.plus")
                    }
                } header: {
                    Text("Import")
                }

                if let error = viewModel.error {
                    Section {
                        ErrorBanner(message: error) { viewModel.error = nil }
                            .listRowInsets(EdgeInsets())
                    }
                }
            }
            .navigationTitle(existingWorkout == nil ? "New Workout" : "Edit Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            if let gymId = dashboardVM.gym?.id {
                                await viewModel.saveWorkout(gymId: gymId)
                                if viewModel.savedWorkout != nil { dismiss() }
                            }
                        }
                    }
                    .disabled(!viewModel.isValid || viewModel.isSaving)
                }
            }
            .sheet(isPresented: $showSectionEditor) {
                WorkoutSectionEditorView(viewModel: viewModel, workoutId: existingWorkout?.id)
            }
            .sheet(isPresented: $showImportSheet) {
                NavigationStack {
                    Form {
                        Section("Paste workout text below. First line becomes the workout name.") {
                            TextEditor(text: $importText)
                                .frame(minHeight: 200)
                        }
                    }
                    .navigationTitle("Import Workout")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showImportSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Import") {
                                Task {
                                    if let gymId = dashboardVM.gym?.id {
                                        await viewModel.importText(gymId: gymId, text: importText)
                                        showImportSheet = false
                                        if viewModel.savedWorkout != nil { dismiss() }
                                    }
                                }
                            }
                            .disabled(importText.isBlank)
                        }
                    }
                }
            }
            .onAppear {
                if let workout = existingWorkout {
                    viewModel.loadExisting(workout: workout)
                }
            }
        }
    }
}

private struct SectionPreviewRow: View {
    let section: WorkoutSection

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: section.section_type.systemImage)
                    .foregroundStyle(.rfAccent)
                Text(section.section_type.displayName)
                    .font(.subheadline.bold())
                Spacer()
                if let timeCap = section.time_cap {
                    Text("\(timeCap) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if !section.movements.isEmpty {
                Text(section.movements.prefix(3).joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
    }
}
