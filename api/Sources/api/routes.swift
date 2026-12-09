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

    let protected = app.grouped(UserPayload.authenticator(), UserPayload.guardMiddleware())
    try protected.register(collection: ProfileController())
    try protected.register(collection: PreferenceController())
    try protected.register(collection: GoalController())
    try protected.register(collection: ActivityController())
    try protected.register(collection: FoodController())
    try protected.register(collection: MealController())
    try protected.register(collection: DashboardController())
    try protected.register(collection: HistoryController())
}
