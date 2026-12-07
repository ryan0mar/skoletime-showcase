import Foundation

class DatabaseImpl: Database {
    static let shared = DatabaseImpl()
    
    private init() {}
    
    func fetch<T: Codable>(_ type: T.Type, id: UUID) async throws -> T? {
        // TODO: Implementer faktisk databasekall
        // Dette er en midlertidig implementasjon
        return nil
    }
    
    func fetch<T: Codable>(_ type: T.Type, query: [String: Any]) async throws -> [T] {
        // TODO: Implementer faktisk databasekall
        // Dette er en midlertidig implementasjon
        return []
    }
    
    func save<T: Codable>(_ item: T) async throws -> T {
        // TODO: Implementer faktisk databasekall
        // Dette er en midlertidig implementasjon
        return item
    }
    
    func delete<T: Codable>(_ type: T.Type, id: UUID) async throws {
        // TODO: Implementer faktisk databasekall
        // Dette er en midlertidig implementasjon
    }
} 