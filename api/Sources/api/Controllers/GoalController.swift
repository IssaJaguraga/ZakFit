import Fluent
import Vapor

struct GoalController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let goals = routes.grouped("goals")
        goals.get(use: getGoal)
        goals.put(use: updateGoal)
    }

    func getGoal(req: Request) async throws -> GoalDTO {
        let userID = try req.userID()
        guard let goal = try await Goal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .first() else {
            throw Abort(.notFound, reason: "Aucun objectif défini")
        }

        var dailyCalories = goal.dailyCalories
        if goal.calorieMode == "automatique" {
            guard let user = try await User.find(userID, on: req.db) else {
                throw Abort(.notFound)
            }
            dailyCalories = try user.dailyEnergy()
        }

        return GoalDTO(
            calorieMode: goal.calorieMode,
            dailyCalories: dailyCalories,
            proteins: goal.proteins,
            carbs: goal.carbs,
            fats: goal.fats,
            weeklySessions: goal.weeklySessions,
            caloriesBurned: goal.caloriesBurned,
            dailyMinutes: goal.dailyMinutes,
            sessionCalories: goal.sessionCalories,
            activityType: goal.activityType
        )
    }

    func updateGoal(req: Request) async throws -> HTTPStatus {
        try GoalDTO.validate(content: req)
        let dto = try req.content.decode(GoalDTO.self)
        let userID = try req.userID()

        if dto.calorieMode == "manuel" && dto.dailyCalories == nil {
            throw Abort(.badRequest, reason: "L'objectif de calories est obligatoire en mode manuel")
        }
        if dto.calorieMode == "automatique" {
            guard let user = try await User.find(userID, on: req.db),
                  try user.dailyEnergy() != nil else {
                throw Abort(.badRequest, reason: "Complète ton profil pour utiliser le mode automatique")
            }
        }

        let goal = try await Goal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .first() ?? Goal()

        goal.$user.id = userID
        goal.calorieMode = dto.calorieMode
        goal.dailyCalories = dto.calorieMode == "manuel" ? dto.dailyCalories : nil
        goal.proteins = dto.proteins
        goal.carbs = dto.carbs
        goal.fats = dto.fats
        goal.weeklySessions = dto.weeklySessions
        goal.caloriesBurned = dto.caloriesBurned
        goal.dailyMinutes = dto.dailyMinutes
        goal.sessionCalories = dto.sessionCalories
        goal.activityType = dto.activityType
        try await goal.save(on: req.db)

        return .ok
    }
}
