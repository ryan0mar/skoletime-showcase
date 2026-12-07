import Foundation
import SwiftUI

class TimeManager: ObservableObject {
    @Published var timeEntries: [TimeEntry] = []
    
    func addTimeEntry(_ entry: TimeEntry) {
        timeEntries.append(entry)
        objectWillChange.send()
    }
    
    func hoursForDay(_ date: Date) -> Double {
        timeEntries
            .filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.totalHours }
    }
    
    func hoursForWeek(_ date: Date) -> Double {
        let calendar = Calendar.current
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)),
              let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) else {
            return 0
        }
        
        return timeEntries
            .filter { $0.date >= weekStart && $0.date < weekEnd }
            .reduce(0) { $0 + $1.totalHours }
    }
    
    func hoursForMonth(_ date: Date) -> Double {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: date)
        guard let monthStart = calendar.date(from: components),
              let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart) else {
            return 0
        }
        
        return timeEntries
            .filter { $0.date >= monthStart && $0.date < monthEnd }
            .reduce(0) { $0 + $1.totalHours }
    }
    
    func entriesForDay(_ date: Date) -> [TimeEntry] {
        timeEntries.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    func hasEntriesForDay(_ date: Date) -> Bool {
        !entriesForDay(date).isEmpty
    }
} 