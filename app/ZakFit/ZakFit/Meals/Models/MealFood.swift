import Foundation

struct MealFood: Decodable {
    let foodID: UUID
    let name: String
    let quantity: Double
    let unit: String
    let nutrition: Nutrition
}
