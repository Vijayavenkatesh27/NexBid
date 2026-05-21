import SwiftUI

struct AdminOrdersTab: View {
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        NavigationStack {
            AdminOrdersContent(viewModel: viewModel)
                .navigationTitle("Orders")
                .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}

struct AdminOrdersContent: View {
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ForEach(viewModel.supplierStore.orders) { order in
                    AdminOrderTrackingCard(order: order) { status in
                        viewModel.updateOrder(order, status: status)
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct AdminOrderTrackingCard: View {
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
                    .foregroundStyle(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.10))
                    .clipShape(Capsule())
            }

            VStack(spacing: 10) {
                TrackingStep(title: "Order placed", subtitle: order.number, isDone: true)
                TrackingStep(title: "Packed", subtitle: order.status.rawValue, isDone: order.status != .placed)
                TrackingStep(title: "Shipped", subtitle: "Supplier handover", isDone: [.shipped, .outForDelivery, .delivered].contains(order.status))
                TrackingStep(title: "Out for delivery", subtitle: order.deliveryDate.deliveryDateText, isDone: [.outForDelivery, .delivered].contains(order.status))
                TrackingStep(title: "Delivered", subtitle: order.deliveryDate.deliveryDateText, isDone: order.status == .delivered)
            }
            .padding(12)
            .background(AuthTheme.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            DetailLine(title: "Item", value: "\(order.quantity)x \(order.itemName)")
            DetailLine(title: "Total", value: order.total.currencyText)
            DetailLine(title: "Address", value: order.customerAddress)

            Menu {
                ForEach(SupplierOrderStatus.allCases) { status in
                    Button(status.rawValue) {
                        onStatusChange(status)
                    }
                }
            } label: {
                Label("Update Delivery Status", systemImage: "shippingbox.and.arrow.forward.fill")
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
}

struct AdminReportsTab: View {
    let user: AppUser
    @ObservedObject var viewModel: AdminViewModel
    let onSignOut: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 72))
                            .foregroundStyle(AuthTheme.blue)

                        Text("Admin Reports")
                            .font(.title2.weight(.black))
                            .foregroundStyle(AuthTheme.ink)

                        Text(user.email)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(viewModel.reports) { report in
                            AdminMetricCard(report: report)
                        }
                    }

                    VStack(spacing: 12) {
                        DetailLine(title: "Blocked users", value: "\(viewModel.users.filter { $0.status == .blocked }.count)")
                        DetailLine(title: "Pending suppliers", value: "\(viewModel.suppliers.filter { $0.status == .pending }.count)")
                        DetailLine(title: "Low stock products", value: "\(viewModel.supplierStore.lowStockProducts.count)")
                        DetailLine(title: "COD orders", value: "\(viewModel.supplierStore.orders.filter { $0.paymentMethod == "Cash on Delivery" }.count)")
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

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
            .navigationTitle("Reports")
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}
