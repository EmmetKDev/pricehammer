import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.rfAccent)
                    Text("ReForge")
                        .font(.largeTitle.bold())
                    Text("Gym Management Platform")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 48)

                // Form
                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .textFieldStyle(.roundedBorder)

                    if let error = authViewModel.error {
                        ErrorBanner(message: error) {
                            authViewModel.error = nil
                        }
                    }

                    Button {
                        Task { await authViewModel.signIn(email: email, password: password) }
                    } label: {
                        if authViewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        } else {
                            Text("Sign In").primaryButton()
                        }
                    }
                    .disabled(authViewModel.isLoading || email.isBlank || password.isBlank)
                }
                .padding(.horizontal, 24)

                Spacer()

                // Register link
                Button {
                    showRegister = true
                } label: {
                    Text("Don't have an account? ")
                        .foregroundStyle(.secondary) +
                    Text("Create one")
                        .foregroundStyle(.rfAccent)
                }
                .font(.subheadline)
                .padding(.bottom, 32)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showRegister) {
                RegisterView()
                    .environmentObject(authViewModel)
            }
        }
    }
}

#Preview {
    LoginView().environmentObject(AuthViewModel())
}
