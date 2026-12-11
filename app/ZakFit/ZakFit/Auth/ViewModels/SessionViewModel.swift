import Foundation
import Observation
import UserNotifications

@Observable
final class SessionViewModel {
    // Une seule instance pour toute l'app, pour pouvoir déconnecter l'utilisateur depuis n'importe où
    static let shared = SessionViewModel()

    var isLoggedIn = KeychainService.read() != nil

    func login(token: String) {
        KeychainService.save(token)
        isLoggedIn = true
    }

    func logout() {
        KeychainService.delete()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        isLoggedIn = false
    }
}
