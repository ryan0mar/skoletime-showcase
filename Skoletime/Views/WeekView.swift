import SwiftUI

struct WeekView: View {
    @EnvironmentObject var timeManager: TimeManager
    let weekDays = ["Mandag", "Tirsdag", "Onsdag", "Torsdag", "Fredag", "Lørdag", "Søndag"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Total denne uken: \(formatHours(timeManager.hoursForWeek(Date())))")
                .font(.headline)
                .foregroundColor(.white)
            
            ForEach(weekDays, id: \.self) { day in
                HStack {
                    Text(day)
                        .foregroundColor(.white)
                    Spacer()
                    Text(formatHours(hoursForWeekday(day)))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func hoursForWeekday(_ day: String) -> Double {
        let calendar = Calendar.current
        guard let weekday = weekDays.firstIndex(of: day),
              let date = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())),
              let targetDate = calendar.date(byAdding: .day, value: weekday, to: date) else {
            return 0
        }
        return timeManager.hoursForDay(targetDate)
    }
    
    private func formatHours(_ hours: Double) -> String {
        String(format: "%.2f", hours)
    }
}

#Preview {
    WeekView()
        .background(Color("BackgroundDark"))
} 