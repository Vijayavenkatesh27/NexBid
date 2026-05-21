import SwiftUI

struct SupplierOrdersView: View {
    @ObservedObject var viewModel: SupplierViewModel

    var body: some View {
        NavigationStack {
            SupplierOrdersContent(viewModel: viewModel)
            .navigationTitle("Orders Received")
        }
    }
}

struct SupplierOrdersContent: View {
    @ObservedObject var viewModel: SupplierViewModel
    var orders: [SupplierOrder]? = nil

    private var visibleOrders: [SupplierOrder] {
        orders ?? viewModel.orders
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if visibleOrders.isEmpty {
                    EmptyStateView(icon: "truck.box", title: "No orders", subtitle: "Buyer orders will appear here.")
                } else {
                    ForEach(visibleOrders) { order in
                        SupplierOrderCard(order: order) { status in
                            viewModel.updateOrder(order, status: status)
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct SupplierOrderCard: View {
    let order: SupplierOrder
    let onStatusChange: (SupplierOrderStatus) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(order.number)
                        .font(.headline)
                        .foregroundStyle(AuthTheme.ink)
                    Text(order.customerName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(order.status.rawValue)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(statusColor.opacity(0.10))
                    .clipShape(Capsule())
            }

            VStack(alignment: .leading, spacing: 6) {
                DetailLine(title: "Item", value: "\(order.quantity)x \(order.itemName)")
                DetailLine(title: "Total", value: order.total.currencyText)
                DetailLine(title: "Payment", value: order.paymentMethod)
                DetailLine(title: "Delivery", value: order.deliveryDate.deliveryDateText)
            }

            Text(order.customerAddress)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Menu {
                ForEach(SupplierOrderStatus.allCases) { status in
                    Button(status.rawValue) {
                        onStatusChange(status)
                    }
                }
            } label: {
                Label("Update Status", systemImage: "shippingbox.and.arrow.forward.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(AuthTheme.blue.gradient)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var statusColor: Color {
        switch order.status {
        case .delivered:
            .green
        case .outForDelivery:
            AuthTheme.orange
        case .shipped:
            AuthTheme.blue
        case .packed:
            AuthTheme.amber
        case .placed:
            .secondary
        }
    }
}

struct SupplierProfileView: View {
    let user: AppUser
    @ObservedObject var viewModel: SupplierViewModel
    let onSignOut: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ProfileHeaderCard(
                        icon: "storefront.circle.fill",
                        title: "NexBid Supplier",
                        email: user.email,
                        role: user.role.title
                    )

                    ProfileSection(title: "Business Summary") {
                        DetailLine(title: "Business", value: "NexBid Partner Store")
                        DetailLine(title: "Listed Products", value: "\(viewModel.products.count)")
                        DetailLine(title: "Live Auctions", value: "\(viewModel.activeAuctionCount)")
                        DetailLine(title: "Pending Orders", value: "\(viewModel.pendingDeliveryCount)")
                    }

                    ProfileSection(title: "Privacy & Security") {
                        ProfileActionRow(icon: "lock.shield.fill", title: "Privacy Settings", detail: "Control business and account visibility")
                        ProfileActionRow(icon: "building.2.crop.circle.fill", title: "Business Verification", detail: "Manage supplier approval information")
                        ProfileActionRow(icon: "bell.badge.fill", title: "Notifications", detail: "New orders, bids, and stock alerts")
                    }

                    ProfileSection(title: "Help & Support") {
                        ProfileActionRow(icon: "questionmark.circle.fill", title: "Supplier Help Center", detail: "Support for products, auctions, and orders")
                        ProfileActionRow(icon: "doc.text.fill", title: "Seller Policies", detail: "Listing, delivery, and marketplace rules")
                        ProfileActionRow(icon: "headphones.circle.fill", title: "Contact Admin Support", detail: "Get help with account approval or listings")
                    }

                    Button(action: onSignOut) {
                        Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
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
            .navigationTitle("Supplier Profile")
        }
    }
}
