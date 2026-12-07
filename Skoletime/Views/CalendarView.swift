import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var timeManager: TimeManager
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var showingTimeDetails = false
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["Man", "Tir", "Ons", "Tor", "Fre", "Lør", "Søn"]
    
    var body: some View {
        VStack(spacing: 20) {
            CalendarHeaderView(
                currentMonth: currentMonth,
                onPrevious: previousMonth,
                onNext: nextMonth
            )
            
            WeekdayHeaderView(daysOfWeek: daysOfWeek)
            
            CalendarGridView(
                selectedDate: $selectedDate,
                currentMonth: currentMonth,
                timeManager: timeManager
            )
            
            if timeManager.hasEntriesForDay(selectedDate) {
                TimeDetailsView(
                    date: selectedDate,
                    entries: timeManager.entriesForDay(selectedDate)
                )
            }
        }
        .padding()
        .background(Color("BackgroundDark"))
    }
    
    private func previousMonth() {
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }
    
    private func nextMonth() {
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }
}

struct CalendarHeaderView: View {
    let currentMonth: Date
    let onPrevious: () -> Void
    let onNext: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onPrevious) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.blue)
            }
            
            Text(monthYearString(from: currentMonth))
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
            
            Button(action: onNext) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal)
    }
    
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale(identifier: "nb")
        return formatter.string(from: date).capitalized
    }
}

struct WeekdayHeaderView: View {
    let daysOfWeek: [String]
    
    var body: some View {
        HStack {
            ForEach(daysOfWeek, id: \.self) { day in
                Text(day)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

struct CalendarGridView: View {
    @Binding var selectedDate: Date
    let currentMonth: Date
    let timeManager: TimeManager
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(getDaysViewModel(), id: \.id) { dayVM in
                if let date = dayVM.date {
                    DayCellView(viewModel: dayVM)
                        .onTapGesture {
                            selectedDate = date
                        }
                } else {
                    EmptyDayCell()
                }
            }
        }
    }
    
    private func getDaysViewModel() -> [DayCellViewModel] {
        let dates = daysInMonth()
        return dates.map { date in
            if let date = date {
                return DayCellViewModel(
                    id: UUID(),
                    date: date,
                    isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                    hasShift: timeManager.hasEntriesForDay(date)
                )
            } else {
                return DayCellViewModel(id: UUID(), date: nil, isSelected: false, hasShift: false)
            }
        }
    }
    
    private func daysInMonth() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start),
              let monthLastWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.end - 1) else {
            return []
        }
        
        return calculateDaysArray(
            monthInterval: monthInterval,
            monthFirstWeek: monthFirstWeek,
            monthLastWeek: monthLastWeek
        )
    }
    
    private func calculateDaysArray(
        monthInterval: DateInterval,
        monthFirstWeek: DateInterval,
        monthLastWeek: DateInterval
    ) -> [Date?] {
        var days: [Date?] = []
        var currentDate = monthFirstWeek.start
        
        // Før måneden starter
        while currentDate < monthInterval.start {
            days.append(nil)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        // Månedsdager
        currentDate = monthInterval.start
        while currentDate < monthInterval.end {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        // Etter måneden slutter
        while currentDate < monthLastWeek.end {
            days.append(nil)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
}

struct DayCellViewModel: Identifiable {
    let id: UUID
    let date: Date?
    let isSelected: Bool
    let hasShift: Bool
}

struct DayCellView: View {
    let viewModel: DayCellViewModel
    
    var body: some View {
        Group {
            if let date = viewModel.date {
                VStack {
                    Text("\(Calendar.current.component(.day, from: date))")
                        .foregroundColor(viewModel.isSelected ? .white : .primary)
                    
                    if viewModel.hasShift {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(height: 40)
                .background(viewModel.isSelected ? Color.blue : Color.clear)
                .cornerRadius(8)
            }
        }
    }
}

struct EmptyDayCell: View {
    var body: some View {
        Color.clear
            .frame(height: 40)
    }
}

struct TimeDetailsView: View {
    let date: Date
    let entries: [TimeEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Timer for \(formatDate(date))")
                .font(.headline)
                .foregroundColor(.white)
            
            ForEach(entries) { entry in
                TimeEntryRow(entry: entry)
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
        .padding(.horizontal)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "nb")
        return formatter.string(from: date)
    }
}

struct TimeEntryRow: View {
    let entry: TimeEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            RegularHoursView(hours: entry.regularHours)
            OvertimeHoursView(hours: entry.overtimeHours)
            UndertimeHoursView(hours: entry.undertimeHours)
            DescriptionView(description: entry.description)
        }
        .padding(.vertical, 4)
    }
}

struct RegularHoursView: View {
    let hours: WorkHours?
    
    var body: some View {
        if let hours = hours {
            Text("Vanlig tid: \(formatTimeRange(start: hours.startTime, end: hours.endTime))")
                .foregroundColor(.white)
        }
    }
}

struct OvertimeHoursView: View {
    let hours: WorkHours?
    
    var body: some View {
        if let hours = hours {
            Text("Overtid: \(formatTimeRange(start: hours.startTime, end: hours.endTime))")
                .foregroundColor(.green)
        }
    }
}

struct UndertimeHoursView: View {
    let hours: WorkHours?
    
    var body: some View {
        if let hours = hours {
            Text("Mindre tid: \(formatTimeRange(start: hours.startTime, end: hours.endTime))")
                .foregroundColor(.red)
        }
    }
}

struct DescriptionView: View {
    let description: String
    
    var body: some View {
        if !description.isEmpty {
            Text(description)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

private func formatTimeRange(start: Date, end: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
}

#Preview {
    CalendarView()
        .background(Color("BackgroundDark"))
} 