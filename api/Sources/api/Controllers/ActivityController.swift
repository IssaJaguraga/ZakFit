import Fluent
import Vapor

struct ActivityController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let activities = routes.grouped("activities")
        activities.get(use: getActivities)
        activities.post(use: createActivity)
    }

    func getActivities(req: Request) async throws -> [ActivityDTO] {
        let filter = try req.query.decode(ActivityFilterDTO.self)
        let userID = try req.userID()
        let query = Activity.query(on: req.db)
            .filter(\.$user.$id == userID)

        if let type = filter.type {
            query.filter(\.$type == type)
        }
        if let minDuration = filter.minDuration {
            query.filter(\.$duration >= minDuration)
        }
        if let from = filter.from {
            let fromDate = try Date(day: from)
            query.filter(\.$date >= fromDate)
        }
        if let to = filter.to {
            let toDate = try Date(day: to)
            query.filter(\.$date <= toDate)
        }

        let direction: DatabaseQuery.Sort.Direction = filter.order == "asc" ? .ascending : .descending
        switch filter.sort {
        case "type":
            query.sort(\.$type, direction)
        case "duration":
            query.sort(\.$duration, direction)
        default:
            query.sort(\.$date, direction)
        }

        let activities = try await query.all()
        return try activities.map {
            ActivityDTO(
                id: try $0.requireID(),
                type: $0.type,
                duration: $0.duration,
                caloriesBurned: $0.caloriesBurned,
                date: $0.date.dayText
            )
        }
    }

    func createActivity(req: Request) async throws -> HTTPStatus {
        try CreateActivityDTO.validate(content: req)
        let dto = try req.content.decode(CreateActivityDTO.self)

        let activity = Activity(
            userID: try req.userID(),
            type: dto.type,
            duration: dto.duration,
            caloriesBurned: dto.caloriesBurned,
            date: try Date(day: dto.date)
        )
        try await activity.save(on: req.db)

        return .created
    }
}
