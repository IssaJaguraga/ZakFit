import Vapor

struct RegisterDTO: Content, Validatable {
    let lastname: String
    let firstname: String
    let email: String
    let password: String

    static func validations(_ validations: inout Validations) {
        validations.add("lastname", as: String.self, is: .count(1...50))
        validations.add("firstname", as: String.self, is: .count(1...50))
        validations.add("email", as: String.self, is: .email && .count(...255))
        // 8 caractères minimum, avec au moins 1 lettre et 1 chiffre
        validations.add("password", as: String.self, is: .count(8...) && .pattern("^.*[A-Za-z].*$") && .pattern("^.*[0-9].*$"))
    }
}
