import Foundation
import Observation

@Observable
final class MealsViewModel {
    let types = ["petit-déjeuner", "déjeuner", "dîner", "collation"]

    var date = Date()
    var selectedType: String?
    var dayMeals: DayMeals?
    var errorMessage: String?

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    func load() async {
        errorMessage = nil
        var path = "/meals?date=\(date.dayText)"
        if let selectedType {
            path += "&type=\(selectedType)"
        }
        do {
            dayMeals = try await APIService.request("GET", path)
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    func changeDay(by days: Int) async {
        date = Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
        await load()
    }

    func select(_ type: String?) async {
        selectedType = type
        await load()
    }

    func label(_ type: String) -> String {
        type.prefix(1).uppercased() + type.dropFirst()
    }
}
