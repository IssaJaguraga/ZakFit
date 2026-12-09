import Fluent
import Vapor

struct DashboardController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.get("dashboard", use: getDashboard)
    }

    func getDashboard(req: Request) async throws -> DashboardDTO {
        let filter = try req.query.decode(DashboardFilterDTO.self)
        let userID = try req.userID()
        let date = try Date(day: filter.date)

        guard let user = try await User.find(userID, on: req.db) else {
            throw Abort(.notFound)
        }
        let goal = try await Goal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .first()

        let meals = try await Meal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$date == date)
            .with(\.$mealFoods) { $0.with(\.$food) }
            .all()
        let consumed = NutritionDTO.sum(meals.map { $0.total() })

        let activities = try await Activity.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$date == date)
            .all()
        var activityMinutes = 0
        var caloriesBurned = 0
        for activity in activities {
            // Sans type choisi dans l'objectif, toutes les activités comptent
            if goal?.activityType == nil || activity.type == goal?.activityType {
                activityMinutes += activity.duration
            }
            caloriesBurned += activity.caloriesBurned ?? 0
        }

        let caloriesGoal = try goal?.calorieTarget(for: user)

        return DashboardDTO(
            date: filter.date,
            consumed: consumed,
            caloriesGoal: caloriesGoal,
            proteinsGoal: goal?.proteins,
            carbsGoal: goal?.carbs,
            fatsGoal: goal?.fats,
            activityMinutes: activityMinutes,
            caloriesBurned: caloriesBurned,
            minutesGoal: goal?.dailyMinutes,
            activityTypeGoal: goal?.activityType,
            caloriesBurnedGoal: goal?.caloriesBurned,
            message: makeMessage(
                consumed: consumed.calories,
                caloriesGoal: caloriesGoal,
                activityMinutes: activityMinutes,
                minutesGoal: goal?.dailyMinutes
            )
        )
    }

    // Message de motivation selon l'avancement des objectifs (CDC 4.3)
    private func makeMessage(consumed: Double, caloriesGoal: Int?, activityMinutes: Int, minutesGoal: Int?) -> String {
        var message: String
        if let caloriesGoal {
            let difference = caloriesGoal - Int(consumed.rounded())
            if difference > 0 {
                message = "Il te reste \(difference) kcal pour atteindre ton objectif."
            } else if difference == 0 {
                message = "Bravo, ton objectif calorique est atteint !"
            } else {
                message = "Tu as dépassé ton objectif de \(-difference) kcal aujourd'hui."
            }
        } else {
            message = "Définis ton objectif calorique pour suivre tes progrès."
        }

        if let minutesGoal, activityMinutes < minutesGoal {
            message += " Il te manque \(minutesGoal - activityMinutes) minutes d'activité aujourd'hui."
        }
        return message
    }
}
