import Foundation

struct Product: Identifiable, Equatable {
    let id: UUID
    let title: String
    let supplier: String
    let description: String
    let price: Double
    let imageURL: String
    let category: String
    let rating: Double

    init(
        id: UUID = UUID(),
        title: String,
        supplier: String,
        description: String,
        price: Double,
        imageURL: String,
        category: String,
        rating: Double
    ) {
        self.id = id
        self.title = title
        self.supplier = supplier
        self.description = description
        self.price = price
        self.imageURL = imageURL
        self.category = category
        self.rating = rating
    }
}

struct AuctionItem: Identifiable, Equatable {
    let id: UUID
    let title: String
    let supplier: String
    let description: String
    let imageURL: String
    let currentBid: Double
    let minimumBidStep: Double
    let endsAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        supplier: String,
        description: String,
        imageURL: String,
        currentBid: Double,
        minimumBidStep: Double,
        endsAt: Date
    ) {
        self.id = id
        self.title = title
        self.supplier = supplier
        self.description = description
        self.imageURL = imageURL
        self.currentBid = currentBid
        self.minimumBidStep = minimumBidStep
        self.endsAt = endsAt
    }
}

struct CartItem: Identifiable, Equatable {
    let id = UUID()
    let product: Product
    var quantity: Int

    var lineTotal: Double {
        product.price * Double(quantity)
    }
}

struct Order: Identifiable, Equatable {
    let id = UUID()
    let number: String
    let items: [CartItem]
    let shippingAddress: ShippingAddress
    let paymentMethod: PaymentMethod
    let total: Double
    let createdAt: Date
    let estimatedDelivery: Date
    let status: String
}

struct ShippingAddress: Equatable {
    var fullName: String = ""
    var phone: String = ""
    var addressLine: String = ""
    var city: String = ""
    var pincode: String = ""

    var isValid: Bool {
        !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        phone.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10 &&
        !addressLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        pincode.trimmingCharacters(in: .whitespacesAndNewlines).count >= 5
    }

    var displayText: String {
        "\(addressLine), \(city) - \(pincode)"
    }
}

enum PaymentMethod: String, CaseIterable, Identifiable {
    case cashOnDelivery = "Cash on Delivery"
    case upi = "UPI"
    case card = "Card"

    var id: String { rawValue }

    var isAvailable: Bool {
        self == .cashOnDelivery
    }

    var icon: String {
        switch self {
        case .cashOnDelivery:
            "banknote.fill"
        case .upi:
            "qrcode"
        case .card:
            "creditcard.fill"
        }
    }
}

extension Double {
    var currencyText: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "INR"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "₹\(Int(self))"
    }
}
