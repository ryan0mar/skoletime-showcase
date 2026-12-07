import Foundation

enum UserRole: String, Codable {
    case administrator
    case schoolManagement
    case schoolAssistant
    
    var permissions: Set<Permission> {
        switch self {
        case .administrator:
            return Set(Permission.allCases)
        case .schoolManagement:
            return Set([
                .viewAllTimesheets,
                .approveTimesheets,
                .generateReports,
                .viewSchoolStatistics
            ])
        case .schoolAssistant:
            return Set([
                .registerTime,
                .viewOwnTimesheet,
                .editOwnTimesheet
            ])
        }
    }
}

enum Permission: String, Codable, CaseIterable {
    case registerTime
    case viewOwnTimesheet
    case editOwnTimesheet
    case viewAllTimesheets
    case approveTimesheets
    case generateReports
    case viewSchoolStatistics
    case manageUsers
    case manageSchools
    case manageSettings
}

extension CaseIterable where Self: Hashable {
    static var asSet: Set<Self> { Set(allCases) }
} 