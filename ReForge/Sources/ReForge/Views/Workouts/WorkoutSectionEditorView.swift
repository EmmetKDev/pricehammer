import SwiftUI

struct WorkoutSectionEditorView: View {
    @ObservedObject var viewModel: WorkoutBuilderViewModel
    var workoutId: UUID?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Section Type") {
                    Picker("Type", selection: $viewModel.draftSectionType) {
                        ForEach(SectionType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.systemImage)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Movements") {
                    ForEach(viewModel.draftMovements.indices, id: \.self) { index in
                        HStack {
                            TextField("e.g. 21 Pull-ups", text: $viewModel.draftMovements[index])
                            if viewModel.draftMovements.count > 1 {
                                Button {
                                    viewModel.draftMovements.remove(at: index)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Button {
                        viewModel.draftMovements.append("")
                    } label: {
                        Label("Add Movement", systemImage: "plus")
                    }
                }

                Section("Parameters (optional)") {
                    HStack {
                        Text("Reps")
                            .foregroundStyle(.secondary)
                            .frame(width: 70, alignment: .leading)
                        TextField("e.g. 21-15-9", text: $viewModel.draftReps)
                    }
                    HStack {
                        Text("Load")
                            .foregroundStyle(.secondary)
                            .frame(width: 70, alignment: .leading)
                        TextField("e.g. 135/95 lbs", text: $viewModel.draftLoad)
                    }
                    HStack {
                        Text("Time Cap")
                            .foregroundStyle(.secondary)
                            .frame(width: 70, alignment: .leading)
                        TextField("Minutes", text: $viewModel.draftTimeCap)
                            .keyboardType(.numberPad)
                    }
                }
            }
            .navigationTitle("Add Section")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        Task {
                            await viewModel.addDraftSection(workoutId: workoutId)
                            dismiss()
                        }
                    }
                    .disabled(viewModel.draftMovements.allSatisfy { $0.isBlank })
                }
            }
        }
    }
}
