import Foundation
import Observation

@Observable
final class ActivitiesViewModel {
    let types = ["cardio", "musculation", "natation", "marche"]

    var activities: [Activity] = []
    var errorMessage: String?

    var selectedType: String?
    var periodDays: Int?
    var minDuration = ""
    var sort = "date"
    var order = "desc"

    func load() async {
        errorMessage = nil
        var parameters = ["sort=\(sort)", "order=\(order)"]
        if let selectedType {
            parameters.append("type=\(selectedType)")
        }
        if let minutes = Int(minDuration) {
            parameters.append("minDuration=\(minutes)")
        }
        if let periodDays {
            let start = Calendar.current.date(byAdding: .day, value: -periodDays, to: Date()) ?? Date()
            parameters.append("from=\(start.dayText)")
            parameters.append("to=\(Date().dayText)")
        }

        do {
            activities = try await APIService.request("GET", "/activities?" + parameters.joined(separator: "&"))
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    func select(_ type: String?) async {
        selectedType = type
        await load()
    }

    func icon(for type: String) -> String {
        switch type {
        case "musculation": "dumbbell"
        case "natation": "figure.pool.swim"
        case "marche": "figure.walk"
        default: "figure.run"
        }
    }

    func dateText(_ activity: Activity) -> String {
        Date(dayText: activity.date)?.shortDateText ?? activity.date
    }
}
