import Foundation
import Observation

@Observable
final class PasswordViewModel {
    var password = ""
    var confirmation = ""
    var errorMessage: String?
    var isLoading = false

    func save() async -> Bool {
        errorMessage = nil
        if password.count < 8 || !password.contains(/[A-Za-z]/) || !password.contains(/[0-9]/) {
            errorMessage = "8 caractères minimum, dont 1 lettre et 1 chiffre"
            return false
        }
        if confirmation != password {
            errorMessage = "Les mots de passe ne correspondent pas"
            return false
        }

        isLoading = true
        defer { isLoading = false }
        do {
            try await APIService.send("PUT", "/profile/password", body: PasswordRequest(password: password))
            return true
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
        return false
    }
}
