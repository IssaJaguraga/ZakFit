import Foundation

struct Activity: Decodable, Identifiable {
    let id: UUID
    let type: String
    let duration: Int
    let caloriesBurned: Int?
    let date: String
}
