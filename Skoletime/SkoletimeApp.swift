//
//  SkoletimeApp.swift
//  Skoletime
//
//  Created by Ryan Omar on 20/11/2024.
//

import SwiftUI
import FirebaseCore

@main
struct SkoletimeApp: App {
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            if DemoMode.isEnabled {
                DemoGalleryView()
            } else {
                NavigationView {
                    ContentView()
                }
            }
        }
    }
}
