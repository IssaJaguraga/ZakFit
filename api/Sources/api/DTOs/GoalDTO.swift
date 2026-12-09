import Vapor

struct GoalDTO: Content, Validatable {
    let calorieMode: String
    let dailyCalories: Int?
    let proteins: Double?
    let carbs: Double?
    let fats: Double?
    let weeklySessions: Int?
    let caloriesBurned: Int?
    let dailyMinutes: Int?
    let sessionCalories: Int?
    let activityType: String?

    static func validations(_ validations: inout Validations) {
        validations.add("calorieMode", as: String.self, is: .in("manuel", "automatique"))
        validations.add("dailyCalories", as: Int?.self, is: .nil || .range(1...99999), required: false)
        validations.add("proteins", as: Double?.self, is: .nil || .range(0.1...99999.9), required: false)
        validations.add("carbs", as: Double?.self, is: .nil || .range(0.1...99999.9), required: false)
        validations.add("fats", as: Double?.self, is: .nil || .range(0.1...99999.9), required: false)
        validations.add("weeklySessions", as: Int?.self, is: .nil || .range(1...99999), required: false)
        validations.add("caloriesBurned", as: Int?.self, is: .nil || .range(1...99999), required: false)
        validations.add("dailyMinutes", as: Int?.self, is: .nil || .range(1...99999), required: false)
        validations.add("sessionCalories", as: Int?.self, is: .nil || .range(1...99999), required: false)
        validations.add("activityType", as: String?.self, is: .nil || .in("cardio", "musculation", "natation", "marche"), required: false)
    }
}
