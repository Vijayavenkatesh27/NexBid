import SwiftUI

struct SupplierAuctionsView: View {
    @ObservedObject var viewModel: SupplierViewModel

    var body: some View {
        NavigationStack {
            SupplierAuctionsContent(viewModel: viewModel)
            .navigationTitle("My Auctions")
        }
    }
}

struct SupplierAuctionsContent: View {
    @ObservedObject var viewModel: SupplierViewModel
    var auctions: [SupplierAuction]? = nil

    private var visibleAuctions: [SupplierAuction] {
        auctions ?? viewModel.auctions
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                NavigationLink {
                    CreateSupplierAuctionView(viewModel: viewModel)
                } label: {
                    Label("Create Live Auction", systemImage: "megaphone.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AuthTheme.orange.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                if visibleAuctions.isEmpty {
                    EmptyStateView(icon: "timer", title: "No auctions", subtitle: "Create auctions to start live bidding.")
                } else {
                    ForEach(visibleAuctions) { auction in
                        NavigationLink {
                            SupplierAuctionDetailView(auction: auction, viewModel: viewModel)
                        } label: {
                            SupplierAuctionCard(
                                auction: auction,
                                timeLeft: viewModel.timeLeftText(for: auction)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct CreateSupplierAuctionView: View {
    @ObservedObject var viewModel: SupplierViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                RemoteProductImage(urlString: viewModel.auctionImageURL.isEmpty ? SupplierProduct.defaultImageURL : viewModel.auctionImageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 190)
                    .background(AuthTheme.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                SectionTitle(title: "Auction Setup", actionTitle: nil)

                VStack(spacing: 12) {
                    SupplierTextField(title: "Auction title", icon: "tag.circle.fill", text: $viewModel.auctionTitle)
                    SupplierTextField(title: "Image URL", icon: "photo.fill", text: $viewModel.auctionImageURL)

                    HStack(spacing: 12) {
                        SupplierTextField(title: "Starting bid", icon: "indianrupeesign.circle.fill", text: $viewModel.startingBid, keyboardType: .decimalPad)
                        SupplierTextField(title: "Bid step", icon: "arrow.up.circle.fill", text: $viewModel.bidIncrement, keyboardType: .decimalPad)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Auction duration: \(Int(viewModel.auctionHours)) hours")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(AuthTheme.ink)
                        Slider(value: $viewModel.auctionHours, in: 1...24, step: 1)
                            .tint(AuthTheme.orange)
                    }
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
                    viewModel.createAuction()
                    if viewModel.message?.contains("success") == true {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            dismiss()
                        }
                    }
                } label: {
                    Label("Start Auction", systemImage: "play.circle.fill")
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
        .navigationTitle("Create Auction")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.clearMessage()
        }
    }
}

struct SupplierAuctionCard: View {
    let auction: SupplierAuction
    let timeLeft: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RemoteProductImage(urlString: auction.imageURL)
                .frame(width: 82, height: 82)
                .background(AuthTheme.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                Text(auction.title)
                    .font(.headline)
                    .foregroundStyle(AuthTheme.ink)
                    .lineLimit(2)

                Text(auction.status.rawValue)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(auction.status == .live ? .green : .secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background((auction.status == .live ? Color.green : Color.gray).opacity(0.10))
                    .clipShape(Capsule())

                HStack {
                    Text(auction.currentBid.currencyText)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuthTheme.orange)
                    Text(timeLeft)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AuthTheme.blue)
                }

                Text("\(auction.bidHistory.count) bid(s)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text("Start \(auction.startingBid.currencyText) • Step \(auction.bidIncrement.currencyText)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct SupplierAuctionDetailView: View {
    let auction: SupplierAuction
    @ObservedObject var viewModel: SupplierViewModel

    private var currentAuction: SupplierAuction {
        viewModel.auctions.first { $0.id == auction.id } ?? auction
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                RemoteProductImage(urlString: currentAuction.imageURL)
                    .frame(maxWidth: .infinity)
                    .frame(height: 230)
                    .background(AuthTheme.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                Text(currentAuction.title)
                    .font(.largeTitle.weight(.black))
                    .foregroundStyle(AuthTheme.ink)

                HStack(spacing: 12) {
                    BidInfoTile(title: "Current Bid", value: currentAuction.currentBid.currencyText)
                    BidInfoTile(title: "Ends In", value: viewModel.timeLeftText(for: currentAuction))
                }

                HStack(spacing: 12) {
                    BidInfoTile(title: "Start Bid", value: currentAuction.startingBid.currencyText)
                    BidInfoTile(title: "Bid Step", value: currentAuction.bidIncrement.currencyText)
                }

                if currentAuction.status == .live {
                    Button {
                        viewModel.closeAuction(currentAuction)
                    } label: {
                        Label("Close Auction", systemImage: "xmark.seal.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.red.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }

                SectionTitle(title: "Bid History", actionTitle: nil)

                VStack(spacing: 10) {
                    if currentAuction.bidHistory.isEmpty {
                        EmptyStateView(icon: "hammer", title: "No bids yet", subtitle: "Bids will appear here once buyers participate.")
                    } else {
                        ForEach(currentAuction.bidHistory.sorted(by: { $0.amount > $1.amount })) { bid in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(bid.bidderName)
                                        .font(.headline)
                                        .foregroundStyle(AuthTheme.ink)
                                    Text(bid.createdAt.deliveryDateText)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text(bid.amount.currencyText)
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(AuthTheme.orange)
                            }
                            .padding(14)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("Auction Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
