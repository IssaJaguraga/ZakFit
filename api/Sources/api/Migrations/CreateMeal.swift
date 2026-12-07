import Fluent

struct CreateMeal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("meal")
            .field("id_meal", .uuid, .identifier(auto: false))
            .field("user_id_meal", .uuid, .required)
            .field("type_meal", .custom("VARCHAR(20)"), .required)
            .field("date_meal", .date, .required)
            .foreignKey("user_id_meal", references: "user", "id_user", onDelete: .cascade)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("meal").delete()
    }
}
