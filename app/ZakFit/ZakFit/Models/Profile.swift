import Foundation

struct Profile: Codable {
    var lastname: String
    var firstname: String
    var email: String
    var birthdate: String?
    var gender: String?
    var height: Int?
    var weight: Double?
    var healthGoal: String?
    var activityLevel: String?
    var reminderTime: String
}
