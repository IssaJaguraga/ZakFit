import Fluent
import SQLKit
import Vapor

struct HistoryController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.get("history", use: getHistory)
    }

    func getHistory(req: Request) async throws -> HistoryDTO {
        let filter = try req.query.decode(HistoryFilterDTO.self)
        let userID = try req.userID()

        let fromDate = try Date(day: filter.from)
        let toDate = try Date(day: filter.to)
        guard fromDate <= toDate else {
            throw Abort(.badRequest, reason: "La date de début doit être avant la date de fin")
        }

        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(.internalServerError)
        }

        // Une journée peut avoir des repas sans activité, ou l'inverse
        var days: [String: DayHistoryDTO] = [:]

        for row in try await sql.raw(mealsPerDayQuery(userID: userID, filter: filter)).all() {
            let day = try row.decode(column: "day", as: String.self)
            days[day] = DayHistoryDTO(
                date: day,
                caloriesConsumed: try row.decode(column: "calories", as: Double.self),
                caloriesBurned: 0,
                activityCount: 0,
                mealCount: try row.decode(column: "meal_count", as: Int.self)
            )
        }

        for row in try await sql.raw(activitiesPerDayQuery(userID: userID, filter: filter)).all() {
            let day = try row.decode(column: "day", as: String.self)
            var dayHistory = days[day] ?? DayHistoryDTO(date: day, caloriesConsumed: 0, caloriesBurned: 0, activityCount: 0, mealCount: 0)
            dayHistory.caloriesBurned = try row.decode(column: "calories_burned", as: Int.self)
            dayHistory.activityCount = try row.decode(column: "activity_count", as: Int.self)
            days[day] = dayHistory
        }

        let sortedDays = days.values.sorted { $0.date < $1.date }

        var caloriesConsumed = 0.0
        var caloriesBurned = 0
        var activityCount = 0
        var mealCount = 0
        for day in sortedDays {
            caloriesConsumed += day.caloriesConsumed
            caloriesBurned += day.caloriesBurned
            activityCount += day.activityCount
            mealCount += day.mealCount
        }

        return HistoryDTO(
            from: filter.from,
            to: filter.to,
            caloriesConsumed: (caloriesConsumed * 10).rounded() / 10,
            caloriesBurned: caloriesBurned,
            activityCount: activityCount,
            mealCount: mealCount,
            days: sortedDays
        )
    }

    // Doit rester identique à MealFood.nutrition()
    private func mealsPerDayQuery(userID: UUID, filter: HistoryFilterDTO) -> SQLQueryString {
        """
        SELECT DATE_FORMAT(meal.date_meal, '%Y-%m-%d') AS day,
               SUM(ROUND(food.calories_food
                   * IF(meal_food.unit_meal_food = 'g',
                        meal_food.quantity_meal_food,
                        meal_food.quantity_meal_food * food.unit_weight_food)
                   / 100, 1)) AS calories,
               COUNT(DISTINCT meal.id_meal) AS meal_count
        FROM meal
        JOIN meal_food ON meal_food.meal_id_meal_food = meal.id_meal
        JOIN food ON food.id_food = meal_food.food_id_meal_food
        WHERE meal.user_id_meal = \(bind: userID)
          AND meal.date_meal BETWEEN \(bind: filter.from) AND \(bind: filter.to)
        GROUP BY day
        """
    }

    // SUM renvoie un DECIMAL : CAST le convertit en entier
    private func activitiesPerDayQuery(userID: UUID, filter: HistoryFilterDTO) -> SQLQueryString {
        """
        SELECT DATE_FORMAT(date_activity, '%Y-%m-%d') AS day,
               COUNT(*) AS activity_count,
               CAST(SUM(IFNULL(calories_burned_activity, 0)) AS SIGNED) AS calories_burned
        FROM activity
        WHERE user_id_activity = \(bind: userID)
          AND date_activity BETWEEN \(bind: filter.from) AND \(bind: filter.to)
        GROUP BY day
        """
    }
}
