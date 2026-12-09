import Vapor

struct CreateMealDTO: Content, Validatable {
    let type: String
    let date: String
    let foods: [CreateMealFoodDTO]

    static func validations(_ validations: inout Validations) {
        validations.add("type", as: String.self, is: .in("petit-déjeuner", "déjeuner", "dîner", "collation"))
        validations.add("foods", as: [CreateMealFoodDTO].self, is: !.empty)
    }
}
