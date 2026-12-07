import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppStateManager
    @StateObject private var viewModel: LoginViewModel
    @Environment(\.colorScheme) var colorScheme
    
    init() {
        _viewModel = StateObject(wrappedValue: LoginViewModel(appState: AppStateManager()))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Logo og tittel
                VStack(spacing: 16) {
                    Image(systemName: "clock.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Skoletime")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                }
                .padding(.top, 60)
                
                // Vanlig innlogging
                VStack(spacing: 16) {
                    TextField("E-post", text: $viewModel.email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Passord", text: $viewModel.password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textContentType(.password)
                    
                    Button(action: { viewModel.standardLogin() }) {
                        Text("Logg inn")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                
                // Eller-separator
                HStack {
                    VStack { Divider() }
                    Text("eller")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    VStack { Divider() }
                }
                .padding(.horizontal, 24)
                
                // FEIDE-innlogging
                VStack(spacing: 20) {
                    Button(action: { viewModel.startFeideLogin() }) {
                        HStack {
                            Image("feide-logo")
                                .resizable()
                                .frame(width: 24, height: 24)
                            Text("Logg inn med FEIDE")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                
                // Glemt passord og registrering
                VStack(spacing: 12) {
                    Button("Glemt passord?") {
                        viewModel.resetPassword()
                    }
                    .foregroundColor(.blue)
                    
                    if !viewModel.isRegistering {
                        Button("Ny bruker? Registrer deg her") {
                            viewModel.isRegistering = true
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                // Informasjonstekst
                VStack(spacing: 8) {
                    Text("Skoletime - Timeregistrering for Oslo-skolen")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Text("Versjon 1.0")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 24)
            }
            .background(backgroundColor)
            .sheet(isPresented: $viewModel.isRegistering) {
                RegistrationView()
            }
            .alert("Innloggingsfeil", isPresented: $viewModel.showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    private var backgroundColor: Color {
        colorScheme == .dark ? Color("BackgroundDark") : Color(.systemBackground)
    }
}

// Oppdatert ViewModel
class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var showingError = false
    @Published var errorMessage = ""
    @Published var isRegistering = false
    
    private let feideAuth = FeideAuth(configuration: .defaultConfig)
    private let userRepository = UserRepositoryImpl.shared
    @ObservedObject var appState: AppStateManager
    
    init(appState: AppStateManager) {
        self.appState = appState
    }
    
    func standardLogin() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Vennligst fyll ut både e-post og passord"
            showingError = true
            return
        }
        
        Task {
            do {
                let user = try await userRepository.authenticateUser(email: email, password: password)
                await MainActor.run {
                    appState.signIn(user: user)
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Feil e-post eller passord"
                    showingError = true
                }
            }
        }
    }
    
    func resetPassword() {
        guard !email.isEmpty else {
            errorMessage = "Vennligst fyll ut e-post"
            showingError = true
            return
        }
        
        Task {
            do {
                try await userRepository.requestPasswordReset(email: email)
                await MainActor.run {
                    errorMessage = "Tilbakestillingslenke er sendt til din e-post"
                    showingError = true
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Kunne ikke tilbakestille passord"
                    showingError = true
                }
            }
        }
    }
    
    func startFeideLogin() {
        Task {
            do {
                let user = try await feideAuth.authenticate()
                if let existingUser = try await userRepository.getUserByFeideId(user.feideId) {
                    await MainActor.run {
                        appState.signIn(user: existingUser)
                    }
                } else {
                    let newUser = await createNewUser(from: user)
                    await MainActor.run {
                        appState.signIn(user: newUser)
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Kunne ikke logge inn med FEIDE: \(error.localizedDescription)"
                    showingError = true
                }
            }
        }
    }
    
    private func createNewUser(from feideUser: User) async -> User {
        // Implementer brukeropprettelse basert på FEIDE-data
        return feideUser
    }
}

#Preview {
    LoginView()
} 
