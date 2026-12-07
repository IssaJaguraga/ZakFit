import Vapor

struct ProfileDTO: Content {
    let lastname: String
    let firstname: String
    let email: String
}
