import Fluent
import JWT
import Vapor

struct ProfileController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let profile = routes.grouped("profile")
        profile.get(use: getProfile)
    }

    func getProfile(req: Request) async throws -> ProfileDTO {
        let payload = try req.auth.require(UserPayload.self)
        guard let userID = UUID(uuidString: payload.sub.value),
              let user = try await User.find(userID, on: req.db) else {
            throw Abort(.notFound)
        }
        return ProfileDTO(lastname: user.lastname, firstname: user.firstname, email: user.email)
    }
}
