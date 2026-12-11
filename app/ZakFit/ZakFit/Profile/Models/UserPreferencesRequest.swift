import Foundation

struct UserPreferencesRequest: Encodable {
    let preferenceIDs: [UUID]
}
