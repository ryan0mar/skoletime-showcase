import SwiftUI

struct RegistrationView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = RegistrationViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Personlig informasjon")) {
                    TextField("Fornavn", text: $viewModel.firstName)
                    TextField("Etternavn", text: $viewModel.lastName)
                    TextField("E-post", text: $viewModel.email)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    TextField("Skole", text: $viewModel.school)
                }
                
                Section(header: Text("Passord")) {
                    SecureField("Passord", text: $viewModel.password)
                        .textContentType(.newPassword)
                    SecureField("Bekreft passord", text: $viewModel.confirmPassword)
                        .textContentType(.newPassword)
                }
            }
            .navigationTitle("Registrer ny bruker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Avbryt") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Registrer") {
                        Task {
                            await viewModel.register()
                            if viewModel.registrationSuccessful {
                                dismiss()
                            }
                        }
                    }
                    .disabled(viewModel.isRegistering)
                }
            }
            .alert("Feil", isPresented: $viewModel.showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage)
            }
            .overlay {
                if viewModel.isRegistering {
                    ProgressView("Registrerer...")
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(8)
                        .shadow(radius: 2)
                }
            }
        }
    }
}

class RegistrationViewModel: ObservableObject {
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var email = ""
    @Published var school = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var showingError = false
    @Published var errorMessage = ""
    @Published var isRegistering = false
    @Published var registrationSuccessful = false
    
    private let userRepository = UserRepositoryImpl.shared
    
    func register() async {
        guard isValidInput() else { return }
        
        await MainActor.run { isRegistering = true }
        
        do {
            let newUser = User(
                id: UUID(),
                firebaseUid: "",
                feideId: "",
                firstName: firstName,
                lastName: lastName,
                email: email,
                role: .schoolAssistant,
                school: School(
                    id: UUID(),
                    feideOrganizationId: "",
                    name: school,
                    address: Address(street: "", postalCode: "", city: "Oslo"),
                    departments: [],
                    employees: []
                ),
                department: nil,
                createdAt: Date(),
                lastLoginAt: nil,
                feideOrganizationId: "",
                feideOrganizationName: ""
            )
            
            _ = try await userRepository.registerUser(newUser, password: password)
            
            await MainActor.run {
                isRegistering = false
                registrationSuccessful = true
            }
        } catch RepositoryError.emailAlreadyExists {
            await MainActor.run {
                isRegistering = false
                errorMessage = "E-postadressen er allerede i bruk"
                showingError = true
            }
        } catch {
            await MainActor.run {
                isRegistering = false
                errorMessage = "Kunne ikke opprette bruker: \(error.localizedDescription)"
                showingError = true
            }
        }
    }
    
    private func isValidInput() -> Bool {
        if firstName.isEmpty || lastName.isEmpty || email.isEmpty || school.isEmpty {
            errorMessage = "Alle felt må fylles ut"
            showingError = true
            return false
        }
        
        if !email.contains("@") {
            errorMessage = "Ugyldig e-postadresse"
            showingError = true
            return false
        }
        
        if password.count < 8 {
            errorMessage = "Passordet må være minst 8 tegn"
            showingError = true
            return false
        }
        
        if password != confirmPassword {
            errorMessage = "Passordene må være like"
            showingError = true
            return false
        }
        
        return true
    }
}

#Preview {
    RegistrationView()
} 
