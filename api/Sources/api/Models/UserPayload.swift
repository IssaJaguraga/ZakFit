import JWT
import Vapor

// Contenu du token JWT : id de l'utilisateur et date d'expiration.
struct UserPayload: JWTPayload {
    var sub: SubjectClaim
    var exp: ExpirationClaim

    func verify(using algorithm: some JWTAlgorithm) async throws {
        try self.exp.verifyNotExpired()
    }
}
