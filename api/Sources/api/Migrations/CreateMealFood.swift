import Fluent

struct CreateMealFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("meal_food")
            .field("id_meal_food", .uuid, .identifier(auto: false))
            .field("meal_id_meal_food", .uuid, .required)
            .field("food_id_meal_food", .uuid, .required)
            .field("quantity_meal_food", .custom("DECIMAL(6,1)"), .required)
            .field("unit_meal_food", .custom("VARCHAR(10)"), .required)
            .unique(on: "meal_id_meal_food", "food_id_meal_food")
            .foreignKey("meal_id_meal_food", references: "meal", "id_meal", onDelete: .cascade)
            .foreignKey("food_id_meal_food", references: "food", "id_food", onDelete: .cascade)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("meal_food").delete()
    }
}
