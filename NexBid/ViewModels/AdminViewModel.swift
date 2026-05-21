import Combine
import Foundation

@MainActor
final class AdminViewModel: ObservableObject {
    @Published var users: [AdminAccount] = [
        AdminAccount(email: "buyer@nexbid.com", role: .user, status: .active),
        AdminAccount(email: "vijay@user.com", role: .user, status: .active),
        AdminAccount(email: "demo.user@nexbid.com", role: .user, status: .blocked)
    ]

    @Published var suppliers: [AdminAccount] = [
        AdminAccount(email: "supply@gmail.com", role: .supplier, status: .approved),
        AdminAccount(email: "supplier@nexbid.com", role: .supplier, status: .pending),
        AdminAccount(email: "mobilekart@nexbid.com", role: .supplier, status: .suspended)
    ]

    @Published var now = Date()

    let marketplace = UserMarketplaceViewModel.shared
    let supplierStore = SupplierViewModel.shared

    var totalRevenue: Double {
        supplierStore.orders.reduce(0) { $0 + $1.total }
    }

    var pendingDeliveries: Int {
        supplierStore.orders.filter { $0.status != .delivered }.count
    }

    var liveAuctions: [SupplierAuction] {
        supplierStore.auctions.filter { $0.status == .live }
    }

    var reports: [AdminReportItem] {
        [
            AdminReportItem(title: "Revenue", value: totalRevenue.currencyText, icon: "chart.line.uptrend.xyaxis.circle.fill"),
            AdminReportItem(title: "Users", value: "\(users.count)", icon: "person.2.fill"),
            AdminReportItem(title: "Suppliers", value: "\(suppliers.count)", icon: "storefront.fill"),
            AdminReportItem(title: "Products", value: "\(supplierStore.products.count)", icon: "iphone.gen3"),
            AdminReportItem(title: "Pending Review", value: "\(supplierStore.pendingProductCount)", icon: "checkmark.seal.fill"),
            AdminReportItem(title: "Live Auctions", value: "\(liveAuctions.count)", icon: "timer.circle.fill"),
            AdminReportItem(title: "Pending Delivery", value: "\(pendingDeliveries)", icon: "truck.box.fill")
        ]
    }

    func toggleUserBlock(_ account: AdminAccount) {
        guard let index = users.firstIndex(where: { $0.id == account.id }) else { return }
        users[index].status = users[index].status == .blocked ? .active : .blocked
    }

    func approveSupplier(_ account: AdminAccount) {
        guard let index = suppliers.firstIndex(where: { $0.id == account.id }) else { return }
        suppliers[index].status = .approved
    }

    func suspendSupplier(_ account: AdminAccount) {
        guard let index = suppliers.firstIndex(where: { $0.id == account.id }) else { return }
        suppliers[index].status = .suspended
    }

    func removeProduct(_ product: SupplierProduct) {
        supplierStore.deleteProduct(product)
    }

    func approveProduct(_ product: SupplierProduct) {
        supplierStore.approveProduct(product)
    }

    func rejectProduct(_ product: SupplierProduct) {
        supplierStore.rejectProduct(product)
    }

    func closeAuction(_ auction: SupplierAuction) {
        supplierStore.closeAuction(auction)
    }

    func updateOrder(_ order: SupplierOrder, status: SupplierOrderStatus) {
        supplierStore.updateOrder(order, status: status)
    }

    func timeLeftText(for auction: SupplierAuction) -> String {
        supplierStore.now = now
        return supplierStore.timeLeftText(for: auction)
    }
}
