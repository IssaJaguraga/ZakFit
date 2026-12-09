import Vapor

struct NutritionDTO: Content {
    let calories: Double
    let proteins: Double
    let carbs: Double
    let fats: Double

    // Additionne plusieurs valeurs : les aliments d'un repas, ou les repas d'une journée
    static func sum(_ list: [NutritionDTO]) -> NutritionDTO {
        var calories = 0.0
        var proteins = 0.0
        var carbs = 0.0
        var fats = 0.0
        for item in list {
            calories += item.calories
            proteins += item.proteins
            carbs += item.carbs
            fats += item.fats
        }
        return NutritionDTO(calories: calories, proteins: proteins, carbs: carbs, fats: fats).rounded()
    }

    // Arrondi à une décimale
    func rounded() -> NutritionDTO {
        NutritionDTO(
            calories: (calories * 10).rounded() / 10,
            proteins: (proteins * 10).rounded() / 10,
            carbs: (carbs * 10).rounded() / 10,
            fats: (fats * 10).rounded() / 10
        )
    }
}
