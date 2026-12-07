import Foundation

struct DashboardStatistics {
    var totalUsers: Int = 0
    var activeUsers: Int = 0
    var totalHours: Double = 0
    var averageHours: Double = 0
}

struct SchoolHours: Identifiable {
    let id = UUID()
    let school: String
    let hours: Double
}

struct RoleDistribution: Identifiable {
    let id = UUID()
    let role: UserRole
    let count: Int
}

struct DashboardAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let type: AlertType
    let timestamp: Date
    
    enum AlertType {
        case warning
        case info
        case error
    }
}

enum ReportType: String, CaseIterable, Identifiable {
    case userActivity = "Brukeraktivitet"
    case timeRegistration = "Timeregistrering"
    case schoolSummary = "Skoleoversikt"
    
    var id: String { rawValue }
    var title: String { rawValue }
} 