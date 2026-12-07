import Fluent
import Vapor

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("auth")
        auth.post("register", use: register)
    }

    func register(req: Request) async throws -> HTTPStatus {
        try RegisterDTO.validate(content: req)
        let dto = try req.content.decode(RegisterDTO.self)

        let existingUser = try await User.query(on: req.db)
            .filter(\.$email == dto.email)
            .first()
        if existingUser != nil {
            throw Abort(.conflict, reason: "Cet email est déjà utilisé")
        }

        let hash = try Bcrypt.hash(dto.password)
        let user = User(lastname: dto.lastname, firstname: dto.firstname, email: dto.email, password: hash)
        try await user.save(on: req.db)
        return .created
    }
}
