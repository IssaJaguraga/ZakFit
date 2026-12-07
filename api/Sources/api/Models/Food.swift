import Fluent
import Vapor

final class Food: Model, @unchecked Sendable {
    static let schema = "food"

    @ID(custom: "id_food") var id: UUID?
    @OptionalParent(key: "user_id_food") var user: User?
    @Field(key: "name_food") var name: String
    @Field(key: "calories_food") var calories: Double
    @Field(key: "proteins_food") var proteins: Double
    @Field(key: "carbs_food") var carbs: Double
    @Field(key: "fats_food") var fats: Double
    @OptionalField(key: "unit_weight_food") var unitWeight: Double?

    init() {}

    init(userID: UUID, name: String, calories: Double, proteins: Double, carbs: Double, fats: Double, unitWeight: Double?) {
        self.$user.id = userID
        self.name = name
        self.calories = calories
        self.proteins = proteins
        self.carbs = carbs
        self.fats = fats
        self.unitWeight = unitWeight
    }
}
