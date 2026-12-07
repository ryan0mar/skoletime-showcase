import SwiftUI

struct DayView: View {
    @EnvironmentObject var timeManager: TimeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dagens oversikt")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text("Timer i dag: \(formatHours(timeManager.hoursForDay(Date())))")
                .font(.headline)
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding()
    }
    
    private func formatHours(_ hours: Double) -> String {
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: hours)) ?? "0"
    }
}

#Preview {
    DayView()
        .background(Color("BackgroundDark"))
} 