import Foundation
import Observation

@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    var message: String?
    var emailError: String?
    var passwordError: String?
    var isLoading = false

    func login() async {
        email = email.trimmingCharacters(in: .whitespaces)
        message = nil
        emailError = nil
        passwordError = nil

        if email.wholeMatch(of: /.+@.+\..+/) == nil {
            emailError = "Adresse e-mail invalide"
        }
        if password.isEmpty {
            passwordError = "Mot de passe obligatoire"
        }
        if emailError != nil || passwordError != nil {
            return
        }

        isLoading = true
        do {
            let response: TokenResponse = try await APIService.request("POST", "/auth/login", body: LoginRequest(email: email, password: password))
            SessionViewModel.shared.login(token: response.token)
        } catch let error as APIError {
            // Met l'email en rouge sans texte, le message s'affiche sous le mot de passe
            emailError = ""
            passwordError = error.message
        } catch {
            passwordError = "Une erreur est survenue, réessaie plus tard."
        }
        isLoading = false
    }
}
