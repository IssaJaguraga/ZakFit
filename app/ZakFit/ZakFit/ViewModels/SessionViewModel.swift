import Foundation
import Observation
import UserNotifications

@Observable
final class SessionViewModel {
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
