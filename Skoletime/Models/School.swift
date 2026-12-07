import Foundation

struct School: Identifiable, Codable {
    let id: UUID
    let feideOrganizationId: String
    let name: String
    let address: Address
    let departments: [Department]
    let employees: [UUID] // Bruker-IDer
    
    func hasEmployee(_ userId: UUID) -> Bool {
        employees.contains(userId)
    }
}

struct Department: Identifiable, Codable {
    let id: UUID
    let name: String
    let schoolId: UUID
    let employees: [UUID] // Bruker-IDer
}

struct Address: Codable {
    let street: String
    let postalCode: String
    let city: String
} 