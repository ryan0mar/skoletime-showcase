//  Demo-modus, lagt til i 2026 for showcase-repoet. Ikke en del av prototypen fra 2024.
//
//  Start appen med launch-argumentet `-demo` for å se skjermene med testdata,
//  uten Firebase og uten innlogging. `-demoTab <0–4>` velger startfanen.

import Foundation

enum DemoMode {
    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-demo")
    }

    static var initialTab: Int {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-demoTab"), i + 1 < args.count else { return 0 }
        return Int(args[i + 1]) ?? 0
    }
}

/// Oppdiktede testdata. Ingen ekte personer eller skoler.
enum DemoData {
    static func timeEntries(now: Date = Date()) -> [TimeEntry] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        var entries: [TimeEntry] = []

        // Arbeidsdager i inneværende uke og de fire ukene før.
        let weekStart = cal.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let daysLeftInWeek = cal.dateComponents([.day], from: today, to: weekStart).day.map { 6 + $0 } ?? 0
        for offset in -daysLeftInWeek..<35 {
            guard let day = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
            let weekday = cal.component(.weekday, from: day) // 1 = søndag, 7 = lørdag
            guard (2...6).contains(weekday) else { continue }

            let start = cal.date(bySettingHour: 8, minute: 0, second: 0, of: day)!
            let end = cal.date(bySettingHour: weekday == 6 ? 14 : 15, minute: 30, second: 0, of: day)!
            var entry = TimeEntry(
                date: day,
                regularHours: WorkHours(startTime: start, endTime: end),
                overtimeHours: nil,
                undertimeHours: nil,
                description: "Assistent i 3. trinn",
                overtimeReason: "",
                undertimeReason: ""
            )
            if offset % 9 == 1 {
                let otStart = cal.date(bySettingHour: 15, minute: 30, second: 0, of: day)!
                let otEnd = cal.date(bySettingHour: 17, minute: 0, second: 0, of: day)!
                entry.overtimeHours = WorkHours(startTime: otStart, endTime: otEnd)
                entry.overtimeReason = "Foreldremøte"
            }
            if offset % 11 == 4 {
                let utStart = cal.date(bySettingHour: 13, minute: 30, second: 0, of: day)!
                let utEnd = cal.date(bySettingHour: 15, minute: 30, second: 0, of: day)!
                entry.undertimeHours = WorkHours(startTime: utStart, endTime: utEnd)
                entry.undertimeReason = "Legetime"
            }
            entries.append(entry)
        }
        return entries
    }

    static let statistics = DashboardStatistics(
        totalUsers: 48, activeUsers: 41, totalHours: 5_212.5, averageHours: 127.1
    )

    static let schoolHours = [
        SchoolHours(school: "Eksempel skole A", hours: 1_840),
        SchoolHours(school: "Eksempel skole B", hours: 1_365),
        SchoolHours(school: "Eksempel skole C", hours: 2_007.5),
    ]

    static let roleDistribution = [
        RoleDistribution(role: .schoolAssistant, count: 39),
        RoleDistribution(role: .schoolManagement, count: 7),
        RoleDistribution(role: .administrator, count: 2),
    ]

    static func alerts(now: Date = Date()) -> [DashboardAlert] {
        [
            DashboardAlert(title: "Timer mangler godkjenning", message: "12 registreringer fra forrige uke venter.", type: .warning, timestamp: now.addingTimeInterval(-3_600)),
            DashboardAlert(title: "Månedsrapport klar", message: "Rapporten for forrige måned kan lastes ned.", type: .info, timestamp: now.addingTimeInterval(-86_400)),
        ]
    }
}
