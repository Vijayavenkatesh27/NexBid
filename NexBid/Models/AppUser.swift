import Foundation

struct AppUser: Identifiable, Equatable {
    let id: String
    let email: String
    let role: UserRole
}

enum UserRole: String, CaseIterable, Identifiable {
    case user
    case supplier
    case admin

    var id: String { rawValue }

    var title: String {
        switch self {
        case .user:
            "User"
        case .supplier:
            "Supplier"
        case .admin:
            "Admin"
        }
    }

    static var signupRoles: [UserRole] {
        [.user, .supplier]
    }
}
