import Fluent
import Vapor

final class MealFood: Model, @unchecked Sendable {
    static let schema = "meal_food"

    @ID(custom: "id_meal_food") var id: UUID?
    @Parent(key: "meal_id_meal_food") var meal: Meal
    @Parent(key: "food_id_meal_food") var food: Food
    @Field(key: "quantity_meal_food") var quantity: Double
    @Field(key: "unit_meal_food") var unit: String

    init() {}

    init(mealID: UUID, foodID: UUID, quantity: Double, unit: String) {
        self.$meal.id = mealID
        self.$food.id = foodID
        self.quantity = quantity
        self.unit = unit
    }
}
