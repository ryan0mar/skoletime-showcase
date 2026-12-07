import Foundation

protocol Database {
    func fetch<T: Codable>(_ type: T.Type, id: UUID) async throws -> T?
    func fetch<T: Codable>(_ type: T.Type, query: [String: Any]) async throws -> [T]
    func save<T: Codable>(_ item: T) async throws -> T
    func delete<T: Codable>(_ type: T.Type, id: UUID) async throws
} 