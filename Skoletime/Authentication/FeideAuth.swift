import Foundation

class FeideAuth: ObservableObject {
    @Published private(set) var currentUser: User?
    @Published private(set) var isAuthenticated = false
    
    private let feideConfig: FeideConfiguration
    private let keychain: KeychainService
    
    init(configuration: FeideConfiguration, keychain: KeychainService = .shared) {
        self.feideConfig = configuration
        self.keychain = keychain
    }
    
    func authenticate() async throws -> User {
        // Dette er en mock-implementasjon for testing
        // I en faktisk implementasjon ville dette håndtere OAuth-flyten
        
        // Simuler nettverksforsinkelse
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 sekund
        
        // Returner en mock bruker
        return User(
            id: UUID(),
            firebaseUid: "mock_firebase_uid",
            feideId: "mock_feide_id",
            firstName: "Test",
            lastName: "Bruker",
            email: "test.bruker@feide.no",
            role: .schoolAssistant,
            school: School(
                id: UUID(),
                feideOrganizationId: "mock_org_id",
                name: "Test Skole",
                address: Address(
                    street: "Skolegata 1",
                    postalCode: "0123",
                    city: "Oslo"
                ),
                departments: [],
                employees: []
            ),
            department: nil,
            createdAt: Date(),
            lastLoginAt: Date(),
            feideOrganizationId: "mock_org_id",
            feideOrganizationName: "Test Organisasjon"
        )
    }
    
    func logout() {
        keychain.removeTokens()
        currentUser = nil
        isAuthenticated = false
    }
}

struct FeideConfiguration {
    let clientId: String
    let clientSecret: String
    let redirectUri: String
    let scope: String
    let authorizationEndpoint: URL
    let tokenEndpoint: URL
    let userInfoEndpoint: URL
}

extension FeideConfiguration {
    static let defaultConfig = FeideConfiguration(
        clientId: "din-client-id",
        clientSecret: "din-client-secret",
        redirectUri: "skoletime://auth/callback",
        scope: "openid profile email",
        authorizationEndpoint: URL(string: "https://auth.feide.no/oauth/authorization")!,
        tokenEndpoint: URL(string: "https://auth.feide.no/oauth/token")!,
        userInfoEndpoint: URL(string: "https://auth.feide.no/oauth/userinfo")!
    )
}

class KeychainService {
    static let shared = KeychainService()
    
    func saveTokens(_ tokens: FeideTokens) {
        // Implementer sikker lagring av tokens
    }
    
    func removeTokens() {
        // Implementer fjerning av tokens
    }
}

struct FeideTokens: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: TimeInterval
    let scope: String
} 
