import SwiftUI

struct AuctionListView: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        NavigationStack {
            AuctionListContent(viewModel: viewModel)
            .navigationTitle("Live Auctions")
        }
    }
}

struct AuctionListContent: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ForEach(viewModel.auctions) { auction in
                    NavigationLink {
                        AuctionDetailView(auction: auction, viewModel: viewModel)
                    } label: {
                        AuctionCard(
                            auction: auction,
                            timeLeft: viewModel.timeLeftText(for: auction)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct AuctionCard: View {
    let auction: AuctionItem
    let timeLeft: String

    var body: some View {
        HStack(spacing: 14) {
            RemoteProductImage(urlString: auction.imageURL)
                .frame(width: 78, height: 78)
                .background(AuthTheme.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(auction.title)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                    .lineLimit(2)
                Text(auction.supplier)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack {
                    Text(auction.currentBid.currencyText)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuthTheme.orange)
                    Text(timeLeft)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuthTheme.blue)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: AuthTheme.blue.opacity(0.08), radius: 14, x: 0, y: 8)
    }
}

struct AuctionCompactCard: View {
    let auction: AuctionItem
    let timeLeft: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(auction.title)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                Text("Highest bid \(auction.currentBid.currencyText)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.orange)
            }

            Spacer()

            Text(timeLeft)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(AuthTheme.blue)
                .clipShape(Capsule())
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
