import Vapor

struct ActivityDTO: Content {
    let id: UUID
    let type: String
    let duration: Int
    let caloriesBurned: Int?
    let date: String
}
