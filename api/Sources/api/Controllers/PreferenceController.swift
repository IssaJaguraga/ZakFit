import Fluent
import Vapor

struct PreferenceController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.get("preferences", use: getPreferences)
    }

    func getPreferences(req: Request) async throws -> [PreferenceDTO] {
        let preferences = try await Preference.query(on: req.db)
            .sort(\.$name)
            .all()
        return try preferences.map { PreferenceDTO(id: try $0.requireID(), name: $0.name) }
    }
}
