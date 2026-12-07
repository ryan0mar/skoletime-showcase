import SwiftUI
import Charts

struct AdminDashboardView: View {
    @StateObject private var viewModel = AdminDashboardViewModel()
    @State private var selectedReport: ReportType?
    @State private var showingUserManagement = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    StatusOverview(statistics: viewModel.statistics)
                    
                    ChartSection(viewModel: viewModel)
                    
                    ActionButtonsGrid()
                    
                    AlertSection(alerts: viewModel.alerts)
                }
                .padding()
            }
            .navigationTitle("Administrator Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(ReportType.allCases) { type in
                            Button(type.title) {
                                selectedReport = type
                            }
                        }
                    } label: {
                        Label("Generer rapport", systemImage: "square.and.arrow.down")
                    }
                }
            }
        }
        .sheet(item: $selectedReport) { type in
            ReportGeneratorView(type: type)
        }
        .sheet(isPresented: $showingUserManagement) {
            UserManagementView()
        }
    }
}

// Status oversikt komponenter
struct StatusOverview: View {
    let statistics: DashboardStatistics
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "Totalt antall brukere",
                value: "\(statistics.totalUsers)",
                icon: "person.3.fill",
                color: .blue
            )
            
            StatCard(
                title: "Aktive brukere",
                value: "\(statistics.activeUsers)",
                icon: "person.fill.checkmark",
                color: .green
            )
            
            StatCard(
                title: "Totale timer",
                value: formatHours(statistics.totalHours),
                icon: "clock.fill",
                color: .orange
            )
            
            StatCard(
                title: "Gjennomsnitt per bruker",
                value: formatHours(statistics.averageHours),
                icon: "chart.bar.fill",
                color: .purple
            )
        }
    }
}

// Graf-seksjonen
struct ChartSection: View {
    @ObservedObject var viewModel: AdminDashboardViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Timefordeling per skole")
                .font(.headline)
            
            Chart {
                ForEach(viewModel.schoolHours, id: \.school) { data in
                    BarMark(
                        x: .value("Timer", data.hours),
                        y: .value("Skole", data.school)
                    )
                    .foregroundStyle(by: .value("Skole", data.school))
                }
            }
            .frame(height: 200)
            
            Text("Brukerroller fordeling")
                .font(.headline)
            
            Chart {
                ForEach(viewModel.roleDistribution, id: \.role) { data in
                    SectorMark(
                        angle: .value("Antall", data.count),
                        innerRadius: .ratio(0.6),
                        angularInset: 1.5
                    )
                    .foregroundStyle(by: .value("Role", data.role.rawValue))
                }
            }
            .frame(height: 200)
        }
    }
}

// Handlingsknapper
struct ActionButtonsGrid: View {
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            ActionButton(
                title: "Brukeradministrasjon",
                icon: "person.2.fill",
                action: { /* Implementer handling */ }
            )
            
            ActionButton(
                title: "Generer rapporter",
                icon: "doc.text.fill",
                action: { /* Implementer handling */ }
            )
            
            ActionButton(
                title: "Innstillinger",
                icon: "gear",
                action: { /* Implementer handling */ }
            )
            
            ActionButton(
                title: "Sikkerhet",
                icon: "lock.shield.fill",
                action: { /* Implementer handling */ }
            )
        }
    }
} 