import Foundation

struct AdminAccount: Identifiable, Equatable {
    let id = UUID()
    let email: String
    var role: UserRole
    var status: AdminAccountStatus
}

enum AdminAccountStatus: String, CaseIterable, Identifiable {
    case active = "Active"
    case blocked = "Blocked"
    case pending = "Pending"
    case approved = "Approved"
    case suspended = "Suspended"

    var id: String { rawValue }
}

struct AdminReportItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let icon: String
}
