import Foundation
import Observation

@Observable
final class AddActivityViewModel {
    let types = ["cardio", "musculation", "natation", "marche"]

    var type = "cardio"
    var duration = ""
    var calories = ""
    var errorMessage: String?
    var isLoading = false

    func save() async -> Bool {
        errorMessage = nil

        guard let minutes = Int(duration), (1...1440).contains(minutes) else {
            errorMessage = "La durée doit être entre 1 et 1440 minutes"
            return false
        }
        var caloriesValue: Int?
        if !calories.isEmpty {
            guard let value = Int(calories), (0...5000).contains(value) else {
                errorMessage = "Les calories doivent être entre 0 et 5000"
                return false
            }
            caloriesValue = value
        }

        isLoading = true
        defer { isLoading = false }
        do {
            try await APIService.send("POST", "/activities", body: CreateActivityRequest(type: type, duration: minutes, caloriesBurned: caloriesValue, date: Date().dayText))
            return true
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
        return false
    }
}
