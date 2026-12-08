import Vapor

struct ProfileDTO: Content, Validatable {
    let lastname: String
    let firstname: String
    let email: String
    let birthdate: String?
    let gender: String?
    let height: Double?
    let weight: Double?
    let healthGoal: String?
    let activityLevel: String?
    let reminderTime: String

    static func validations(_ validations: inout Validations) {
        // Format HH:MM, de 00:00 à 23:59
        validations.add("reminderTime", as: String.self, is: .pattern("^([01][0-9]|2[0-3]):[0-5][0-9]$"))
        validations.add("lastname", as: String.self, is: !.empty)
        validations.add("firstname", as: String.self, is: !.empty)
        validations.add("email", as: String.self, is: .email)
    }
}
