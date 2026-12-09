import Vapor

struct ProfileDTO: Content, Validatable {
    let lastname: String
    let firstname: String
    let email: String
    let birthdate: String?
    let gender: String?
    let height: Int?
    let weight: Double?
    let healthGoal: String?
    let activityLevel: String?
    let reminderTime: String

    static func validations(_ validations: inout Validations) {

        let dateFormat = "^[0-9]{4}-[0-9]{2}-[0-9]{2}$"       // AAAA-MM-JJ
        let timeFormat = "^([01][0-9]|2[0-3]):[0-5][0-9]$"    // HH:MM, de 00:00 à 23:59

        validations.add("lastname", as: String.self, is: .count(1...50))
        validations.add("firstname", as: String.self, is: .count(1...50))
        validations.add("email", as: String.self, is: .email && .count(...255))
        validations.add("birthdate", as: String?.self, is: .nil || .pattern(dateFormat), required: false)
        validations.add("gender", as: String?.self, is: .nil || .in("homme", "femme"), required: false)
        validations.add("height", as: Int?.self, is: .nil || .range(50...250), required: false)
        validations.add("weight", as: Double?.self, is: .nil || .range(20...300), required: false)
        validations.add("healthGoal", as: String?.self, is: .nil || .in("perte de poids", "prise de masse", "maintien"), required: false)
        validations.add("activityLevel", as: String?.self, is: .nil || .in("sédentaire", "léger", "modéré", "actif", "très actif"), required: false)
        validations.add("reminderTime", as: String.self, is: .pattern(timeFormat))
    }
}
