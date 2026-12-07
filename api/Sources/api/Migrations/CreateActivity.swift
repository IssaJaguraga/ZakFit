import Fluent

struct CreateActivity: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("activity")
            .field("id_activity", .uuid, .identifier(auto: false))
            .field("user_id_activity", .uuid, .required)
            .field("type_activity", .custom("VARCHAR(20)"), .required)
            .field("duration_activity", .int32, .required)
            .field("calories_burned_activity", .int32)
            .field("date_activity", .date, .required)
            .foreignKey("user_id_activity", references: "user", "id_user", onDelete: .cascade)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("activity").delete()
    }
}
