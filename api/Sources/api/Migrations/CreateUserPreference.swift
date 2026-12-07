import Fluent

struct CreateUserPreference: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("user_preference")
            .field("id_user_preference", .uuid, .identifier(auto: false))
            .field("user_id_user_preference", .uuid, .required)
            .field("preference_id_user_preference", .uuid, .required)
            .unique(on: "user_id_user_preference", "preference_id_user_preference")
            .foreignKey("user_id_user_preference", references: "user", "id_user", onDelete: .cascade)
            .foreignKey("preference_id_user_preference", references: "preference", "id_preference", onDelete: .cascade)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("user_preference").delete()
    }
}
