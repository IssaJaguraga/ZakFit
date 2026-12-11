import Foundation

struct Dashboard: Decodable {
    let date: String
    let consumed: Nutrition
    let caloriesGoal: Int?
    let proteinsGoal: Double?
    let carbsGoal: Double?
    let fatsGoal: Double?
    let activityMinutes: Int
    let caloriesBurned: Int
    let minutesGoal: Int?
    let activityTypeGoal: String?
    let caloriesBurnedGoal: Int?
    let message: String
}
