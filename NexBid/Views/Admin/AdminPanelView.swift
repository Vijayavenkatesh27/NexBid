import Combine
import SwiftUI

struct AdminPanelView: View {
    let user: AppUser
    let onSignOut: () -> Void
    @StateObject private var viewModel = AdminViewModel()

    var body: some View {
        TabView {
            AdminDashboardTab(user: user, viewModel: viewModel)
                .tabItem { Label("Dashboard", systemImage: "shield.lefthalf.filled") }

            AdminUsersTab(viewModel: viewModel)
                .tabItem { Label("Users", systemImage: "person.2.fill") }

            AdminMarketplaceTab(viewModel: viewModel)
                .tabItem { Label("Market", systemImage: "storefront.fill") }

            AdminOrdersTab(viewModel: viewModel)
                .tabItem { Label("Orders", systemImage: "truck.box.fill") }

            AdminReportsTab(user: user, viewModel: viewModel, onSignOut: onSignOut)
                .tabItem { Label("Reports", systemImage: "chart.pie.fill") }
        }
        .tint(AuthTheme.orange)
        .background(AppBackground())
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { date in
            viewModel.now = date
        }
    }
}

struct AdminDashboardTab: View {
    let user: AppUser
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    AdminHero(user: user, viewModel: viewModel)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(viewModel.reports) { report in
                            NavigationLink {
                                metricDestination(for: report)
                            } label: {
                                AdminMetricCard(report: report, showsChevron: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    SectionTitle(title: "Control Center", actionTitle: nil)

                    VStack(spacing: 12) {
                        NavigationLink {
                            AdminUsersContent(viewModel: viewModel)
                                .navigationTitle("User Control")
                        } label: {
                            AdminActionRow(icon: "person.2.badge.gearshape.fill", title: "Manage users", detail: "Block, unblock, and review accounts")
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AdminMarketplaceContent(viewModel: viewModel)
                                .navigationTitle("Marketplace Review")
                        } label: {
                            AdminActionRow(icon: "checkmark.seal.fill", title: "Review listings", detail: "Remove products or close live auctions")
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AdminOrdersContent(viewModel: viewModel)
                                .navigationTitle("Delivery Tracking")
                        } label: {
                            AdminActionRow(icon: "shippingbox.and.arrow.forward.fill", title: "Update deliveries", detail: "Move orders through fulfillment status")
                        }
                        .buttonStyle(.plain)
                    }

                    SectionTitle(title: "Live Auction Watch", actionTitle: nil)

                    ForEach(viewModel.liveAuctions.prefix(2)) { auction in
                        AdminAuctionWatchCard(auction: auction, timeLeft: viewModel.timeLeftText(for: auction)) {
                            viewModel.closeAuction(auction)
                        }
                    }
                }
                .padding(20)
            }
            .background(AppBackground())
            .navigationTitle("Admin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }

    @ViewBuilder
    private func metricDestination(for report: AdminReportItem) -> some View {
        switch report.title {
        case "Revenue":
            AdminReportsTab(user: user, viewModel: viewModel, onSignOut: {})
        case "Users":
            AdminUsersContent(viewModel: viewModel)
                .navigationTitle("Users")
        case "Suppliers":
            AdminUsersContent(viewModel: viewModel)
                .navigationTitle("Suppliers")
        case "Products":
            AdminMarketplaceContent(viewModel: viewModel)
                .navigationTitle("Products")
        case "Pending Review":
            AdminMarketplaceContent(viewModel: viewModel)
                .navigationTitle("Pending Review")
        case "Live Auctions":
            AdminMarketplaceContent(viewModel: viewModel)
                .navigationTitle("Live Auctions")
        case "Pending Delivery":
            AdminOrdersContent(viewModel: viewModel)
                .navigationTitle("Pending Delivery")
        default:
            AdminReportsTab(user: user, viewModel: viewModel, onSignOut: {})
        }
    }
}

struct AdminHero: View {
    let user: AppUser
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Marketplace admin")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.82))
                    Text("Control trust. Track growth.")
                        .font(.system(size: 29, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }

                Spacer()

                Image(systemName: "shield.checkered")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AuthTheme.amber)
            }

            Text(user.email)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.72))

            HStack(spacing: 10) {
                NavigationLink {
                    AdminUsersContent(viewModel: viewModel)
                        .navigationTitle("Users")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.users.count)", subtitle: "Users")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AdminUsersContent(viewModel: viewModel)
                        .navigationTitle("Suppliers")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.suppliers.count)", subtitle: "Suppliers")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AdminOrdersContent(viewModel: viewModel)
                        .navigationTitle("Pending Orders")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.pendingDeliveries)", subtitle: "Pending")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [AuthTheme.navy, AuthTheme.blue, AuthTheme.sky], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct AdminMetricCard: View {
    let report: AdminReportItem
    var showsChevron = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: report.icon)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AuthTheme.blue)
                    .frame(width: 38, height: 38)
                    .background(AuthTheme.blue.opacity(0.12))
                    .clipShape(Circle())

                Spacer()

                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
            }

            Text(report.value)
                .font(.title3.weight(.black))
                .foregroundStyle(AuthTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.70)

            Text(report.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(Rectangle())
    }
}

struct AdminActionRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(AuthTheme.orange.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
