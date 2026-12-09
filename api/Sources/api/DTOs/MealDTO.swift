import Vapor

struct MealDTO: Content {
    let id: UUID
    let type: String
    let date: String
    let foods: [MealFoodDTO]
    let total: NutritionDTO
}
