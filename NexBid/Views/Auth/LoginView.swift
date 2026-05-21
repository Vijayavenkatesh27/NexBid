import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var viewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AuthBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        AuthBrandHeader(
                            title: "Shop smarter.\nBid faster.",
                            subtitle: "One secure login for buyers, suppliers, and admins.",
                            showsPills: false
                        )

                        Spacer()
                            .frame(height: 28)

                        AuthCard {
                            HStack(alignment: .center, spacing: 12) {
                                Image(systemName: "person.badge.key.fill")
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(AuthTheme.blue)
                                    .frame(width: 44, height: 44)
                                    .background(AuthTheme.blue.opacity(0.10))
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Welcome back")
                                        .font(.title2.weight(.black))
                                        .foregroundStyle(AuthTheme.ink)
                                    Text("Sign in to continue to NexBid")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(AuthTheme.ink.opacity(0.72))
                                }
                            }

                            AuthTextField(
                                title: "Email address",
                                systemImage: "envelope.fill",
                                text: $email,
                                keyboardType: .emailAddress,
                                textContentType: .emailAddress
                            )

                            AuthSecureField(title: "Password", text: $password)

                            if let errorMessage = viewModel.errorMessage {
                                ErrorBanner(message: errorMessage)
                            }

                            GradientButton(
                                title: "Login",
                                systemImage: "arrow.right.circle.fill",
                                isLoading: viewModel.isLoading
                            ) {
                                Task {
                                    await viewModel.login(email: email, password: password)
                                }
                            }
                            .padding(.top, 4)

                            NavigationLink {
                                SignupView()
                                    .environmentObject(viewModel)
                            } label: {
                                HStack(spacing: 6) {
                                    Text("New to NexBid?")
                                        .foregroundStyle(AuthTheme.ink.opacity(0.74))
                                    Text("Create account")
                                        .fontWeight(.bold)
                                        .foregroundStyle(AuthTheme.orange)
                                }
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 4)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 58)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
