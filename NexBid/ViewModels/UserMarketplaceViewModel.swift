import Combine
import Foundation

@MainActor
final class UserMarketplaceViewModel: ObservableObject {
    static let shared = UserMarketplaceViewModel()

    @Published var products: [Product] = Product.sampleProducts
    @Published var auctions: [AuctionItem] = AuctionItem.sampleAuctions
    @Published var cartItems: [CartItem] = []
    @Published var orders: [Order] = []
    @Published var bidAmount = ""
    @Published var bidMessage: String?
    @Published var now = Date()
    @Published var selectedPaymentMethod: PaymentMethod = .cashOnDelivery
    @Published var shippingAddress = ShippingAddress()

    var featuredProduct: Product? {
        products.first
    }

    var cartCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }

    var cartTotal: Double {
        cartItems.reduce(0) { $0 + $1.lineTotal }
    }

    func addToCart(_ product: Product) {
        if let index = cartItems.firstIndex(where: { $0.product.id == product.id }) {
            cartItems[index].quantity += 1
        } else {
            cartItems.append(CartItem(product: product, quantity: 1))
        }
    }

    func incrementCartItem(_ item: CartItem) {
        guard let index = cartItems.firstIndex(where: { $0.id == item.id }) else { return }
        cartItems[index].quantity += 1
    }

    func decrementCartItem(_ item: CartItem) {
        guard let index = cartItems.firstIndex(where: { $0.id == item.id }) else { return }

        if cartItems[index].quantity <= 1 {
            cartItems.remove(at: index)
        } else {
            cartItems[index].quantity -= 1
        }
    }

    var canPlaceOrder: Bool {
        !cartItems.isEmpty && selectedPaymentMethod.isAvailable && shippingAddress.isValid
    }

    func placeOrder() -> Order? {
        guard canPlaceOrder else { return nil }

        let order = Order(
            number: "NB\(Int(Date().timeIntervalSince1970))",
            items: cartItems,
            shippingAddress: shippingAddress,
            paymentMethod: selectedPaymentMethod,
            total: cartTotal,
            createdAt: Date(),
            estimatedDelivery: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date().addingTimeInterval(604800),
            status: "Order placed"
        )

        orders.insert(order, at: 0)
        cartItems.removeAll()
        return order
    }

    func placeBid(for auction: AuctionItem) {
        guard let amount = Double(bidAmount.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            bidMessage = "Enter a valid bid amount."
            return
        }

        let minimumBid = auction.currentBid + auction.minimumBidStep
        guard amount >= minimumBid else {
            bidMessage = "Bid must be at least \(minimumBid.currencyText)."
            return
        }

        guard let index = auctions.firstIndex(of: auction) else { return }
        let updatedAuction = AuctionItem(
            id: auction.id,
            title: auction.title,
            supplier: auction.supplier,
            description: auction.description,
            imageURL: auction.imageURL,
            currentBid: amount,
            minimumBidStep: auction.minimumBidStep,
            endsAt: auction.endsAt
        )

        auctions[index] = updatedAuction
        bidAmount = ""
        bidMessage = "Bid placed successfully."
    }

    func timeLeftText(for auction: AuctionItem) -> String {
        let seconds = max(Int(auction.endsAt.timeIntervalSince(now)), 0)
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remainingSeconds = seconds % 60
        return "\(hours)h \(minutes)m \(remainingSeconds)s"
    }

    func publishSupplierProduct(_ supplierProduct: SupplierProduct) {
        let product = Product(
            id: supplierProduct.id,
            title: supplierProduct.name,
            supplier: "NexBid Supplier",
            description: supplierProduct.description,
            price: supplierProduct.price,
            imageURL: supplierProduct.imageURL,
            category: supplierProduct.category,
            rating: 4.6
        )

        if let index = products.firstIndex(where: { $0.id == product.id }) {
            products[index] = product
        } else {
            products.insert(product, at: 0)
        }
    }

    func removeSupplierProduct(_ supplierProduct: SupplierProduct) {
        products.removeAll { $0.id == supplierProduct.id }
        cartItems.removeAll { $0.product.id == supplierProduct.id }
    }

    func publishSupplierAuction(_ supplierAuction: SupplierAuction) {
        let auction = AuctionItem(
            id: supplierAuction.id,
            title: supplierAuction.title,
            supplier: "NexBid Supplier",
            description: "Supplier-created live auction. Place a bid before the timer ends.",
            imageURL: supplierAuction.imageURL,
            currentBid: supplierAuction.currentBid,
            minimumBidStep: supplierAuction.bidIncrement,
            endsAt: supplierAuction.endsAt
        )

        if let index = auctions.firstIndex(where: { $0.id == auction.id }) {
            auctions[index] = auction
        } else {
            auctions.insert(auction, at: 0)
        }
    }

    func removeSupplierAuction(_ supplierAuction: SupplierAuction) {
        auctions.removeAll { $0.id == supplierAuction.id }
    }
}

extension Product {
    static let sampleProducts: [Product] = [
        Product(
            title: "iPhone 16 Pro Max",
            supplier: "NexBid Apple Store",
            description: "Latest flagship iPhone with pro camera system, titanium design, high refresh display, and all-day battery life.",
            price: 144900,
            imageURL: "https://images.unsplash.com/photo-1721332153370-56d7cc352d63?auto=format&fit=crop&w=520&q=70",
            category: "Electronics",
            rating: 4.9
        ),
        Product(
            title: "iPhone 16",
            supplier: "MobileKart Official",
            description: "Premium iPhone experience with fast performance, excellent camera quality, and reliable iOS updates.",
            price: 79900,
            imageURL: "https://images.unsplash.com/photo-1592750475338-74b7b21085ab?auto=format&fit=crop&w=520&q=70",
            category: "Mobiles",
            rating: 4.8
        ),
        Product(
            title: "iPhone 15 Pro",
            supplier: "TechNova Supplies",
            description: "Pro-grade iPhone with titanium finish, excellent camera system, and smooth everyday performance.",
            price: 119900,
            imageURL: "https://images.unsplash.com/photo-1695048133142-1a20484d2569?auto=format&fit=crop&w=520&q=70",
            category: "Mobiles",
            rating: 4.8
        ),
        Product(
            title: "Smart Watch Pro",
            supplier: "TechNova Supplies",
            description: "A clean, modern smartwatch with activity tracking, long battery life, and quick notifications for daily use.",
            price: 3499,
            imageURL: "https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=520&q=70",
            category: "Electronics",
            rating: 4.7
        ),
        Product(
            title: "Wireless Headphones",
            supplier: "SoundKart",
            description: "Comfortable over-ear headphones with rich sound, noise isolation, and foldable travel design.",
            price: 2199,
            imageURL: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=520&q=70",
            category: "Audio",
            rating: 4.5
        ),
        Product(
            title: "Urban Travel Backpack",
            supplier: "PackForge",
            description: "Durable everyday backpack with padded laptop storage, quick-access pockets, and water-resistant fabric.",
            price: 1499,
            imageURL: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=520&q=70",
            category: "Lifestyle",
            rating: 4.4
        ),
        Product(
            title: "Compact Desk Lamp",
            supplier: "HomeBright",
            description: "Adjustable LED desk lamp with soft light modes for study, work, and bedside use.",
            price: 899,
            imageURL: "https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=520&q=70",
            category: "Home",
            rating: 4.3
        )
    ]
}

extension AuctionItem {
    static let sampleAuctions: [AuctionItem] = [
        AuctionItem(
            title: "Limited Edition Sneakers",
            supplier: "StreetVault",
            description: "Collector-style sneakers in excellent condition, listed for a time-limited live auction.",
            imageURL: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=520&q=70",
            currentBid: 4200,
            minimumBidStep: 200,
            endsAt: Date().addingTimeInterval(7200)
        ),
        AuctionItem(
            title: "Refurbished Tablet",
            supplier: "GadgetLoop",
            description: "Certified refurbished tablet with warranty support and accessories included.",
            imageURL: "https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?auto=format&fit=crop&w=520&q=70",
            currentBid: 8100,
            minimumBidStep: 300,
            endsAt: Date().addingTimeInterval(12600)
        ),
        AuctionItem(
            title: "Premium Coffee Machine",
            supplier: "BrewNest",
            description: "Countertop espresso machine from verified supplier inventory.",
            imageURL: "https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=520&q=70",
            currentBid: 5600,
            minimumBidStep: 250,
            endsAt: Date().addingTimeInterval(5400)
        )
    ]
}
