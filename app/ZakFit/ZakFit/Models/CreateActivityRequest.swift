import Foundation

struct CreateActivityRequest: Encodable {
    let type: String
    let duration: Int
    let caloriesBurned: Int?
    let date: String
}
