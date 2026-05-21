import SwiftUI

struct SupplierProductsView: View {
    @ObservedObject var viewModel: SupplierViewModel

    var body: some View {
        NavigationStack {
            SupplierProductsContent(viewModel: viewModel)
            .navigationTitle("My Products")
        }
    }
}

struct SupplierProductsContent: View {
    @ObservedObject var viewModel: SupplierViewModel
    var products: [SupplierProduct]? = nil

    private var visibleProducts: [SupplierProduct] {
        products ?? viewModel.products
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                NavigationLink {
                    AddSupplierProductView(viewModel: viewModel)
                } label: {
                    Label("Add New Product", systemImage: "plus.square.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AuthTheme.orange.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                if visibleProducts.isEmpty {
                    EmptyStateView(icon: "shippingbox", title: "No products", subtitle: "Products you add will appear here.")
                } else {
                    ForEach(visibleProducts) { product in
                        SupplierProductCard(
                            product: product,
                            onOutOfStock: { viewModel.markProductOutOfStock(product) },
                            onDelete: { viewModel.deleteProduct(product) }
                        )
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct AddSupplierProductView: View {
    @ObservedObject var viewModel: SupplierViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                RemoteProductImage(urlString: viewModel.productImageURL.isEmpty ? SupplierProduct.defaultImageURL : viewModel.productImageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 190)
                    .background(AuthTheme.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                SectionTitle(title: "Product Details", actionTitle: nil)

                VStack(spacing: 12) {
                    SupplierTextField(title: "Product name", icon: "tag.circle.fill", text: $viewModel.productName)
                    SupplierTextField(title: "Category", icon: "square.grid.2x2.fill", text: $viewModel.productCategory)

                    HStack(spacing: 12) {
                        SupplierTextField(title: "Price", icon: "indianrupeesign.circle.fill", text: $viewModel.productPrice, keyboardType: .decimalPad)
                        SupplierTextField(title: "Stock", icon: "number.circle.fill", text: $viewModel.productStock, keyboardType: .numberPad)
                    }

                    SupplierTextField(title: "Image URL", icon: "photo.fill", text: $viewModel.productImageURL)

                    TextField("Description", text: $viewModel.productDescription, axis: .vertical)
                        .lineLimit(4, reservesSpace: true)
                        .padding(14)
                        .background(AuthTheme.fieldBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                if let message = viewModel.message {
                    Text(message)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(message.contains("success") ? .green : .red)
                }

                Button {
                    viewModel.addProduct()
                    if viewModel.message?.contains("success") == true {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            dismiss()
                        }
                    }
                } label: {
                    Label("Save Product", systemImage: "checkmark.seal.fill")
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
        .navigationTitle("Add Product")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.clearMessage()
        }
    }
}

struct SupplierProductCard: View {
    let product: SupplierProduct
    let onOutOfStock: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RemoteProductImage(urlString: product.imageURL)
                .frame(width: 86, height: 86)
                .background(AuthTheme.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(product.name)
                        .font(.headline)
                        .foregroundStyle(AuthTheme.ink)
                        .lineLimit(2)
                    Spacer()
                }

                Text(product.category)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuthTheme.blue)

                Text(product.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                HStack {
                    Text(product.price.currencyText)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuthTheme.orange)
                    Text("Stock \(product.stock)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    Text(product.status.rawValue)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(product.status == .active ? .green : .red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background((product.status == .active ? Color.green : Color.red).opacity(0.10))
                        .clipShape(Capsule())

                    Menu {
                        Button("Mark out of stock", systemImage: "archivebox.fill", action: onOutOfStock)
                        Button("Delete product", systemImage: "trash.fill", role: .destructive, action: onDelete)
                    } label: {
                        Label("Manage", systemImage: "ellipsis.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AuthTheme.blue)
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct SupplierTextField: View {
    let title: String
    let icon: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuthTheme.blue)
                .frame(width: 22)

            TextField(title, text: $text)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.words)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 14)
        .frame(height: 52)
        .background(AuthTheme.fieldBackground)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
    }
}
