import SwiftUI

enum AuthTheme {
    static let ink = Color(red: 0.06, green: 0.10, blue: 0.18)
    static let navy = Color(red: 0.01, green: 0.07, blue: 0.18)
    static let blue = Color(red: 0.04, green: 0.22, blue: 0.55)
    static let sky = Color(red: 0.00, green: 0.48, blue: 0.72)
    static let amber = Color(red: 1.00, green: 0.70, blue: 0.18)
    static let orange = Color(red: 0.96, green: 0.36, blue: 0.13)
    static let surface = Color(red: 0.95, green: 0.98, blue: 1.00)
    static let card = Color(red: 1.00, green: 1.00, blue: 0.99)
    static let fieldBackground = Color(red: 0.94, green: 0.97, blue: 1.00)
    static let divider = Color(red: 0.83, green: 0.88, blue: 0.94)
}

struct AuthTextField: View {
    let title: String
    let systemImage: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AuthTheme.blue.opacity(0.72))
                .frame(width: 22)

            TextField(title, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .font(.body.weight(.medium))
                .foregroundStyle(AuthTheme.ink)
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(AuthTheme.fieldBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AuthTheme.divider.opacity(0.75), lineWidth: 1)
        }
    }
}

struct AuthSecureField: View {
    let title: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AuthTheme.blue.opacity(0.72))
                .frame(width: 22)

            SecureField(title, text: $text)
                .textContentType(.password)
                .font(.body.weight(.medium))
                .foregroundStyle(AuthTheme.ink)
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(AuthTheme.fieldBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AuthTheme.divider.opacity(0.75), lineWidth: 1)
        }
    }
}

struct GradientButton: View {
    let title: String
    let systemImage: String
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .bold))
                    Text(title)
                        .font(.headline)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(LinearGradient(colors: [AuthTheme.orange, AuthTheme.amber], startPoint: .leading, endPoint: .trailing))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: AuthTheme.orange.opacity(0.26), radius: 18, x: 0, y: 10)
        }
        .disabled(isLoading)
        .buttonStyle(.plain)
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.red.opacity(0.18), lineWidth: 1)
        }
    }
}

struct RoleChip: View {
    let role: UserRole
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: role == .supplier ? "shippingbox.fill" : "person.fill")
            Text(role.title)
                .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(isSelected ? .white : AuthTheme.ink)
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .background {
            if isSelected {
                LinearGradient(colors: [AuthTheme.blue, AuthTheme.sky], startPoint: .topLeading, endPoint: .bottomTrailing)
            } else {
                AuthTheme.fieldBackground
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isSelected ? Color.clear : AuthTheme.blue.opacity(0.10), lineWidth: 1)
        }
    }
}

struct AuthBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AuthTheme.navy, AuthTheme.blue, Color(red: 0.02, green: 0.34, blue: 0.58)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack {
                LinearGradient(
                    colors: [Color.black.opacity(0.38), Color.black.opacity(0.12), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 360)
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer(minLength: 410)
                LinearGradient(
                    colors: [AuthTheme.surface, Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                    .frame(maxHeight: .infinity)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34))
            }
        }
        .ignoresSafeArea()
    }
}

struct AuthCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            content
        }
        .padding(20)
        .background(AuthTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AuthTheme.divider.opacity(0.65), lineWidth: 1)
        }
        .shadow(color: AuthTheme.blue.opacity(0.14), radius: 24, x: 0, y: 14)
    }
}

struct AuthBrandHeader: View {
    let title: String
    let subtitle: String
    var showsPills = true

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 12) {
                Text("NexBid")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: Color.black.opacity(0.55), radius: 8, x: 0, y: 3)

                Text("Deals + Auctions")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuthTheme.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AuthTheme.amber)
                    .clipShape(Capsule())

                Spacer()

                Image(systemName: "cart.fill.badge.plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .shadow(color: Color.black.opacity(0.50), radius: 8, x: 0, y: 3)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: Color.black.opacity(0.58), radius: 10, x: 0, y: 4)
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .shadow(color: Color.black.opacity(0.55), radius: 8, x: 0, y: 3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if showsPills {
                HStack(spacing: 10) {
                    AuthPill(icon: "bolt.fill", text: "Flash deals")
                    AuthPill(icon: "hammer.fill", text: "Live bids")
                }
            }
        }
    }
}

struct AuthPill: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.caption.weight(.bold))
        .foregroundStyle(.white)
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.16))
        .clipShape(Capsule())
    }
}
