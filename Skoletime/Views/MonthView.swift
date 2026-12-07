import SwiftUI

struct MonthView: View {
    @EnvironmentObject var timeManager: TimeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Totalt denne måneden: \(formatHours(timeManager.hoursForMonth(Date())))")
                .font(.headline)
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Arbeidsdager: \(workdaysInMonth())")
                    .foregroundColor(.white)
                Text("Ukentlige timer: \(formatHours(timeManager.hoursForWeek(Date())))")
                    .foregroundColor(.white)
            }
            
            Button(action: {}) {
                HStack {
                    Image(systemName: "arrow.down.doc.fill")
                    Text("Eksporter månedsrapport (PDF)")
                }
                .foregroundColor(.blue)
            }
            .padding(.top)
            
            Spacer()
        }
        .padding()
    }
    
    private func workdaysInMonth() -> Int {
        let dates = timeManager.timeEntries
            .filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month) }
            .map { $0.date }
        
        let uniqueDates = Array(Set(dates.map { Calendar.current.startOfDay(for: $0) }))
        return uniqueDates.count
    }
    
    private func formatHours(_ hours: Double) -> String {
        String(format: "%.2f", hours)
    }
}

#Preview {
    MonthView()
        .background(Color("BackgroundDark"))
} 