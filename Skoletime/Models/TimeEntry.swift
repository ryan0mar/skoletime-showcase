import Foundation

struct TimeEntry: Identifiable {
    let id = UUID()
    var date: Date
    var regularHours: WorkHours?
    var overtimeHours: WorkHours?
    var undertimeHours: WorkHours?
    var description: String
    var overtimeReason: String
    var undertimeReason: String
    
    var totalHours: Double {
        var total = regularHours?.duration ?? 0
        total += overtimeHours?.duration ?? 0
        total -= undertimeHours?.duration ?? 0
        return total
    }
}

struct WorkHours {
    var startTime: Date
    var endTime: Date
    
    var duration: Double {
        endTime.timeIntervalSince(startTime) / 3600 // Convert to hours
    }
} 