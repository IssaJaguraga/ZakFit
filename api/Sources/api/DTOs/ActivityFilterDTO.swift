import Vapor

struct ActivityFilterDTO: Content {
    let type: String?
    let minDuration: Int?
    let from: String?
    let to: String?
    let sort: String?
    let order: String?
}
