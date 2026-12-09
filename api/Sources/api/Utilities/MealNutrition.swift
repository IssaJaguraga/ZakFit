import Vapor

extension MealFood {
    // Quantité en grammes : telle quelle en "g", sinon nombre d'unités × poids d'une unité
    func grams() -> Double {
        unit == "g" ? quantity : quantity * (food.unitWeight ?? 0)
    }

    // Les valeurs de l'aliment sont données pour 100 g
    func nutrition() -> NutritionDTO {
        let ratio = grams() / 100
        return NutritionDTO(
            calories: food.calories * ratio,
            proteins: food.proteins * ratio,
            carbs: food.carbs * ratio,
            fats: food.fats * ratio
        ).rounded()
    }
}

extension Meal {
    func total() -> NutritionDTO {
        NutritionDTO.sum(mealFoods.map { $0.nutrition() })
    }
}
