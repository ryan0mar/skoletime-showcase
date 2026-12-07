//  Demo-modus, lagt til i 2026 for showcase-repoet. Ikke en del av prototypen fra 2024.
//
//  Prototypen har skjermene, men hovedvisningen (`MainView`) kobler dem ikke sammen.
//  Galleriet viser de eksisterende skjermene uendret, med testdata fra `DemoData`.

import SwiftUI

struct DemoGalleryView: View {
    @StateObject private var timeManager: TimeManager = {
        let manager = TimeManager()
        manager.timeEntries = DemoData.timeEntries()
        return manager
    }()
    @State private var tab = DemoMode.initialTab

    var body: some View {
        TabView(selection: $tab) {
            CalendarView()
                .frame(maxHeight: .infinity, alignment: .top)
                .background(Color("BackgroundDark").ignoresSafeArea())
                .tabItem { Label("Kalender", systemImage: "calendar") }
                .tag(0)

            WeekView()
                .frame(maxHeight: .infinity, alignment: .top)
                .background(Color("BackgroundDark").ignoresSafeArea())
                .tabItem { Label("Uke", systemImage: "chart.bar") }
                .tag(1)

            TimeRegistrationView()
                .tabItem { Label("Registrer", systemImage: "plus.circle") }
                .tag(2)

            NotificationsView()
                .tabItem { Label("Varsler", systemImage: "bell") }
                .tag(3)

            AdminDashboardView()
                .tabItem { Label("Admin", systemImage: "person.3") }
                .tag(4)
        }
        .environmentObject(timeManager)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    DemoGalleryView()
}
