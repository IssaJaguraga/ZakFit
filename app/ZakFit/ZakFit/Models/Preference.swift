import Foundation

struct Preference: Decodable, Identifiable {
    let id: UUID
    let name: String
}
