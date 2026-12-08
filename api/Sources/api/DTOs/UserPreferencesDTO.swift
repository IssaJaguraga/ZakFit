import Vapor

struct UserPreferencesDTO: Content {
    let preferenceIDs: [UUID]
}
