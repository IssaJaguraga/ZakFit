import Fluent

struct CreatePreference: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("preference")
            .field("id_preference", .uuid, .identifier(auto: false))
            .field("name_preference", .custom("VARCHAR(50)"), .required)
            .unique(on: "name_preference")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("preference").delete()
    }
}
