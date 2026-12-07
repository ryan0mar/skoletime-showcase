//
//  ContentView.swift
//  Skoletime
//
//  Created by Ryan Omar on 20/11/2024.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth

struct ContentView: View {
    @StateObject private var appState = AppStateManager()
    @State private var isFirebaseConfigured = false
    
    var body: some View {
        Group {
            if appState.isLoggedIn {
                MainView()
                    .environmentObject(appState)
            } else {
                LoginView()
                    .environmentObject(appState)
            }
        }
        .onAppear {
            // Test Firebase-konfigurasjon
            isFirebaseConfigured = Auth.auth().app != nil
            print("Firebase er konfigurert: \(isFirebaseConfigured)")
        }
        .overlay(alignment: .top) {
            if !isFirebaseConfigured {
                Text("Firebase er ikke konfigurert!")
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.black.opacity(0.7))
            }
        }
    }
}

// Flytt hovedinnholdet til en egen view
struct MainView: View {
    @StateObject private var timeManager = TimeManager()
    @State private var selectedTab = 0
    @State private var showingTimeRegistration = false
    @State private var showingNotifications = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack(spacing: 20) {
                    Spacer()
                    
                    NotificationButton(showingNotifications: $showingNotifications)
                        .frame(width: 44, height: 44)
                    
                    TimeLogoView()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color("BackgroundDark"))
                
                // Resten av innholdet forblir det samme...
            }
            .background(Color("BackgroundDark").ignoresSafeArea())
        }
        .environmentObject(timeManager)
    }
}

// Oppdaterte underkomponenter med forbedret design
struct TimeLogoView: View {
    @State private var showingProfile = false
    
    var body: some View {
        Button(action: { showingProfile = true }) {
            HStack(spacing: 12) {
                Text("Profil")
                    .foregroundColor(.blue)
                    .font(.system(size: 16, weight: .medium))
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.blue)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.blue.opacity(0.15))
            .cornerRadius(12)
            .frame(height: 44)
        }
        .sheet(isPresented: $showingProfile) {
            ProfileView()
        }
    }
}

struct LogoutButton: View {
    var body: some View {
        Button(action: {}) {
            Text("Logg ut")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.red)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.red.opacity(0.15))
                .cornerRadius(12)
        }
    }
}

struct TabSelectionView: View {
    @Binding var selectedTab: Int
    let tabs = ["Dag", "Uke", "Måned", "Kalender"]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(tabs.indices, id: \.self) { index in
                    Button(action: { selectedTab = index }) {
                        Text(tabs[index])
                            .font(.system(size: 16, weight: selectedTab == index ? .semibold : .regular))
                            .foregroundColor(selectedTab == index ? .white : .gray)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 20)
                            .background(selectedTab == index ? Color.blue : Color.blue.opacity(0.1))
                            .cornerRadius(12)
                            .frame(height: 44) // Minimum touch target
                    }
                }
            }
            .padding(.horizontal, 8)
        }
    }
}

struct NotificationButton: View {
    @Binding var showingNotifications: Bool
    let hasUnreadNotifications = true
    
    var body: some View {
        Button(action: { showingNotifications = true }) {
            ZStack {
                Image(systemName: "bell.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                
                if hasUnreadNotifications {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 10, height: 10)
                        .offset(x: 10, y: -10)
                }
            }
            .frame(width: 44, height: 44)
            .background(Color.blue.opacity(0.15))
            .clipShape(Circle())
        }
    }
}

#Preview {
    ContentView()
}
