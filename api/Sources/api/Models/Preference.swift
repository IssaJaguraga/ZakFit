import Fluent
import Vapor

final class Preference: Model, @unchecked Sendable {
    static let schema = "preference"

    @ID(custom: "id_preference") var id: UUID?
    @Field(key: "name_preference") var name: String

    init() {}
}
