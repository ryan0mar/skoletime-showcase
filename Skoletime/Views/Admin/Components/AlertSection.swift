import SwiftUI

struct AlertSection: View {
    let alerts: [DashboardAlert]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Varsler")
                .font(.headline)
            
            ForEach(alerts) { alert in
                AlertRow(alert: alert)
            }
        }
    }
}

struct AlertRow: View {
    let alert: DashboardAlert
    
    var body: some View {
        HStack(spacing: 12) {
            alertIcon
            
            VStack(alignment: .leading, spacing: 4) {
                Text(alert.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(alert.message)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(formatDate(alert.timestamp))
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding()
        .background(backgroundColor)
        .cornerRadius(8)
    }
    
    private var alertIcon: some View {
        Image(systemName: iconName)
            .foregroundColor(iconColor)
    }
    
    private var iconName: String {
        switch alert.type {
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        case .error: return "xmark.circle.fill"
        }
    }
    
    private var iconColor: Color {
        switch alert.type {
        case .warning: return .yellow
        case .info: return .blue
        case .error: return .red
        }
    }
    
    private var backgroundColor: Color {
        switch alert.type {
        case .warning: return .yellow.opacity(0.1)
        case .info: return .blue.opacity(0.1)
        case .error: return .red.opacity(0.1)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        return formatter.localizedString(for: date, relativeTo: Date())
    }
} 