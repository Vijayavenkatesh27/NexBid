import SwiftUI

struct ProductDetailView: View {
    let product: Product
    @ObservedObject var viewModel: UserMarketplaceViewModel
    @State private var addedToCart = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                RemoteProductImage(urlString: product.imageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .background(
                        LinearGradient(
                            colors: [AuthTheme.fieldBackground, Color.white],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text(product.category)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuthTheme.blue)
                        .textCase(.uppercase)
                    Text(product.title)
                        .font(.largeTitle.weight(.black))
                        .foregroundStyle(AuthTheme.ink)
                    Text(product.supplier)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text(product.price.currencyText)
                        .font(.title.weight(.black))
                        .foregroundStyle(AuthTheme.orange)
                    Spacer()
                    Label(String(format: "%.1f Rating", product.rating), systemImage: "star.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AuthTheme.amber)
                }

                Text(product.description)
                    .font(.body)
                    .foregroundStyle(AuthTheme.ink.opacity(0.72))
                    .lineSpacing(4)

                Button {
                    viewModel.addToCart(product)
                    addedToCart = true
                } label: {
                    Label(addedToCart ? "Added to Cart" : "Add to Cart", systemImage: "cart.badge.plus")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AuthTheme.orange.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    CartView(viewModel: viewModel)
                } label: {
                    CartToolbarIcon(count: viewModel.cartCount)
                }
            }
        }
    }
}
