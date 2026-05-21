import Foundation

struct SupplierProduct: Identifiable, Equatable {
    let id: UUID
    var name: String
    var category: String
    var price: Double
    var stock: Int
    var description: String
    var imageURL: String
    var status: SupplierProductStatus

    init(
        id: UUID = UUID(),
        name: String,
        category: String,
        price: Double,
        stock: Int,
        description: String,
        imageURL: String,
        status: SupplierProductStatus = .active
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.price = price
        self.stock = stock
        self.description = description
        self.imageURL = imageURL
        self.status = status
    }
}

enum SupplierProductStatus: String, CaseIterable, Identifiable {
    case pending = "Pending review"
    case active = "Active"
    case outOfStock = "Out of stock"
    case rejected = "Rejected"

    var id: String { rawValue }
}

struct SupplierAuction: Identifiable, Equatable {
    let id: UUID
    var title: String
    var imageURL: String
    var startingBid: Double
    var currentBid: Double
    var bidIncrement: Double
    var endsAt: Date
    var status: SupplierAuctionStatus
    var bidHistory: [SupplierBid]

    init(
        id: UUID = UUID(),
        title: String,
        imageURL: String,
        startingBid: Double,
        currentBid: Double,
        bidIncrement: Double,
        endsAt: Date,
        status: SupplierAuctionStatus = .live,
        bidHistory: [SupplierBid] = []
    ) {
        self.id = id
        self.title = title
        self.imageURL = imageURL
        self.startingBid = startingBid
        self.currentBid = currentBid
        self.bidIncrement = bidIncrement
        self.endsAt = endsAt
        self.status = status
        self.bidHistory = bidHistory
    }
}

enum SupplierAuctionStatus: String, CaseIterable, Identifiable {
    case live = "Live"
    case scheduled = "Scheduled"
    case closed = "Closed"

    var id: String { rawValue }
}

struct SupplierBid: Identifiable, Equatable {
    let id = UUID()
    let bidderName: String
    let amount: Double
    let createdAt: Date
}

struct SupplierOrder: Identifiable, Equatable {
    let id = UUID()
    let number: String
    let customerName: String
    let customerAddress: String
    let itemName: String
    let quantity: Int
    let total: Double
    let paymentMethod: String
    let deliveryDate: Date
    var status: SupplierOrderStatus
}

enum SupplierOrderStatus: String, CaseIterable, Identifiable {
    case placed = "Order placed"
    case packed = "Packed"
    case shipped = "Shipped"
    case outForDelivery = "Out for delivery"
    case delivered = "Delivered"

    var id: String { rawValue }
}
