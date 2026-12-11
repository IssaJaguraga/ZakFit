import Foundation

struct DayHistory: Decodable, Identifiable {
    let date: String
    let caloriesConsumed: Double
    let caloriesBurned: Int
    let activityCount: Int
    let mealCount: Int

    var id: String {
        date
    }
}
