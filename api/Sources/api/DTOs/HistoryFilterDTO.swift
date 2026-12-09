import Vapor

struct HistoryFilterDTO: Content {
    let from: String
    let to: String
}
