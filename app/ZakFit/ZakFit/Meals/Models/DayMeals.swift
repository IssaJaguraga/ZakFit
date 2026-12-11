import Foundation

struct DayMeals: Decodable {
    let date: String
    let meals: [Meal]
    let total: Nutrition
}
