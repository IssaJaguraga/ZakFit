import Foundation
import Observation

@Observable
final class DayDetailViewModel {
    let date: String
    var dayMeals: DayMeals?
    var activities: [Activity] = []
    var errorMessage: String?

    init(date: String) {
        self.date = date
    }

    var title: String {
        Date(dayText: date)?.fullDateText ?? date
    }

    var caloriesBurned: Int {
        activities.reduce(0) { $0 + ($1.caloriesBurned ?? 0) }
    }

    func load() async {
        do {
            dayMeals = try await APIService.request("GET", "/meals?date=\(date)")
            activities = try await APIService.request("GET", "/activities?from=\(date)&to=\(date)")
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }
}
