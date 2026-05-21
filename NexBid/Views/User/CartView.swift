import SwiftUI

struct CartView: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if viewModel.cartItems.isEmpty {
                    EmptyStateView(
                        icon: "cart",
                        title: "Your cart is empty",
                        subtitle: "Add products from the marketplace to place an order."
                    )
                } else {
                    ForEach(viewModel.cartItems) { item in
                        CartItemRow(
                            item: item,
                            onIncrement: { viewModel.incrementCartItem(item) },
                            onDecrement: { viewModel.decrementCartItem(item) }
                        )
                    }

                    CartSummary(total: viewModel.cartTotal)

                    NavigationLink {
                        CheckoutView(viewModel: viewModel)
                    } label: {
                        Label("Proceed to Payment", systemImage: "creditcard.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(AuthTheme.orange.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("Cart")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CartItemRow: View {
    let item: CartItem
    let onIncrement: () -> Void
    let onDecrement: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            RemoteProductImage(urlString: item.product.imageURL)
                .frame(width: 78, height: 78)
                .background(AuthTheme.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                Text(item.product.title)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                    .lineLimit(2)

                Text(item.product.price.currencyText)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.orange)

                HStack(spacing: 12) {
                    Button(action: onDecrement) {
                        Image(systemName: "minus")
                    }

                    Text("\(item.quantity)")
                        .font(.headline)

                    Button(action: onIncrement) {
                        Image(systemName: "plus")
                    }
                }
                .foregroundStyle(AuthTheme.blue)
            }

            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct CartSummary: View {
    let total: Double

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Order Total")
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                Spacer()
                Text(total.currencyText)
                    .font(.title3.weight(.black))
                    .foregroundStyle(AuthTheme.orange)
            }

            HStack {
                Text("Delivery")
                Spacer()
                Text("Free")
                    .fontWeight(.bold)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
