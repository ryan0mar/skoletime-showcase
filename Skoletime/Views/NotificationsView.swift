import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var notifications: [NotificationItem] = [
        NotificationItem(type: .shift, title: "Vakt i morgen", message: "Du har vakt fra 08:00-16:00", timestamp: Date()),
        NotificationItem(type: .overtime, title: "Overtid godkjent", message: "Din overtid for 15. mars er godkjent", timestamp: Date().addingTimeInterval(-86400)),
        NotificationItem(type: .system, title: "Velkommen til Skoletime", message: "Takk for at du bruker Skoletime", timestamp: Date().addingTimeInterval(-172800))
    ]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(notifications) { notification in
                    NotificationRow(notification: notification)
                }
            }
            .navigationTitle("Varslinger")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ferdig") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Merk alle som lest") {
                        // TODO: Implementer markering av leste varslinger
                    }
                    .font(.subheadline)
                }
            }
        }
    }
}

struct NotificationItem: Identifiable {
    let id = UUID()
    let type: NotificationType
    let title: String
    let message: String
    let timestamp: Date
    var isRead: Bool = false
}

enum NotificationType {
    case shift, overtime, system
    
    var icon: String {
        switch self {
        case .shift: return "calendar"
        case .overtime: return "clock"
        case .system: return "bell"
        }
    }
    
    var color: Color {
        switch self {
        case .shift: return .blue
        case .overtime: return .orange
        case .system: return .gray
        }
    }
}

struct NotificationRow: View {
    let notification: NotificationItem
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: notification.type.icon)
                .font(.system(size: 24))
                .foregroundColor(notification.type.color)
                .frame(width: 44, height: 44)
                .background(notification.type.color.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.headline)
                
                Text(notification.message)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Text(timeAgo(from: notification.timestamp))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    NotificationsView()
} 