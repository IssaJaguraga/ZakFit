import Vapor

struct CreateActivityDTO: Content, Validatable {
    let type: String
    let duration: Int
    let caloriesBurned: Int?
    let date: String

    static func validations(_ validations: inout Validations) {
        validations.add("type", as: String.self, is: .in("cardio", "musculation", "natation", "marche"))
        validations.add("duration", as: Int.self, is: .range(1...1440))
        validations.add("caloriesBurned", as: Int?.self, is: .nil || .range(0...99999), required: false)
    }
}
