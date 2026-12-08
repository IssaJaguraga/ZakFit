import Fluent
import JWT
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "It works!"
    }

    app.get("hello") { req async -> String in
        "Hello, world!"
    }
    
    try app.register(collection: AuthController())
    try app.register(collection: ProfileController())
    
    let protected = app.grouped(UserPayload.authenticator(), UserPayload.guardMiddleware())
    try protected.register(collection: ProfileController())
}
