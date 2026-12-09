import Vapor

struct DayMealsDTO: Content {
    let date: String
    let meals: [MealDTO]
    let total: NutritionDTO
}
