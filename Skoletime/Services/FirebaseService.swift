import FirebaseCore
import FirebaseFirestore
import FirebaseAuth

class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - User Management
    func createUser(_ user: User, password: String) async throws -> User {
        // Opprett Firebase Auth bruker
        let authResult = try await Auth.auth().createUser(
            withEmail: user.email,
            password: password
        )
        
        // Bruk Firebase Auth uid som dokument-ID
        let userData: [String: Any] = [
            "id": user.id.uuidString,
            "firebaseUid": authResult.user.uid,  // Legg til Firebase UID
            "feideId": user.feideId,
            "firstName": user.firstName,
            "lastName": user.lastName,
            "email": user.email,
            "role": user.role.rawValue,
            "school": [
                "id": user.school.id.uuidString,
                "name": user.school.name,
                "feideOrganizationId": user.school.feideOrganizationId,
                "address": [
                    "street": user.school.address.street,
                    "postalCode": user.school.address.postalCode,
                    "city": user.school.address.city
                ]
            ],
            "createdAt": Timestamp(date: user.createdAt),
            "feideOrganizationId": user.feideOrganizationId,
            "feideOrganizationName": user.feideOrganizationName
        ]
        
        // Lagre brukerdata med Firebase Auth uid som dokument-ID
        try await db.collection("users").document(authResult.user.uid).setData(userData)
        return user
    }
    
    func authenticateUser(email: String, password: String) async throws -> User {
        let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
        // Bruk Firebase Auth uid for å hente brukerdokumentet
        return try await fetchUser(uid: authResult.user.uid)
    }
    
    func fetchUser(uid: String) async throws -> User {
        // Hent bruker med Firebase Auth uid
        let document = try await db.collection("users").document(uid).getDocument()
        guard let data = document.data() else {
            throw FirebaseError.documentNotFound
        }
        return try decodeUser(from: data)
    }
    
    func fetchUserByFeideId(_ feideId: String) async throws -> User? {
        let snapshot = try await db.collection("users")
            .whereField("feideId", isEqualTo: feideId)
            .getDocuments()
        
        guard let document = snapshot.documents.first else {
            return nil
        }
        
        return try decodeUser(from: document.data())
    }
    
    func updateUser(_ user: User) async throws -> User {
        let userData = try encodeUser(user)
        try await db.collection("users").document(user.id.uuidString).setData(userData)
        return user
    }
    
    func deleteUser(_ userId: String) async throws {
        try await db.collection("users").document(userId).delete()
    }
    
    func sendPasswordReset(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }
    
    // MARK: - Helper Methods
    private func decodeUser(from data: [String: Any]) throws -> User {
        // Implementer konvertering fra Firestore data til User
        // Dette er en forenklet versjon
        guard 
            let idString = data["id"] as? String,
            let id = UUID(uuidString: idString),
            let firebaseUid = data["firebaseUid"] as? String,
            let firstName = data["firstName"] as? String,
            let lastName = data["lastName"] as? String,
            let email = data["email"] as? String,
            let roleString = data["role"] as? String,
            let role = UserRole(rawValue: roleString),
            let schoolData = data["school"] as? [String: Any]
        else {
            throw FirebaseError.invalidData
        }
        
        // Konverter school data
        let school = try decodeSchool(from: schoolData)
        
        return User(
            id: id,
            firebaseUid: firebaseUid,
            feideId: data["feideId"] as? String ?? "",
            firstName: firstName,
            lastName: lastName,
            email: email,
            role: role,
            school: school,
            department: nil,
            createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? Date(),
            lastLoginAt: (data["lastLoginAt"] as? Timestamp)?.dateValue(),
            feideOrganizationId: data["feideOrganizationId"] as? String ?? "",
            feideOrganizationName: data["feideOrganizationName"] as? String ?? ""
        )
    }
    
    private func decodeSchool(from data: [String: Any]) throws -> School {
        // Implementer konvertering fra Firestore data til School
        guard
            let idString = data["id"] as? String,
            let id = UUID(uuidString: idString),
            let name = data["name"] as? String,
            let addressData = data["address"] as? [String: Any]
        else {
            throw FirebaseError.invalidData
        }
        
        let address = Address(
            street: addressData["street"] as? String ?? "",
            postalCode: addressData["postalCode"] as? String ?? "",
            city: addressData["city"] as? String ?? ""
        )
        
        return School(
            id: id,
            feideOrganizationId: data["feideOrganizationId"] as? String ?? "",
            name: name,
            address: address,
            departments: [],
            employees: []
        )
    }
    
    private func encodeUser(_ user: User) throws -> [String: Any] {
        var userData: [String: Any] = [
            "id": user.id.uuidString,
            "feideId": user.feideId,
            "firstName": user.firstName,
            "lastName": user.lastName,
            "email": user.email,
            "role": user.role.rawValue,
            "school": [
                "id": user.school.id.uuidString,
                "name": user.school.name,
                "feideOrganizationId": user.school.feideOrganizationId,
                "address": [
                    "street": user.school.address.street,
                    "postalCode": user.school.address.postalCode,
                    "city": user.school.address.city
                ]
            ],
            "createdAt": Timestamp(date: user.createdAt),
            "feideOrganizationId": user.feideOrganizationId,
            "feideOrganizationName": user.feideOrganizationName
        ]
        
        // Håndter optional lastLoginAt separat
        if let lastLoginDate = user.lastLoginAt {
            userData["lastLoginAt"] = Timestamp(date: lastLoginDate) as Any
        } else {
            userData["lastLoginAt"] = NSNull()
        }
        
        return userData
    }
}

enum FirebaseError: Error {
    case documentNotFound
    case invalidData
    case authenticationFailed
} 