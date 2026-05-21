import Combine
import SwiftUI

struct SupplierDashboardView: View {
    let user: AppUser
    let onSignOut: () -> Void
    @StateObject private var viewModel = SupplierViewModel.shared

    var body: some View {
        TabView {
            SupplierHomeView(user: user, viewModel: viewModel)
                .tabItem {
                    Label("Dashboard", systemImage: "chart.line.uptrend.xyaxis")
                }

            SupplierProductsView(viewModel: viewModel)
                .tabItem {
                    Label("Products", systemImage: "iphone.gen3")
                }

            SupplierAuctionsView(viewModel: viewModel)
                .tabItem {
                    Label("Auctions", systemImage: "timer.circle.fill")
                }

            SupplierOrdersView(viewModel: viewModel)
                .tabItem {
                    Label("Orders", systemImage: "truck.box.fill")
                }

            SupplierProfileView(user: user, viewModel: viewModel, onSignOut: onSignOut)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(AuthTheme.orange)
        .background(AppBackground())
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { date in
            viewModel.now = date
        }
    }
}

struct SupplierHomeView: View {
    let user: AppUser
    @ObservedObject var viewModel: SupplierViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    supplierHero

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SupplierMetricCard(title: "Products", value: "\(viewModel.products.count)", icon: "iphone.gen3", color: AuthTheme.blue)
                        SupplierMetricCard(title: "Auctions", value: "\(viewModel.activeAuctionCount)", icon: "timer.circle.fill", color: AuthTheme.orange)
                        SupplierMetricCard(title: "Orders", value: "\(viewModel.orders.count)", icon: "truck.box.fill", color: .green)
                        SupplierMetricCard(title: "Revenue", value: viewModel.totalRevenue.currencyText, icon: "chart.line.uptrend.xyaxis.circle.fill", color: AuthTheme.amber)
                    }

                    SectionTitle(title: "Quick Actions", actionTitle: nil)

                    VStack(spacing: 12) {
                        NavigationLink {
                            AddSupplierProductView(viewModel: viewModel)
                        } label: {
                            SupplierActionTile(title: "Add Product", icon: "plus.square.fill")
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            CreateSupplierAuctionView(viewModel: viewModel)
                        } label: {
                            SupplierActionTile(title: "Create Auction", icon: "megaphone.fill")
                        }
                        .buttonStyle(.plain)
                    }

                    if let latestProduct = viewModel.lastAddedProduct {
                        SectionTitle(title: "Latest Product", actionTitle: nil)
                        SupplierProductCard(
                            product: latestProduct,
                            onOutOfStock: { viewModel.markProductOutOfStock(latestProduct) },
                            onDelete: { viewModel.deleteProduct(latestProduct) }
                        )
                    }

                    if let latestAuction = viewModel.lastCreatedAuction {
                        SectionTitle(title: "Latest Auction", actionTitle: nil)
                        SupplierAuctionCard(
                            auction: latestAuction,
                            timeLeft: viewModel.timeLeftText(for: latestAuction)
                        )
                    }

                    if !viewModel.lowStockProducts.isEmpty {
                        SectionTitle(title: "Alerts", actionTitle: nil)

                        VStack(spacing: 10) {
                            ForEach(viewModel.lowStockProducts) { product in
                                SupplierAlertRow(
                                    icon: "exclamationmark.triangle.fill",
                                    title: product.name,
                                    detail: product.stock == 0 ? "Out of stock" : "Only \(product.stock) left"
                                )
                            }
                        }
                    }

                    SectionTitle(title: "Recent Orders", actionTitle: nil)

                    VStack(spacing: 12) {
                        ForEach(viewModel.orders.prefix(2)) { order in
                            SupplierOrderCard(order: order) { status in
                                viewModel.updateOrder(order, status: status)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(AppBackground())
            .navigationTitle("Supplier")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var supplierHero: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome, supplier")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.82))
                    Text("Manage listings. Ship faster.")
                        .font(.system(size: 29, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }

                Spacer()

                Image(systemName: "storefront.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AuthTheme.amber)
            }

            Text(user.email)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(1)

            HStack(spacing: 10) {
                NavigationLink {
                    SupplierProductsContent(
                        viewModel: viewModel,
                        products: viewModel.products.filter { $0.status == .active }
                    )
                    .navigationTitle("Active Products")
                    .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.activeProductCount)", subtitle: "Active")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    SupplierOrdersContent(
                        viewModel: viewModel,
                        orders: viewModel.orders.filter { $0.status != .delivered }
                    )
                    .navigationTitle("Pending Orders")
                    .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.pendingDeliveryCount)", subtitle: "Pending")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    SupplierAuctionsContent(
                        viewModel: viewModel,
                        auctions: viewModel.auctions.filter { $0.status == .live }
                    )
                    .navigationTitle("Live Auctions")
                    .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "Live", subtitle: "Auctions")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [AuthTheme.navy, AuthTheme.blue, AuthTheme.sky],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct SupplierMetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title3.weight(.bold))
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(0.12))
                .clipShape(Circle())

            Text(value)
                .font(.title3.weight(.black))
                .foregroundStyle(AuthTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: AuthTheme.blue.opacity(0.08), radius: 14, x: 0, y: 8)
    }
}

struct SupplierActionTile: View {
    let title: String
    let icon: String

    var body: some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(AuthTheme.orange.gradient)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(Rectangle())
    }
}

struct SupplierAlertRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(AuthTheme.orange)
                .frame(width: 34, height: 34)
                .background(AuthTheme.orange.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                Text(detail)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
