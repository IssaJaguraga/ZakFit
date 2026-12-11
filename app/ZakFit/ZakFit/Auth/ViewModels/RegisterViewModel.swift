import Foundation
import Observation

@Observable
final class RegisterViewModel {
    var lastname = ""
    var firstname = ""
    var email = ""
    var password = ""
    var confirmation = ""

    var lastnameError: String?
    var firstnameError: String?
    var emailError: String?
    var passwordError: String?
    var confirmationError: String?
    var isLoading = false

    func register() async -> Bool {
        email = email.trimmingCharacters(in: .whitespaces)
        lastnameError = nil
        firstnameError = nil
        emailError = nil
        passwordError = nil
        confirmationError = nil

        if lastname.isEmpty {
            lastnameError = "Le nom est obligatoire"
        } else if lastname.count > 50 {
            lastnameError = "50 caractères maximum"
        }
        if firstname.isEmpty {
            firstnameError = "Le prénom est obligatoire"
        } else if firstname.count > 50 {
            firstnameError = "50 caractères maximum"
        }
        if email.wholeMatch(of: /.+@.+\..+/) == nil {
            emailError = "Adresse e-mail invalide"
        }
        if password.count < 8 || !password.contains(/[A-Za-z]/) || !password.contains(/[0-9]/) {
            passwordError = "8 caractères minimum, dont 1 lettre et 1 chiffre"
        }
        if confirmation != password {
            confirmationError = "Les mots de passe ne correspondent pas"
        }
        if lastnameError != nil || firstnameError != nil || emailError != nil || passwordError != nil || confirmationError != nil {
            return false
        }

        isLoading = true
        defer { isLoading = false }
        do {
            try await APIService.send("POST", "/auth/register", body: RegisterRequest(lastname: lastname, firstname: firstname, email: email, password: password))
            return true
        } catch let error as APIError {
            emailError = error.message
        } catch {
            emailError = "Une erreur est survenue, réessaie plus tard."
        }
        return false
    }
}
