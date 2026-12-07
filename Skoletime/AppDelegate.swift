import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Demo-modus (lagt til i 2026) kjører uten Firebase.
        guard !DemoMode.isEnabled else { return true }
        FirebaseApp.configure()
        
        print("Firebase er konfigurert")
        
        return true
    }
} 