import Vapor

struct PasswordDTO: Content, Validatable {
    let password: String

    static func validations(_ validations: inout Validations) {
        validations.add("password", as: String.self, is: .count(8...))
    }
}
