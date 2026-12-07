import SwiftUI

struct ReportGeneratorView: View {
    let type: ReportType
    @Environment(\.dismiss) private var dismiss
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var selectedSchool: School?
    @State private var selectedRole: UserRole?
    @State private var selectedFormat: ReportConfig.ReportFormat = .pdf
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tidsperiode")) {
                    DatePicker("Fra", selection: $startDate, displayedComponents: .date)
                    DatePicker("Til", selection: $endDate, displayedComponents: .date)
                }
                
                Section(header: Text("Filtrering")) {
                    // Implementer skole- og rollevalg her
                }
                
                Section(header: Text("Format")) {
                    Picker("Filformat", selection: $selectedFormat) {
                        Text("PDF").tag(ReportConfig.ReportFormat.pdf)
                        Text("CSV").tag(ReportConfig.ReportFormat.csv)
                        Text("Excel").tag(ReportConfig.ReportFormat.excel)
                    }
                }
            }
            .navigationTitle("Generer \(type.title)")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Generer") {
                        generateReport()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func generateReport() {
        // Implementer rapportgenerering
    }
} 