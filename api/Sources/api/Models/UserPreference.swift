import Fluent
import Vapor

final class UserPreference: Model, @unchecked Sendable {
    static let schema = "user_preference"

    @ID(custom: "id_user_preference") var id: UUID?
    @Parent(key: "user_id_user_preference") var user: User
    @Parent(key: "preference_id_user_preference") var preference: Preference

    init() {}

    init(userID: UUID, preferenceID: UUID) {
        self.$user.id = userID
        self.$preference.id = preferenceID
    }
}
