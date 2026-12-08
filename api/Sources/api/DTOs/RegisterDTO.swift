import Vapor

struct RegisterDTO: Content, Validatable {
    let lastname: String
    let firstname: String
    let email: String
    let password: String

    static func validations(_ validations: inout Validations) {
        validations.add("lastname", as: String.self, is: !.empty)
        validations.add("firstname", as: String.self, is: !.empty)
        validations.add("email", as: String.self, is: .email)
        validations.add("password", as: String.self, is: .count(8...))
    }
}
