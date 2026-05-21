import Combine
import Foundation

@MainActor
final class SupplierViewModel: ObservableObject {
    static let shared = SupplierViewModel()

    @Published var products: [SupplierProduct] = SupplierProduct.sampleProducts
    @Published var auctions: [SupplierAuction] = SupplierAuction.sampleAuctions
    @Published var orders: [SupplierOrder] = SupplierOrder.sampleOrders
    @Published var now = Date()

    @Published var productName = ""
    @Published var productCategory = "Mobiles"
    @Published var productPrice = ""
    @Published var productStock = ""
    @Published var productDescription = ""
    @Published var productImageURL = ""

    @Published var auctionTitle = ""
    @Published var auctionImageURL = ""
    @Published var startingBid = ""
    @Published var bidIncrement = ""
    @Published var auctionHours = 2.0

    @Published var message: String?
    @Published var lastAddedProduct: SupplierProduct?
    @Published var lastCreatedAuction: SupplierAuction?

    var activeProductCount: Int {
        products.filter { $0.status == .active }.count
    }

    var pendingProductCount: Int {
        products.filter { $0.status == .pending }.count
    }

    var activeAuctionCount: Int {
        auctions.filter { $0.status == .live }.count
    }

    var pendingDeliveryCount: Int {
        orders.filter { $0.status != .delivered }.count
    }

    var totalRevenue: Double {
        orders.reduce(0) { $0 + $1.total }
    }

    var lowStockProducts: [SupplierProduct] {
        products.filter { $0.stock <= 5 }
    }

    func addProduct() {
        guard
            !productName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let price = Double(productPrice),
            let stock = Int(productStock),
            !productDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            message = "Please enter valid product details."
            return
        }

        let image = productImageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let product = SupplierProduct(
            name: productName,
            category: productCategory,
            price: price,
            stock: stock,
            description: productDescription,
            imageURL: image.isEmpty ? SupplierProduct.defaultImageURL : image,
            status: stock > 0 ? .pending : .outOfStock
        )

        products.insert(product, at: 0)
        lastAddedProduct = product
        clearProductForm()
        message = "Product submitted for admin review."
    }

    func deleteProduct(_ product: SupplierProduct) {
        products.removeAll { $0.id == product.id }
        UserMarketplaceViewModel.shared.removeSupplierProduct(product)
    }

    func markProductOutOfStock(_ product: SupplierProduct) {
        guard let index = products.firstIndex(where: { $0.id == product.id }) else { return }
        products[index].stock = 0
        products[index].status = .outOfStock
        UserMarketplaceViewModel.shared.removeSupplierProduct(product)
    }

    func approveProduct(_ product: SupplierProduct) {
        guard let index = products.firstIndex(where: { $0.id == product.id }) else { return }
        products[index].status = products[index].stock > 0 ? .active : .outOfStock

        if products[index].status == .active {
            UserMarketplaceViewModel.shared.publishSupplierProduct(products[index])
        }
    }

    func rejectProduct(_ product: SupplierProduct) {
        guard let index = products.firstIndex(where: { $0.id == product.id }) else { return }
        products[index].status = .rejected
        UserMarketplaceViewModel.shared.removeSupplierProduct(product)
    }

    func createAuction() {
        guard
            !auctionTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let start = Double(startingBid),
            let increment = Double(bidIncrement),
            increment > 0
        else {
            message = "Please enter valid auction details."
            return
        }

        let image = auctionImageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let auction = SupplierAuction(
            title: auctionTitle,
            imageURL: image.isEmpty ? SupplierProduct.defaultImageURL : image,
            startingBid: start,
            currentBid: start,
            bidIncrement: increment,
            endsAt: Date().addingTimeInterval(auctionHours * 3600),
            status: .live,
            bidHistory: [
                SupplierBid(bidderName: "Buyer 104", amount: start, createdAt: Date())
            ]
        )

        auctions.insert(auction, at: 0)
        lastCreatedAuction = auction
        UserMarketplaceViewModel.shared.publishSupplierAuction(auction)
        clearAuctionForm()
        message = "Auction created successfully."
    }

    func closeAuction(_ auction: SupplierAuction) {
        guard let index = auctions.firstIndex(where: { $0.id == auction.id }) else { return }
        auctions[index].status = .closed
        UserMarketplaceViewModel.shared.removeSupplierAuction(auction)
    }

    func updateOrder(_ order: SupplierOrder, status: SupplierOrderStatus) {
        guard let index = orders.firstIndex(where: { $0.id == order.id }) else { return }
        orders[index].status = status
    }

    func timeLeftText(for auction: SupplierAuction) -> String {
        guard auction.status == .live else { return auction.status.rawValue }

        let seconds = max(Int(auction.endsAt.timeIntervalSince(now)), 0)
        if seconds == 0 { return "Ended" }

        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainingSeconds = seconds % 60
        return "\(hours)h \(minutes)m \(remainingSeconds)s"
    }

    private func clearProductForm() {
        productName = ""
        productCategory = "Mobiles"
        productPrice = ""
        productStock = ""
        productDescription = ""
        productImageURL = ""
    }

    private func clearAuctionForm() {
        auctionTitle = ""
        auctionImageURL = ""
        startingBid = ""
        bidIncrement = ""
        auctionHours = 2
    }

    func clearMessage() {
        message = nil
    }
}

extension SupplierProduct {
    static let defaultImageURL = "https://images.unsplash.com/photo-1592750475338-74b7b21085ab?auto=format&fit=crop&w=520&q=70"

    static let sampleProducts: [SupplierProduct] = [
        SupplierProduct(
            name: "iPhone 16 Pro Max",
            category: "Mobiles",
            price: 144900,
            stock: 8,
            description: "Latest flagship iPhone with pro camera system and premium titanium design.",
            imageURL: "https://images.unsplash.com/photo-1721332153370-56d7cc352d63?auto=format&fit=crop&w=520&q=70"
        ),
        SupplierProduct(
            name: "Wireless Headphones",
            category: "Audio",
            price: 2199,
            stock: 4,
            description: "Comfortable wireless headphones with deep bass and travel-ready design.",
            imageURL: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=520&q=70"
        ),
        SupplierProduct(
            name: "Smart Watch Pro",
            category: "Electronics",
            price: 3499,
            stock: 0,
            description: "Fitness and notification smartwatch with clean display and long battery life.",
            imageURL: "https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=520&q=70",
            status: .outOfStock
        )
    ]
}

extension SupplierAuction {
    static let sampleAuctions: [SupplierAuction] = [
        SupplierAuction(
            title: "Limited Edition Sneakers",
            imageURL: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=520&q=70",
            startingBid: 3500,
            currentBid: 4200,
            bidIncrement: 200,
            endsAt: Date().addingTimeInterval(7200),
            bidHistory: [
                SupplierBid(bidderName: "Buyer 018", amount: 3800, createdAt: Date().addingTimeInterval(-1800)),
                SupplierBid(bidderName: "Buyer 221", amount: 4200, createdAt: Date().addingTimeInterval(-600))
            ]
        ),
        SupplierAuction(
            title: "Refurbished Tablet",
            imageURL: "https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?auto=format&fit=crop&w=520&q=70",
            startingBid: 7000,
            currentBid: 8100,
            bidIncrement: 300,
            endsAt: Date().addingTimeInterval(12600),
            bidHistory: [
                SupplierBid(bidderName: "Buyer 504", amount: 8100, createdAt: Date().addingTimeInterval(-900))
            ]
        )
    ]
}

extension SupplierOrder {
    static let sampleOrders: [SupplierOrder] = [
        SupplierOrder(
            number: "NB200431",
            customerName: "Vijay Kumar",
            customerAddress: "Anna Nagar, Chennai - 600040",
            itemName: "iPhone 16 Pro Max",
            quantity: 1,
            total: 144900,
            paymentMethod: "Cash on Delivery",
            deliveryDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
            status: .placed
        ),
        SupplierOrder(
            number: "NB200432",
            customerName: "Priya S",
            customerAddress: "Whitefield, Bengaluru - 560066",
            itemName: "Wireless Headphones",
            quantity: 2,
            total: 4398,
            paymentMethod: "Cash on Delivery",
            deliveryDate: Calendar.current.date(byAdding: .day, value: 6, to: Date()) ?? Date(),
            status: .packed
        )
    ]
}
