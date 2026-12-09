import Vapor

struct FoodFilterDTO: Content {
    let search: String?
}
