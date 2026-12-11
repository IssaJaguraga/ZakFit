import Foundation

struct RegisterRequest: Encodable {
    let lastname: String
    let firstname: String
    let email: String
    let password: String
}
