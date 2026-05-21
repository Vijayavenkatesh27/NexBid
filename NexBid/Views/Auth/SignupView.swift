import SwiftUI

struct SignupView: View {
    @EnvironmentObject private var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var selectedRole: UserRole = .user

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    AuthBrandHeader(
                        title: "Start your marketplace journey.",
                        subtitle: "Create a buyer or supplier account. Admin access is assigned securely from Firestore."
                    )

                    AuthCard {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Signup")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(AuthTheme.ink)
                            Text("Choose the account type for your workflow")
                                .font(.subheadline)
                                .foregroundStyle(AuthTheme.ink.opacity(0.72))
                        }

                        AuthTextField(
                            title: "Email address",
                            systemImage: "envelope.fill",
                            text: $email,
                            keyboardType: .emailAddress,
                            textContentType: .emailAddress
                        )

                        AuthSecureField(title: "Password", text: $password)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Account role")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AuthTheme.ink.opacity(0.78))

                            HStack(spacing: 10) {
                                ForEach(UserRole.signupRoles) { role in
                                    Button {
                                        selectedRole = role
                                    } label: {
                                        RoleChip(role: role, isSelected: selectedRole == role)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        if let errorMessage = viewModel.errorMessage {
                            ErrorBanner(message: errorMessage)
                        }

                        GradientButton(
                            title: "Create Account",
                            systemImage: "checkmark.circle.fill",
                            isLoading: viewModel.isLoading
                        ) {
                            Task {
                                await viewModel.signUp(
                                    email: email,
                                    password: password,
                                    role: selectedRole
                                )
                            }
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 22)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("Signup")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(AuthTheme.blue, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        SignupView()
            .environmentObject(AuthViewModel())
    }
}
