import SwiftUI

struct AddRegularShiftView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var regularShifts: [RegularShift]
    @StateObject private var viewModel = AddRegularShiftViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                WeekdaySelectionSection(selectedDays: $viewModel.selectedDays)
                ShiftTimesSection(viewModel: viewModel)
                NoteSection(note: $viewModel.note)
            }
            .navigationTitle("Legg til faste vakter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lagre") {
                        saveShift()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveShift() {
        let shift = RegularShift(
            days: viewModel.selectedDays,
            shiftTimes: viewModel.shiftTimes,
            note: viewModel.note
        )
        regularShifts.append(shift)
    }
}

struct WeekdaySelectionSection: View {
    @Binding var selectedDays: Set<Weekday>
    
    var body: some View {
        Section(header: Text("Velg dager")) {
            ForEach(Weekday.allCases, id: \.self) { day in
                Toggle(day.rawValue, isOn: Binding(
                    get: { selectedDays.contains(day) },
                    set: { isSelected in
                        if isSelected {
                            selectedDays.insert(day)
                        } else {
                            selectedDays.remove(day)
                        }
                    }
                ))
            }
        }
    }
}

struct ShiftTimesSection: View {
    @ObservedObject var viewModel: AddRegularShiftViewModel
    
    var body: some View {
        Section(header: Text("Arbeidstid")) {
            ForEach(Array(viewModel.selectedDays), id: \.self) { day in
                DayTimeInputView(
                    day: day,
                    shiftTime: Binding(
                        get: { viewModel.shiftTimes[day] ?? RegularShiftTime(startTime: Date(), endTime: Date()) },
                        set: { viewModel.shiftTimes[day] = $0 }
                    )
                )
            }
        }
    }
}

struct DayTimeInputView: View {
    let day: Weekday
    @Binding var shiftTime: RegularShiftTime
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(day.rawValue)
                .font(.headline)
            HStack {
                TimeInputField(title: "Start", time: $shiftTime.startTime)
                TimeInputField(title: "Slutt", time: $shiftTime.endTime)
            }
        }
        .padding(.vertical, 4)
    }
}

struct NoteSection: View {
    @Binding var note: String
    
    var body: some View {
        Section(header: Text("Notat (valgfritt)")) {
            TextEditor(text: $note)
                .frame(height: 100)
        }
    }
}

#Preview {
    AddRegularShiftView(regularShifts: .constant([]))
} 