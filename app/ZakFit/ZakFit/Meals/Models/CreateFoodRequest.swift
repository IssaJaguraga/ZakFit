import Foundation

struct CreateFoodRequest: Encodable {
    let name: String
    let calories: Double
    let proteins: Double
    let carbs: Double
    let fats: Double
    let unitWeight: Double?
}
