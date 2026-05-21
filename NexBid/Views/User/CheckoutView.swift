import SwiftUI

struct CheckoutView: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel
    @State private var placedOrder: Order?
    @State private var showOrderSuccess = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionTitle(title: "Delivery Address", actionTitle: nil)

                VStack(spacing: 12) {
                    AddressField(
                        title: "Full name",
                        systemImage: "person.fill",
                        text: $viewModel.shippingAddress.fullName
                    )
                    AddressField(
                        title: "Phone number",
                        systemImage: "phone.fill",
                        text: $viewModel.shippingAddress.phone,
                        keyboardType: .phonePad
                    )
                    AddressField(
                        title: "House, street, area",
                        systemImage: "house.fill",
                        text: $viewModel.shippingAddress.addressLine
                    )
                    HStack(spacing: 12) {
                        AddressField(
                            title: "City",
                            systemImage: "building.2.fill",
                            text: $viewModel.shippingAddress.city
                        )
                        AddressField(
                            title: "PIN",
                            systemImage: "mappin.circle.fill",
                            text: $viewModel.shippingAddress.pincode,
                            keyboardType: .numberPad
                        )
                    }
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                SectionTitle(title: "Payment Method", actionTitle: nil)

                VStack(spacing: 12) {
                    ForEach(PaymentMethod.allCases) { method in
                        PaymentMethodRow(
                            method: method,
                            isSelected: viewModel.selectedPaymentMethod == method
                        ) {
                            if method.isAvailable {
                                viewModel.selectedPaymentMethod = method
                            }
                        }
                    }
                }

                SectionTitle(title: "Order Summary", actionTitle: nil)

                VStack(spacing: 10) {
                    ForEach(viewModel.cartItems) { item in
                        HStack {
                            Text("\(item.quantity)x \(item.product.title)")
                                .lineLimit(1)
                            Spacer()
                            Text(item.lineTotal.currencyText)
                                .fontWeight(.bold)
                        }
                        .font(.subheadline)
                    }

                    Divider()

                    HStack {
                        Text("Total")
                            .font(.headline)
                        Spacer()
                        Text(viewModel.cartTotal.currencyText)
                            .font(.title3.weight(.black))
                            .foregroundStyle(AuthTheme.orange)
                    }
                }
                .padding(18)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                Button {
                    if let order = viewModel.placeOrder() {
                        placedOrder = order
                        showOrderSuccess = true
                    }
                } label: {
                    Label("Place Order", systemImage: "checkmark.seal.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AuthTheme.orange.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .disabled(!viewModel.canPlaceOrder)
                .opacity(viewModel.canPlaceOrder ? 1 : 0.55)
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showOrderSuccess) {
            if let placedOrder {
                OrderSuccessView(order: placedOrder)
            }
        }
    }
}

struct AddressField: View {
    let title: String
    let systemImage: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthTheme.blue)
                .frame(width: 22)

            TextField(title, text: $text)
                .textInputAutocapitalization(.words)
                .keyboardType(keyboardType)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 14)
        .frame(height: 52)
        .background(AuthTheme.fieldBackground)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(AuthTheme.blue.opacity(0.10), lineWidth: 1)
        )
    }
}

struct PaymentMethodRow: View {
    let method: PaymentMethod
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: method.icon)
                    .font(.title3)
                    .foregroundStyle(method.isAvailable ? AuthTheme.blue : .secondary)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 3) {
                    Text(method.rawValue)
                        .font(.headline)
                        .foregroundStyle(AuthTheme.ink)
                    Text(method.isAvailable ? "Available now" : "Coming soon")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(method.isAvailable ? .green : .secondary)
                }

                Spacer()

                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(isSelected ? AuthTheme.orange : .secondary)
            }
            .padding(16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!method.isAvailable)
    }
}

struct OrderSuccessView: View {
    let order: Order

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 74))
                .foregroundStyle(.green)

            Text("Order Placed")
                .font(.largeTitle.weight(.black))
                .foregroundStyle(AuthTheme.ink)

            VStack(spacing: 10) {
                DetailLine(title: "Order ID", value: order.number)
                DetailLine(title: "Payment", value: order.paymentMethod.rawValue)
                DetailLine(title: "Total", value: order.total.currencyText)
                DetailLine(title: "Status", value: order.status)
                DetailLine(title: "Delivery", value: order.estimatedDelivery.deliveryDateText)
            }
            .padding(18)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            DeliveryTrackingCard(order: order)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackground())
        .navigationTitle("Order Details")
    }
}

struct DeliveryTrackingCard: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Delivery Tracking")
                .font(.headline)
                .foregroundStyle(AuthTheme.ink)

            VStack(spacing: 14) {
                TrackingStep(title: "Order placed", subtitle: order.createdAt.deliveryDateText, isDone: true)
                TrackingStep(title: "Packed by supplier", subtitle: "Expected tomorrow", isDone: false)
                TrackingStep(title: "Out for delivery", subtitle: "Before delivery date", isDone: false)
                TrackingStep(title: "Delivered", subtitle: order.estimatedDelivery.deliveryDateText, isDone: false)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Text(order.shippingAddress.fullName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.ink)
                Text(order.shippingAddress.displayText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(order.shippingAddress.phone)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct TrackingStep: View {
    let title: String
    let subtitle: String
    let isDone: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .font(.headline)
                .foregroundStyle(isDone ? .green : AuthTheme.blue.opacity(0.35))
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

struct DetailLine: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.bold)
                .foregroundStyle(AuthTheme.ink)
        }
        .font(.subheadline)
    }
}

extension Date {
    var deliveryDateText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
}
