import Foundation

struct CreateMealFoodRequest: Encodable {
    let foodID: UUID
    let quantity: Double
    let unit: String
}
