import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedRole: UserRole = .athlete

    private var passwordMismatch: Bool { !password.isEmpty && !confirmPassword.isEmpty && password != confirmPassword }
    private var isValid: Bool { !name.isBlank && !email.isBlank && password.count >= 6 && !passwordMismatch }

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Info") {
                    TextField("Full Name", text: $name)
                        .textContentType(.name)

                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                }

                Section("Password") {
                    SecureField("Password (min. 6 characters)", text: $password)
                        .textContentType(.newPassword)
                    SecureField("Confirm Password", text: $confirmPassword)
                        .textContentType(.newPassword)

                    if passwordMismatch {
                        Text("Passwords do not match")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }

                Section("Role") {
                    Picker("I am a...", selection: $selectedRole) {
                        ForEach(UserRole.allCases, id: \.self) { role in
                            Label(role.displayName, systemImage: role.systemImage)
                                .tag(role)
                        }
                    }
                    .pickerStyle(.inline)
                }

                if let error = authViewModel.error {
                    Section {
                        ErrorBanner(message: error) { authViewModel.error = nil }
                            .listRowInsets(EdgeInsets())
                    }
                }

                Section {
                    Button {
                        Task {
                            await authViewModel.signUp(
                                email: email,
                                password: password,
                                name: name,
                                role: selectedRole
                            )
                            if authViewModel.isAuthenticated { dismiss() }
                        }
                    } label: {
                        if authViewModel.isLoading {
                            ProgressView().frame(maxWidth: .infinity)
                        } else {
                            Text("Create Account").frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(!isValid || authViewModel.isLoading)
                }
            }
            .navigationTitle("Create Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    RegisterView().environmentObject(AuthViewModel())
}
