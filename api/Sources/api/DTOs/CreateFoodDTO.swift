import Vapor

struct CreateFoodDTO: Content, Validatable {
    let name: String
    let calories: Double
    let proteins: Double
    let carbs: Double
    let fats: Double
    let unitWeight: Double?

    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: .count(1...100))
        validations.add("calories", as: Double.self, is: .range(0...99999.9))
        validations.add("proteins", as: Double.self, is: .range(0...99999.9))
        validations.add("carbs", as: Double.self, is: .range(0...99999.9))
        validations.add("fats", as: Double.self, is: .range(0...99999.9))
        validations.add("unitWeight", as: Double?.self, is: .nil || .range(0.1...99999.9), required: false)
    }
}
