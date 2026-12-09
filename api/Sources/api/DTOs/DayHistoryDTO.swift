import Vapor

struct DayHistoryDTO: Content {
    let date: String
    var caloriesConsumed: Double
    var caloriesBurned: Int
    var activityCount: Int
    var mealCount: Int
}
