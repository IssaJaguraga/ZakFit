import Foundation

struct MealItem: Identifiable {
    let food: Food
    var quantity = ""
    var unit = "g"

    var id: UUID {
        food.id
    }
}
