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

    static func validations(_ validations: inout Validations) {
        validations.add("lastname", as: String.self, is: !.empty)
        validations.add("firstname", as: String.self, is: !.empty)
        validations.add("email", as: String.self, is: .email)
    }
}
