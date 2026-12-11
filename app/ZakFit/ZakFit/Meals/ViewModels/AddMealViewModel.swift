import Foundation
import Observation

@Observable
final class AddMealViewModel {
    let types = ["petit-déjeuner", "déjeuner", "dîner", "collation"]

    var type = "déjeuner"
    var search = ""
    var results: [Food] = []
    var items: [MealItem] = []
    var errorMessage: String?
    var isLoading = false

    // Même calcul que l'API, pour que le total affiché soit celui qui sera enregistré
    var total: Nutrition {
        var calories = 0.0
        var proteins = 0.0
        var carbs = 0.0
        var fats = 0.0
        for item in items {
            let ratio = grams(item) / 100
            calories += round(item.food.calories * ratio)
            proteins += round(item.food.proteins * ratio)
            carbs += round(item.food.carbs * ratio)
            fats += round(item.food.fats * ratio)
        }
        return Nutrition(calories: calories, proteins: proteins, carbs: carbs, fats: fats)
    }

    func searchFoods() async {
        let path = search.isEmpty ? "/foods" : "/foods?search=\(search)"
        do {
            results = try await APIService.request("GET", path)
        } catch {
            results = []
        }
    }

    func add(_ food: Food) {
        if !items.contains(where: { $0.food.id == food.id }) {
            items.append(MealItem(food: food))
        }
        search = ""
    }

    func remove(_ item: MealItem) {
        items.removeAll { $0.id == item.id }
    }

    func save() async -> Bool {
        errorMessage = nil
        if items.isEmpty {
            errorMessage = "Ajoute au moins un aliment"
            return false
        }

        var foods: [CreateMealFoodRequest] = []
        for item in items {
            let quantity = item.quantity.number ?? 0
            let maximum = item.unit == "g" ? 2000.0 : 30.0
            if quantity < 0.1 || quantity > maximum {
                errorMessage = "Quantité incorrecte pour \(item.food.name)"
                return false
            }
            foods.append(CreateMealFoodRequest(foodID: item.food.id, quantity: quantity, unit: item.unit))
        }

        isLoading = true
        defer { isLoading = false }
        do {
            try await APIService.send("POST", "/meals", body: CreateMealRequest(type: type, date: Date().dayText, foods: foods))
            return true
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
        return false
    }

    func label(_ type: String) -> String {
        type.prefix(1).uppercased() + type.dropFirst()
    }

    private func grams(_ item: MealItem) -> Double {
        let quantity = item.quantity.number ?? 0
        return item.unit == "g" ? quantity : quantity * (item.food.unitWeight ?? 0)
    }

    private func round(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }
}
