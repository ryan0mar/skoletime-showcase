import SwiftUI

class AdminDashboardViewModel: ObservableObject {
    @Published var statistics = DashboardStatistics()
    @Published var schoolHours: [SchoolHours] = []
    @Published var roleDistribution: [RoleDistribution] = []
    @Published var alerts: [DashboardAlert] = []
    
    init() {
        loadDashboardData()
    }
    
    private func loadDashboardData() {
        // Implementer datahenting fra repository
        Task {
            do {
                let repository = AdminRepository()
                async let stats = repository.fetchStatistics()
                async let hours = repository.fetchSchoolHours()
                async let roles = repository.fetchRoleDistribution()
                async let dashboardAlerts = repository.fetchAlerts()
                
                let (s, h, r, a) = try await (stats, hours, roles, dashboardAlerts)
                
                await MainActor.run {
                    self.statistics = s
                    self.schoolHours = h
                    self.roleDistribution = r
                    self.alerts = a
                }
            } catch {
                // Håndter feil
            }
        }
    }
} 