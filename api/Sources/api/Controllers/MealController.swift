import Fluent
import Vapor

struct MealController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let meals = routes.grouped("meals")
        meals.get(use: getMeals)
        meals.post(use: createMeal)
    }

    func getMeals(req: Request) async throws -> DayMealsDTO {
        let filter = try req.query.decode(MealFilterDTO.self)
        let userID = try req.userID()
        let date = try Date(day: filter.date)

        let query = Meal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$date == date)
            .with(\.$mealFoods) { $0.with(\.$food) }
        if let type = filter.type {
            query.filter(\.$type == type)
        }

        let meals = try await query.all()
        let mealDTOs = try meals.map { try makeMealDTO($0) }
        return DayMealsDTO(
            date: filter.date,
            meals: mealDTOs,
            total: NutritionDTO.sum(mealDTOs.map { $0.total })
        )
    }

    func createMeal(req: Request) async throws -> MealDTO {
        try CreateMealDTO.validate(content: req)
        let dto = try req.content.decode(CreateMealDTO.self)
        let userID = try req.userID()
        let date = try Date(day: dto.date)

        let foodIDs = dto.foods.map { $0.foodID }
        if Set(foodIDs).count != foodIDs.count {
            throw Abort(.badRequest, reason: "Un aliment ne peut apparaître qu'une fois dans un repas")
        }
        for item in dto.foods {
            try await checkMealFood(item, userID: userID, req: req)
        }

        let meal = Meal(userID: userID, type: dto.type, date: date)
        try await req.db.transaction { database in
            try await meal.save(on: database)
            for item in dto.foods {
                let mealFood = MealFood(mealID: try meal.requireID(), foodID: item.foodID, quantity: item.quantity, unit: item.unit)
                try await mealFood.save(on: database)
            }
        }

        let mealID = try meal.requireID()
        let savedMeal = try await Meal.query(on: req.db)
            .filter(\.$id == mealID)
            .with(\.$mealFoods) { $0.with(\.$food) }
            .first()
        guard let savedMeal else {
            throw Abort(.internalServerError)
        }
        return try makeMealDTO(savedMeal)
    }

    private func checkMealFood(_ item: CreateMealFoodDTO, userID: UUID, req: Request) async throws {
        guard let food = try await Food.find(item.foodID, on: req.db),
              food.$user.id == nil || food.$user.id == userID else {
            throw Abort(.badRequest, reason: "Aliment inconnu")
        }
        guard item.unit == "g" || item.unit == "unité" else {
            throw Abort(.badRequest, reason: "L'unité doit être g ou unité")
        }
        if item.unit == "g" && (item.quantity < 0.1 || item.quantity > 2000) {
            throw Abort(.badRequest, reason: "La quantité doit être comprise entre 0.1 et 2000 g")
        }
        if item.unit == "unité" && (item.quantity < 0.1 || item.quantity > 30) {
            throw Abort(.badRequest, reason: "La quantité doit être comprise entre 0.1 et 30 unités")
        }
        if item.unit == "unité" && food.unitWeight == nil {
            throw Abort(.badRequest, reason: "\(food.name) ne se compte pas en unités")
        }
    }

    private func makeMealDTO(_ meal: Meal) throws -> MealDTO {
        let foods = meal.mealFoods.sorted { $0.food.name < $1.food.name }.map {
            MealFoodDTO(
                foodID: $0.$food.id,
                name: $0.food.name,
                quantity: $0.quantity,
                unit: $0.unit,
                nutrition: $0.nutrition()
            )
        }
        return MealDTO(
            id: try meal.requireID(),
            type: meal.type,
            date: meal.date.dayText,
            foods: foods,
            total: meal.total()
        )
    }
}
