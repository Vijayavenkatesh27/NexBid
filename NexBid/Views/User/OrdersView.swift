import SwiftUI

struct OrdersView: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if viewModel.orders.isEmpty {
                        EmptyStateView(
                            icon: "shippingbox",
                            title: "No orders yet",
                            subtitle: "Your placed orders will appear here."
                        )
                    } else {
                        ForEach(viewModel.orders) { order in
                            NavigationLink {
                                OrderDetailView(order: order)
                            } label: {
                                OrderRow(order: order)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
            .background(AppBackground())
            .navigationTitle("My Orders")
        }
    }
}

struct OrderRow: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(order.number)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                Spacer()
                Text(order.status)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.10))
                    .clipShape(Capsule())
            }

            Text("\(order.items.count) item(s) • \(order.paymentMethod.rawValue)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Delivery by \(order.estimatedDelivery.deliveryDateText)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthTheme.blue)

            Text(order.total.currencyText)
                .font(.title3.weight(.black))
                .foregroundStyle(AuthTheme.orange)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct OrderDetailView: View {
    let order: Order

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                DeliveryTrackingCard(order: order)

                SectionTitle(title: "Ordered Items", actionTitle: nil)

                ForEach(order.items) { item in
                    HStack(spacing: 12) {
                        RemoteProductImage(urlString: item.product.imageURL)
                            .frame(width: 68, height: 68)
                            .background(AuthTheme.fieldBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.product.title)
                                .font(.headline)
                                .foregroundStyle(AuthTheme.ink)
                                .lineLimit(2)
                            Text("Qty \(item.quantity)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(item.lineTotal.currencyText)
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(AuthTheme.orange)
                    }
                    .padding(14)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                VStack(spacing: 10) {
                    DetailLine(title: "Order ID", value: order.number)
                    DetailLine(title: "Payment", value: order.paymentMethod.rawValue)
                    DetailLine(title: "Total", value: order.total.currencyText)
                }
                .padding(18)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("Order Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 54, weight: .semibold))
                .foregroundStyle(AuthTheme.blue)
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(AuthTheme.ink)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
