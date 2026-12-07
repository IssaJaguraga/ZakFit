import Fluent
import Vapor

final class User: Model, @unchecked Sendable {
    static let schema = "user"

    @ID(custom: "id_user") var id: UUID?
    @Field(key: "lastname_user") var lastname: String
    @Field(key: "firstname_user") var firstname: String
    @Field(key: "email_user") var email: String
    @Field(key: "password_user") var password: String
    @OptionalField(key: "birthdate_user") var birthdate: String?
    @OptionalField(key: "gender_user") var gender: String?
    @OptionalField(key: "height_user") var height: String?
    @OptionalField(key: "weight_user") var weight: String?
    @OptionalField(key: "health_goal_user") var healthGoal: String?
    @OptionalField(key: "activity_level_user") var activityLevel: String?

    init() {}

    init(lastname: String, firstname: String, email: String, password: String) {
        self.lastname = lastname
        self.firstname = firstname
        self.email = email
        self.password = password
    }
}
