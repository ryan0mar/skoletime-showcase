import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showingLogoutAlert = false
    @State private var showingAddShift = false
    @State private var regularShifts: [RegularShift] = []
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Personlig informasjon")) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text("Fornavn Etternavn")
                                .font(.headline)
                            Text("mail@example.com")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Faste vakter")) {
                    ForEach(regularShifts) { shift in
                        RegularShiftRow(shift: shift)
                    }
                    
                    Button(action: { showingAddShift = true }) {
                        Label("Legg til fast vakt", systemImage: "plus.circle.fill")
                    }
                }
                
                Section {
                    Button(action: { showingLogoutAlert = true }) {
                        HStack {
                            Text("Logg ut")
                                .foregroundColor(.red)
                            Spacer()
                            Image(systemName: "arrow.right.square.fill")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Min profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ferdig") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Logg ut", isPresented: $showingLogoutAlert) {
            Button("Avbryt", role: .cancel) { }
            Button("Logg ut", role: .destructive) {
                // TODO: Implementer utlogging
                dismiss()
            }
        } message: {
            Text("Er du sikker på at du vil logge ut?")
        }
        .sheet(isPresented: $showingAddShift) {
            AddRegularShiftView(regularShifts: $regularShifts)
        }
    }
}

struct RegularShiftRow: View {
    let shift: RegularShift
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(shift.days.map { $0.rawValue }.joined(separator: ", "))
                .font(.subheadline)
            if !shift.note.isEmpty {
                Text(shift.note)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

#Preview {
    ProfileView()
} 