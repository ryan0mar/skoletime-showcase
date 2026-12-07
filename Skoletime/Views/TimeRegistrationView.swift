import SwiftUI

struct TimeRegistrationView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var timeManager: TimeManager
    @StateObject private var viewModel = TimeRegistrationViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                RegularHoursSection(viewModel: viewModel)
                AdditionalHoursSection(viewModel: viewModel)
                DescriptionSection(description: $viewModel.description)
            }
            .navigationTitle("Registrer timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItems(
                    onCancel: { dismiss() },
                    onSave: {
                        if viewModel.isValid {
                            saveTimeEntry()
                        }
                    }
                )
            }
        }
    }
    
    private func saveTimeEntry() {
        let entry = viewModel.createTimeEntry()
        timeManager.addTimeEntry(entry)
        dismiss()
    }
}

struct RegularHoursSection: View {
    @ObservedObject var viewModel: TimeRegistrationViewModel
    
    var body: some View {
        Section(header: Text("Ordinære timer")) {
            DatePicker("Dato", selection: $viewModel.selectedDate, displayedComponents: .date)
            TimeInputField(title: "Start", time: $viewModel.startTime)
            TimeInputField(title: "Slutt", time: $viewModel.endTime)
        }
    }
}

struct AdditionalHoursSection: View {
    @ObservedObject var viewModel: TimeRegistrationViewModel
    
    var body: some View {
        Section(header: Text("Tilleggstimer")) {
            OvertimeView(viewModel: viewModel)
            UndertimeView(viewModel: viewModel)
        }
    }
}

struct OvertimeView: View {
    @ObservedObject var viewModel: TimeRegistrationViewModel
    
    var body: some View {
        Group {
            Toggle(isOn: $viewModel.isOvertimeSelected) {
                HStack {
                    Image(systemName: "clock.badge.checkmark")
                        .foregroundColor(.blue)
                    Text("Overtid")
                }
            }
            
            if viewModel.isOvertimeSelected {
                TimeInputField(title: "Start", time: $viewModel.overtimeStart)
                TimeInputField(title: "Slutt", time: $viewModel.overtimeEnd)
                ReasonTextEditor(
                    text: $viewModel.overtimeReason,
                    placeholder: "Begrunnelse for overtid (påkrevd)"
                )
            }
        }
    }
}

struct UndertimeView: View {
    @ObservedObject var viewModel: TimeRegistrationViewModel
    
    var body: some View {
        Group {
            Toggle(isOn: $viewModel.isUndertimeSelected) {
                HStack {
                    Image(systemName: "clock.badge.minus")
                        .foregroundColor(.red)
                    Text("Mindre tid")
                }
            }
            
            if viewModel.isUndertimeSelected {
                TimeInputField(title: "Start", time: $viewModel.undertimeStart)
                TimeInputField(title: "Slutt", time: $viewModel.undertimeEnd)
                ReasonTextEditor(
                    text: $viewModel.undertimeReason,
                    placeholder: "Begrunnelse for mindre tid (påkrevd)"
                )
            }
        }
    }
}

struct ReasonTextEditor: View {
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        TextEditor(text: $text)
            .frame(height: 100)
            .overlay(
                Group {
                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 4)
                    }
                },
                alignment: .topLeading
            )
    }
}

struct DescriptionSection: View {
    @Binding var description: String
    
    var body: some View {
        Section(header: Text("Beskrivelse (valgfritt)")) {
            TextEditor(text: $description)
                .frame(height: 100)
        }
    }
}

struct ToolbarItems: ToolbarContent {
    let onCancel: () -> Void
    let onSave: () -> Void
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Avbryt", action: onCancel)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Lagre", action: onSave)
        }
    }
}

// Hjelpefunksjoner
private func timeString(from date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    return formatter.string(from: date)
}

private func timeFrom(string: String) -> Date? {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm"
    return formatter.date(from: string)
}

#Preview {
    TimeRegistrationView()
} 