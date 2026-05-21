import SwiftUI

struct AdminUsersTab: View {
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        NavigationStack {
            AdminUsersContent(viewModel: viewModel)
                .navigationTitle("Accounts")
                .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}

struct AdminUsersContent: View {
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionTitle(title: "Users", actionTitle: nil)

                ForEach(viewModel.users) { account in
                    AdminAccountCard(
                        account: account,
                        primaryTitle: account.status == .blocked ? "Unblock" : "Block",
                        primaryIcon: account.status == .blocked ? "lock.open.fill" : "lock.fill",
                        primaryColor: account.status == .blocked ? .green : .red
                    ) {
                        viewModel.toggleUserBlock(account)
                    }
                }

                SectionTitle(title: "Suppliers", actionTitle: nil)

                ForEach(viewModel.suppliers) { account in
                    AdminSupplierAccountCard(account: account, viewModel: viewModel)
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct AdminAccountCard: View {
    let account: AdminAccount
    let primaryTitle: String
    let primaryIcon: String
    let primaryColor: Color
    let action: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: account.role == .supplier ? "storefront.fill" : "person.fill")
                .font(.headline)
                .foregroundStyle(AuthTheme.blue)
                .frame(width: 42, height: 42)
                .background(AuthTheme.blue.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 5) {
                Text(account.email)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                    .lineLimit(1)
                Text("\(account.role.title) • \(account.status.rawValue)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(action: action) {
                Label(primaryTitle, systemImage: primaryIcon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .frame(height: 40)
                    .background(primaryColor.gradient)
                    .clipShape(Capsule())
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct AdminSupplierAccountCard: View {
    let account: AdminAccount
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            AdminAccountCard(
                account: account,
                primaryTitle: account.status == .approved ? "Suspend" : "Approve",
                primaryIcon: account.status == .approved ? "pause.circle.fill" : "checkmark.seal.fill",
                primaryColor: account.status == .approved ? .red : .green
            ) {
                if account.status == .approved {
                    viewModel.suspendSupplier(account)
                } else {
                    viewModel.approveSupplier(account)
                }
            }
        }
    }
}
