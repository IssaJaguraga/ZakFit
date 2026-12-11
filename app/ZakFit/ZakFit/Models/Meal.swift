import Foundation

struct Meal: Decodable, Identifiable {
    let id: UUID
    let type: String
    let date: String
    let foods: [MealFood]
    let total: Nutrition
}
