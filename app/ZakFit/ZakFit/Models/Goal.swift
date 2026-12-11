import Foundation

struct Goal: Codable {
    var calorieMode: String
    var dailyCalories: Int?
    var proteins: Double?
    var carbs: Double?
    var fats: Double?
    var weeklySessions: Int?
    var caloriesBurned: Int?
    var dailyMinutes: Int?
    var sessionCalories: Int?
    var activityType: String?
}
