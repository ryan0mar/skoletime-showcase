import Foundation

protocol UserRepository {
    func getUser(id: UUID) async throws -> User
    func getUserByFeideId(_ feideId: String) async throws -> User?
    func createUser(_ user: User) async throws -> User
    func updateUser(_ user: User) async throws -> User
    func deleteUser(id: UUID) async throws
    func authenticateUser(email: String, password: String) async throws -> User
    func requestPasswordReset(email: String) async throws
}

class UserRepositoryImpl: UserRepository {
    static let shared = UserRepositoryImpl()
    private let firebase = FirebaseService.shared
    
    init() { }
    
    func getUser(id: UUID) async throws -> User {
        return try await firebase.fetchUser(uid: id.uuidString)
    }
    
    func getUserByFeideId(_ feideId: String) async throws -> User? {
        return try await firebase.fetchUserByFeideId(feideId)
    }
    
    func createUser(_ user: User) async throws -> User {
        return try await firebase.createUser(user, password: "")
    }
    
    func updateUser(_ user: User) async throws -> User {
        return try await firebase.updateUser(user)
    }
    
    func deleteUser(id: UUID) async throws {
        try await firebase.deleteUser(id.uuidString)
    }
    
    func authenticateUser(email: String, password: String) async throws -> User {
        return try await firebase.authenticateUser(email: email, password: password)
    }
    
    func registerUser(_ user: User, password: String) async throws -> User {
        return try await firebase.createUser(user, password: password)
    }
    
    func requestPasswordReset(email: String) async throws {
        try await firebase.sendPasswordReset(email: email)
    }
}

enum RepositoryError: Error {
    case userNotFound
    case invalidData
    case databaseError
    case emailAlreadyExists
    case invalidCredentials
} 