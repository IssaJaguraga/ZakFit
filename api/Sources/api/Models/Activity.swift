import Fluent
import Vapor

final class Activity: Model, @unchecked Sendable {
    static let schema = "activity"

    @ID(custom: "id_activity") var id: UUID?
    @Parent(key: "user_id_activity") var user: User
    @Field(key: "type_activity") var type: String
    @Field(key: "duration_activity") var duration: Int
    @OptionalField(key: "calories_burned_activity") var caloriesBurned: Int?
    @Field(key: "date_activity") var date: Date

    init() {}

    init(userID: UUID, type: String, duration: Int, caloriesBurned: Int?, date: Date) {
        self.$user.id = userID
        self.type = type
        self.duration = duration
        self.caloriesBurned = caloriesBurned
        self.date = date
    }
}
