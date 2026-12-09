import Fluent
import Vapor

final class Meal: Model, @unchecked Sendable {
    static let schema = "meal"

    @ID(custom: "id_meal") var id: UUID?
    @Parent(key: "user_id_meal") var user: User
    @Field(key: "type_meal") var type: String
    @Field(key: "date_meal") var date: Date
    @Children(for: \.$meal) var mealFoods: [MealFood]

    init() {}

    init(userID: UUID, type: String, date: Date) {
        self.$user.id = userID
        self.type = type
        self.date = date
    }
}
