import Foundation
import Observation

@Observable
final class CreateFoodViewModel {
    var name = ""
    var calories = ""
    var proteins = ""
    var carbs = ""
    var fats = ""
    var unitWeight = ""
    var errorMessage: String?
    var isLoading = false

    func create() async -> Food? {
        errorMessage = nil

        if name.isEmpty || name.count > 100 {
            errorMessage = "Le nom est obligatoire, 100 caractères maximum"
            return nil
        }
        guard let caloriesValue = calories.number, (0...900).contains(caloriesValue),
              let proteinsValue = proteins.number, (0...100).contains(proteinsValue),
              let carbsValue = carbs.number, (0...100).contains(carbsValue),
              let fatsValue = fats.number, (0...100).contains(fatsValue) else {
            errorMessage = "Pour 100 g : calories de 0 à 900, protéines, glucides et lipides de 0 à 100 g"
            return nil
        }
        var unitWeightValue: Double?
        if !unitWeight.isEmpty {
            guard let value = unitWeight.number, (0.1...1000).contains(value) else {
                errorMessage = "Le poids d'une unité doit être entre 0,1 et 1000 g"
                return nil
            }
            unitWeightValue = value
        }

        isLoading = true
        defer { isLoading = false }
        do {
            return try await APIService.request("POST", "/foods", body: CreateFoodRequest(name: name, calories: caloriesValue, proteins: proteinsValue, carbs: carbsValue, fats: fatsValue, unitWeight: unitWeightValue))
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
        return nil
    }
}
