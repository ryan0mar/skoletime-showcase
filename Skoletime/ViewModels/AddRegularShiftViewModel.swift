import SwiftUI

class AddRegularShiftViewModel: ObservableObject {
    @Published var selectedDays: Set<Weekday> = []
    @Published var shiftTimes: [Weekday: RegularShiftTime] = [:]
    @Published var note: String = ""
} 