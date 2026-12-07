import Fluent

struct CreateFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("food")
            .field("id_food", .uuid, .identifier(auto: false))
            .field("user_id_food", .uuid)
            .field("name_food", .custom("VARCHAR(100)"), .required)
            .field("calories_food", .custom("DECIMAL(6,1)"), .required)
            .field("proteins_food", .custom("DECIMAL(6,1)"), .required)
            .field("carbs_food", .custom("DECIMAL(6,1)"), .required)
            .field("fats_food", .custom("DECIMAL(6,1)"), .required)
            .field("unit_weight_food", .custom("DECIMAL(6,1)"))
            .foreignKey("user_id_food", references: "user", "id_user", onDelete: .cascade)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("food").delete()
    }
}
