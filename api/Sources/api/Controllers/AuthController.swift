import Fluent
import JWT
import Vapor

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("auth")
        auth.post("register", use: register)
        auth.post("login", use: login)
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
    
    func login(req: Request) async throws -> TokenDTO {
        let dto = try req.content.decode(LoginDTO.self)

        guard let user = try await User.query(on: req.db)
            .filter(\.$email == dto.email)
            .first() else {
            throw Abort(.unauthorized, reason: "Identifiants invalides")
        }

        guard try Bcrypt.verify(dto.password, created: user.password) else {
            throw Abort(.unauthorized, reason: "Identifiants invalides")
        }

        let payload = UserPayload(
            sub: SubjectClaim(value: try user.requireID().uuidString),
            exp: ExpirationClaim(value: Date().addingTimeInterval(60 * 60 * 24))
        )
        let token = try await req.jwt.sign(payload)
        return TokenDTO(token: token)
    }
}
