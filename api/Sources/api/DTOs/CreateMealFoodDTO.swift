import Vapor

struct CreateMealFoodDTO: Content {
    let foodID: UUID
    let quantity: Double
    let unit: String
}
