import Foundation
import UserNotifications

struct NotificationService {
    // Programme un rappel chaque jour à l'heure choisie dans le profil
    static func scheduleDailyReminder(at time: Date) async {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            return
        }
        center.removeAllPendingNotificationRequests()

        let content = UNMutableNotificationContent()
        content.title = "ZakFit"
        content.body = "Pense à enregistrer tes repas et tes activités du jour."

        let hourAndMinute = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: hourAndMinute, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: "dailyReminder", content: content, trigger: trigger))
    }
}
