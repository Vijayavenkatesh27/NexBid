import SwiftUI

struct UserDashboardView: View {
    let user: AppUser
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    buyerHero

                    SectionTitle(title: "Featured Products", actionTitle: nil)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(viewModel.products.prefix(4)) { product in
                            NavigationLink {
                                ProductDetailView(product: product, viewModel: viewModel)
                            } label: {
                                ProductGridCard(product: product)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    SectionTitle(title: "Live Auctions", actionTitle: nil)

                    VStack(spacing: 12) {
                        ForEach(viewModel.auctions.prefix(2)) { auction in
                            NavigationLink {
                                AuctionDetailView(auction: auction, viewModel: viewModel)
                            } label: {
                                AuctionCompactCard(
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
            .navigationTitle("NexBid")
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

    private var buyerHero: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Hello, buyer")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.82))
                    Text("Find deals. Win bids.")
                        .font(.system(size: 31, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }

                Spacer()

                Image(systemName: "cart.fill.badge.plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AuthTheme.amber)
            }

            Text(user.email)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(1)

            HStack(spacing: 10) {
                NavigationLink {
                    ProductListContent(viewModel: viewModel)
                        .navigationTitle("Products")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.products.count)", subtitle: "Products")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AuctionListContent(viewModel: viewModel)
                        .navigationTitle("Live Auctions")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "\(viewModel.auctions.count)", subtitle: "Auctions")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AuctionListContent(viewModel: viewModel)
                        .navigationTitle("Live Bidding")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    MetricChip(title: "Live", subtitle: "Bidding")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [AuthTheme.navy, AuthTheme.blue, AuthTheme.sky],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct SectionTitle: View {
    let title: String
    let actionTitle: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(AuthTheme.ink)
            Spacer()
            if let actionTitle {
                Text(actionTitle)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuthTheme.orange)
            }
        }
    }
}

struct MetricChip: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline.weight(.bold))
            Text(subtitle)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.91, green: 0.96, blue: 1.00),
                    AuthTheme.surface,
                    Color.white
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 0) {
                LinearGradient(
                    colors: [AuthTheme.navy.opacity(0.18), AuthTheme.blue.opacity(0.06), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 230)

                Spacer()
            }
        }
        .ignoresSafeArea()
    }
}
