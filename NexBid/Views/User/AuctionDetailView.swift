import SwiftUI

struct AuctionDetailView: View {
    let auction: AuctionItem
    @ObservedObject var viewModel: UserMarketplaceViewModel

    private var currentAuction: AuctionItem {
        viewModel.auctions.first { $0.id == auction.id } ?? auction
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                RemoteProductImage(urlString: currentAuction.imageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 230)
                    .background(AuthTheme.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Live Auction")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuthTheme.blue)
                        .textCase(.uppercase)
                    Text(currentAuction.title)
                        .font(.largeTitle.weight(.black))
                        .foregroundStyle(AuthTheme.ink)
                    Text(currentAuction.description)
                        .font(.body)
                        .foregroundStyle(AuthTheme.ink.opacity(0.70))
                }

                HStack(spacing: 12) {
                    BidInfoTile(title: "Highest Bid", value: currentAuction.currentBid.currencyText)
                    BidInfoTile(title: "Ends In", value: viewModel.timeLeftText(for: currentAuction))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Place your bid")
                        .font(.headline)
                        .foregroundStyle(AuthTheme.ink)

                    TextField("Minimum \((currentAuction.currentBid + currentAuction.minimumBidStep).currencyText)", text: $viewModel.bidAmount)
                        .keyboardType(.decimalPad)
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(AuthTheme.fieldBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    if let bidMessage = viewModel.bidMessage {
                        Text(bidMessage)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(bidMessage.contains("success") ? .green : .red)
                    }

                    Button {
                        viewModel.placeBid(for: currentAuction)
                    } label: {
                        Label("Submit Bid", systemImage: "hammer.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(AuthTheme.orange.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(18)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("Bid Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct BidInfoTile: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.weight(.black))
                .foregroundStyle(AuthTheme.ink)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
