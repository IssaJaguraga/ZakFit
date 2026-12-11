import Foundation

struct CreateMealRequest: Encodable {
    let type: String
    let date: String
    let foods: [CreateMealFoodRequest]
}
