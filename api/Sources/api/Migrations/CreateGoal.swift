import Fluent

struct CreateGoal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("goal")
            .field("id_goal", .uuid, .identifier(auto: false))
            .field("user_id_goal", .uuid, .required)
            .field("calorie_mode_goal", .custom("VARCHAR(20)"), .required)
            .field("daily_calories_goal", .int32)
            .field("proteins_goal", .custom("DECIMAL(6,1)"))
            .field("carbs_goal", .custom("DECIMAL(6,1)"))
            .field("fats_goal", .custom("DECIMAL(6,1)"))
            .field("weekly_sessions_goal", .int32)
            .field("calories_burned_goal", .int32)
            .field("daily_minutes_goal", .int32)
            .field("session_calories_goal", .int32)
            .field("activity_type_goal", .custom("VARCHAR(20)"))
            .unique(on: "user_id_goal")
            .foreignKey("user_id_goal", references: "user", "id_user", onDelete: .cascade)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("goal").delete()
    }
}
