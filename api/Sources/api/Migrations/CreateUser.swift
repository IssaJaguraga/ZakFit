import Fluent

struct CreateUser: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("user")
            .field("id_user", .uuid, .identifier(auto: false))
            .field("lastname_user", .custom("VARCHAR(50)"), .required)
            .field("firstname_user", .custom("VARCHAR(50)"), .required)
            .field("email_user", .string, .required)
            .field("password_user", .string, .required)
            .field("birthdate_user", .string)
            .field("gender_user", .string)
            .field("height_user", .string)
            .field("weight_user", .string)
            .field("health_goal_user", .custom("VARCHAR(20)"))
            .field("activity_level_user", .custom("VARCHAR(20)"))
            .field("reminder_time_user", .custom("TIME"), .required, .custom("DEFAULT '18:00:00'"))
            .unique(on: "email_user")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("user").delete()
    }
}
