import Fluent
import Vapor

struct FoodController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let foods = routes.grouped("foods")
        foods.get(use: getFoods)
        foods.post(use: createFood)
    }

    func getFoods(req: Request) async throws -> [FoodDTO] {
        let filter = try req.query.decode(FoodFilterDTO.self)
        let userID = try req.userID()

        let query = Food.query(on: req.db)
            .group(.or) { group in
                group.filter(\.$user.$id == nil)
                group.filter(\.$user.$id == userID)
            }
        if let search = filter.search {
            query.filter(\.$name ~~ search)
        }

        let foods = try await query.sort(\.$name).all()
        return try foods.map { try makeFoodDTO($0) }
    }

    func createFood(req: Request) async throws -> FoodDTO {
        try CreateFoodDTO.validate(content: req)
        let dto = try req.content.decode(CreateFoodDTO.self)

        let food = Food(
            userID: try req.userID(),
            name: dto.name,
            calories: dto.calories,
            proteins: dto.proteins,
            carbs: dto.carbs,
            fats: dto.fats,
            unitWeight: dto.unitWeight
        )
        try await food.save(on: req.db)

        return try makeFoodDTO(food)
    }

    private func makeFoodDTO(_ food: Food) throws -> FoodDTO {
        FoodDTO(
            id: try food.requireID(),
            name: food.name,
            calories: food.calories,
            proteins: food.proteins,
            carbs: food.carbs,
            fats: food.fats,
            unitWeight: food.unitWeight
        )
    }
}
