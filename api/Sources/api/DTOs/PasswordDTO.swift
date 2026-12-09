import Vapor

struct PasswordDTO: Content, Validatable {
    let password: String

    static func validations(_ validations: inout Validations) {
        // 8 caractères minimum, avec au moins 1 lettre et 1 chiffre
        validations.add("password", as: String.self, is: .count(8...) && .pattern("^.*[A-Za-z].*$") && .pattern("^.*[0-9].*$"))
    }
}
