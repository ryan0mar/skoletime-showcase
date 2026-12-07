import SwiftUI

struct UserManagementView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            List {
                // Implementer brukerliste og søk her
            }
            .navigationTitle("Brukeradministrasjon")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ferdig") { dismiss() }
                }
            }
            .searchable(text: $searchText)
        }
    }
} 