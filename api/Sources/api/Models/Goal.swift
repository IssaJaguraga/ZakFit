import Fluent
import Vapor

final class Goal: Model, @unchecked Sendable {
    static let schema = "goal"

    @ID(custom: "id_goal") var id: UUID?
    @Parent(key: "user_id_goal") var user: User
    @Field(key: "calorie_mode_goal") var calorieMode: String
    @OptionalField(key: "daily_calories_goal") var dailyCalories: Int?
    @OptionalField(key: "proteins_goal") var proteins: Double?
    @OptionalField(key: "carbs_goal") var carbs: Double?
    @OptionalField(key: "fats_goal") var fats: Double?
    @OptionalField(key: "weekly_sessions_goal") var weeklySessions: Int?
    @OptionalField(key: "calories_burned_goal") var caloriesBurned: Int?
    @OptionalField(key: "daily_minutes_goal") var dailyMinutes: Int?
    @OptionalField(key: "session_calories_goal") var sessionCalories: Int?
    @OptionalField(key: "activity_type_goal") var activityType: String?

    init() {}
}
