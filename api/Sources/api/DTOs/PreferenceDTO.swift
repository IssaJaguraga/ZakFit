import Vapor

struct PreferenceDTO: Content {
    let id: UUID
    let name: String
}
