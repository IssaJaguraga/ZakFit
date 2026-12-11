import Foundation

struct Food: Decodable, Identifiable {
    let id: UUID
    let name: String
    let calories: Double
    let proteins: Double
    let carbs: Double
    let fats: Double
    let unitWeight: Double?
}
