import SwiftUI

struct UserProfileView: View {
    let user: AppUser
    @ObservedObject var viewModel: UserMarketplaceViewModel
    let onSignOut: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ProfileHeaderCard(
                        icon: "person.crop.circle.fill",
                        title: "NexBid Buyer",
                        email: user.email,
                        role: user.role.title
                    )

                    ProfileSection(title: "Account Summary") {
                        DetailLine(title: "Cart Items", value: "\(viewModel.cartCount)")
                        DetailLine(title: "Orders", value: "\(viewModel.orders.count)")
                        DetailLine(title: "Payment", value: "COD enabled")
                    }

                    ProfileSection(title: "Privacy & Security") {
                        ProfileActionRow(icon: "lock.shield.fill", title: "Privacy Settings", detail: "Manage account and data preferences")
                        ProfileActionRow(icon: "key.fill", title: "Password & Login", detail: "Protected by Firebase Authentication")
                        ProfileActionRow(icon: "bell.badge.fill", title: "Notifications", detail: "Order, auction, and deal alerts")
                    }

                    ProfileSection(title: "Help & Support") {
                        ProfileActionRow(icon: "questionmark.circle.fill", title: "Help Center", detail: "Get support for orders and bidding")
                        ProfileActionRow(icon: "doc.text.fill", title: "Terms & Policies", detail: "Marketplace rules and buyer safety")
                        ProfileActionRow(icon: "headphones.circle.fill", title: "Contact Support", detail: "Available for account and order issues")
                    }

                    Button(action: onSignOut) {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.red.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(20)
            }
            .background(AppBackground())
            .navigationTitle("Profile")
        }
    }
}

struct ProfileHeaderCard: View {
    let icon: String
    let title: String
    let email: String
    let role: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 72))
                .foregroundStyle(
                    LinearGradient(
                        colors: [AuthTheme.blue, AuthTheme.sky],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text(title)
                .font(.title2.weight(.black))
                .foregroundStyle(AuthTheme.ink)

            Text(email)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Text(role)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(AuthTheme.blue.gradient)
                .clipShape(Capsule())
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(AuthTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AuthTheme.divider.opacity(0.65), lineWidth: 1)
        }
    }
}

struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline)
                .foregroundStyle(AuthTheme.ink)

            VStack(spacing: 12) {
                content
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AuthTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AuthTheme.divider.opacity(0.60), lineWidth: 1)
        }
    }
}

struct ProfileActionRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(AuthTheme.blue)
                .frame(width: 38, height: 38)
                .background(AuthTheme.blue.opacity(0.10))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.ink)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}
