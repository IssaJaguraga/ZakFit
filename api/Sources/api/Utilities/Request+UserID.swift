import JWT
import Vapor

extension Request {
    func userID() throws -> UUID {
        let payload = try auth.require(UserPayload.self)
        guard let id = UUID(uuidString: payload.sub.value) else {
            throw Abort(.unauthorized)
        }
        return id
    }
}
