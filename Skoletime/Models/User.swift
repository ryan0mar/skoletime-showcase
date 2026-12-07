import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    let firebaseUid: String
    let feideId: String
    let firstName: String
    let lastName: String
    let email: String
    let role: UserRole
    let school: School
    let department: Department?
    let createdAt: Date
    let lastLoginAt: Date?
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
    
    // FEIDE-spesifikke felt
    let feideOrganizationId: String
    let feideOrganizationName: String
    
    // Tilgangssjekk
    func hasAccess(to permission: Permission) -> Bool {
        role.permissions.contains(permission)
    }
    
    // Hjelpemetoder for vanlige operasjoner
    func canViewTimesheet(for userId: UUID) -> Bool {
        if id == userId { return true }
        return hasAccess(to: .viewAllTimesheets)
    }
    
    func canApproveTimesheet(for userId: UUID) -> Bool {
        if role == .administrator { return true }
        if role == .schoolManagement && school.hasEmployee(userId) {
            return true
        }
        return false
    }
} 