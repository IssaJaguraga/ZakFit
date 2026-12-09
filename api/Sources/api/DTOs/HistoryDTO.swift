import Vapor

struct HistoryDTO: Content {
    let from: String
    let to: String
    let caloriesConsumed: Double
    let caloriesBurned: Int
    let activityCount: Int
    let mealCount: Int
    let days: [DayHistoryDTO]
}
