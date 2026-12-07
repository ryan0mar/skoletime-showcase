import Foundation

struct RegularShift: Identifiable {
    let id = UUID()
    var days: Set<Weekday>
    var shiftTimes: [Weekday: RegularShiftTime]
    var note: String
}

struct RegularShiftTime {
    var startTime: Date
    var endTime: Date
}

enum Weekday: String, CaseIterable {
    case monday = "Mandag"
    case tuesday = "Tirsdag"
    case wednesday = "Onsdag"
    case thursday = "Torsdag"
    case friday = "Fredag"
    case saturday = "Lørdag"
    case sunday = "Søndag"
} 