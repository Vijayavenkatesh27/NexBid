import Combine
import SwiftUI

struct UserHomeView: View {
    let user: AppUser
    let onSignOut: () -> Void
    @StateObject private var viewModel = UserMarketplaceViewModel.shared

    var body: some View {
        TabView {
            UserDashboardView(user: user, viewModel: viewModel)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            ProductListView(viewModel: viewModel)
                .tabItem {
                    Label("Products", systemImage: "bag.fill")
                }

            AuctionListView(viewModel: viewModel)
                .tabItem {
                    Label("Auctions", systemImage: "hammer.fill")
                }

            OrdersView(viewModel: viewModel)
                .tabItem {
                    Label("Orders", systemImage: "shippingbox.fill")
                }

            UserProfileView(user: user, viewModel: viewModel, onSignOut: onSignOut)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .tint(AuthTheme.orange)
        .background(AppBackground())
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { date in
            viewModel.now = date
        }
    }
}
