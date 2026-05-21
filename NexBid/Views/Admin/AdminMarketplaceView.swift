import SwiftUI

struct AdminMarketplaceTab: View {
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        NavigationStack {
            AdminMarketplaceContent(viewModel: viewModel)
                .navigationTitle("Marketplace")
                .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}

struct AdminMarketplaceContent: View {
    @ObservedObject var viewModel: AdminViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionTitle(title: "Product Review", actionTitle: nil)

                ForEach(viewModel.supplierStore.products) { product in
                    AdminProductReviewCard(
                        product: product,
                        onApprove: { viewModel.approveProduct(product) },
                        onReject: { viewModel.rejectProduct(product) },
                        onRemove: { viewModel.removeProduct(product) }
                    )
                }

                SectionTitle(title: "Auction Monitoring", actionTitle: nil)

                ForEach(viewModel.supplierStore.auctions) { auction in
                    AdminAuctionWatchCard(auction: auction, timeLeft: viewModel.timeLeftText(for: auction)) {
                        viewModel.closeAuction(auction)
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct AdminProductReviewCard: View {
    let product: SupplierProduct
    let onApprove: () -> Void
    let onReject: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                RemoteProductImage(urlString: product.imageURL)
                    .frame(width: 82, height: 82)
                    .background(AuthTheme.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(product.name)
                        .font(.headline)
                        .foregroundStyle(AuthTheme.ink)
                        .lineLimit(2)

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
                }

                Spacer()
            }

            Text(product.status.rawValue)
                .font(.caption.weight(.bold))
                .foregroundStyle(statusColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(statusColor.opacity(0.12))
                .clipShape(Capsule())

            HStack(spacing: 10) {
                Button(action: onApprove) {
                    Label("Approve", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.green.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(product.status == .active || product.status == .outOfStock)
                .opacity(product.status == .active || product.status == .outOfStock ? 0.55 : 1)

                Button(action: onReject) {
                    Label("Reject", systemImage: "xmark.seal.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.red.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(product.status == .rejected)
                .opacity(product.status == .rejected ? 0.55 : 1)
            }

            Button(action: onRemove) {
                Label("Remove Listing", systemImage: "trash.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(Color.red.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var statusColor: Color {
        switch product.status {
        case .active:
            .green
        case .pending:
            AuthTheme.orange
        case .outOfStock, .rejected:
            .red
        }
    }
}

struct AdminAuctionWatchCard: View {
    let auction: SupplierAuction
    let timeLeft: String
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                RemoteProductImage(urlString: auction.imageURL)
                    .frame(width: 76, height: 76)
                    .background(AuthTheme.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(auction.title)
                        .font(.headline)
                        .foregroundStyle(AuthTheme.ink)
                        .lineLimit(2)
                    Text("\(auction.status.rawValue) • \(timeLeft)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuthTheme.blue)
                    Text("Highest \(auction.currentBid.currencyText)")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuthTheme.orange)
                }

                Spacer()
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Bid history")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.ink)

                if auction.bidHistory.isEmpty {
                    Text("No bids yet")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(auction.bidHistory.sorted(by: { $0.amount > $1.amount }).prefix(3)) { bid in
                        HStack {
                            Text(bid.bidderName)
                                .font(.caption.weight(.semibold))
                            Spacer()
                            Text(bid.amount.currencyText)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(AuthTheme.orange)
                        }
                    }
                }
            }
            .padding(12)
            .background(AuthTheme.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if auction.status == .live {
                Button(action: onClose) {
                    Label("Close Auction", systemImage: "xmark.seal.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color.red.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
