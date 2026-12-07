import Foundation

class TimeRegistrationViewModel: ObservableObject {
    @Published var selectedDate = Date()
    @Published var startTime = Date()
    @Published var endTime = Date()
    @Published var description = ""
    
    @Published var isOvertimeSelected = false
    @Published var overtimeReason = ""
    @Published var overtimeStart = Date()
    @Published var overtimeEnd = Date()
    
    @Published var isUndertimeSelected = false
    @Published var undertimeReason = ""
    @Published var undertimeStart = Date()
    @Published var undertimeEnd = Date()
    
    var isValid: Bool {
        if isOvertimeSelected && overtimeReason.isEmpty { return false }
        if isUndertimeSelected && undertimeReason.isEmpty { return false }
        return true
    }
    
    func createTimeEntry() -> TimeEntry {
        TimeEntry(
            date: selectedDate,
            regularHours: WorkHours(startTime: startTime, endTime: endTime),
            overtimeHours: isOvertimeSelected ? WorkHours(startTime: overtimeStart, endTime: overtimeEnd) : nil,
            undertimeHours: isUndertimeSelected ? WorkHours(startTime: undertimeStart, endTime: undertimeEnd) : nil,
            description: description,
            overtimeReason: overtimeReason,
            undertimeReason: undertimeReason
        )
    }
} 