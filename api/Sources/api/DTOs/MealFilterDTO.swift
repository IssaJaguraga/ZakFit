import Vapor

struct MealFilterDTO: Content {
    let date: String
    let type: String?
}
