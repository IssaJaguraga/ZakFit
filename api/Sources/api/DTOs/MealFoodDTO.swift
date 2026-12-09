import Vapor

struct MealFoodDTO: Content {
    let foodID: UUID
    let name: String
    let quantity: Double
    let unit: String
    let nutrition: NutritionDTO
}
