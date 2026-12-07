import SwiftUI

class AppStateManager: ObservableObject {
    @Published private(set) var isLoggedIn: Bool = false
    @Published private(set) var currentUser: User?
    
    private let keychain = KeychainService.shared
    private let userRepository = UserRepositoryImpl.shared
    private let firebase = FirebaseService.shared
    
    init() {
        self.isLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
        
        // Prøv å hente bruker hvis innlogget
        if isLoggedIn {
            Task {
                await loadCurrentUser()
            }
        }
    }
    
    func signIn(user: User) {
        UserDefaults.standard.set(true, forKey: "isLoggedIn")
        UserDefaults.standard.set(user.id.uuidString, forKey: "userId")
        UserDefaults.standard.set(user.firebaseUid, forKey: "firebaseUid")
        
        Task { @MainActor in
            self.currentUser = user
            self.isLoggedIn = true
        }
    }
    
    func signOut() {
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
        UserDefaults.standard.removeObject(forKey: "userId")
        UserDefaults.standard.removeObject(forKey: "firebaseUid")
        keychain.removeTokens()
        
        Task { @MainActor in
            self.currentUser = nil
            self.isLoggedIn = false
        }
    }
    
    @MainActor
    private func loadCurrentUser() async {
        guard let firebaseUid = UserDefaults.standard.string(forKey: "firebaseUid") else {
            signOut()
            return
        }
        
        do {
            let user = try await firebase.fetchUser(uid: firebaseUid)
            self.currentUser = user
        } catch {
            signOut()
        }
    }
} 