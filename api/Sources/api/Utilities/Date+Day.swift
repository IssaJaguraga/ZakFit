import Vapor

extension Date {
    // Crée une date à partir d'un texte AAAA-MM-JJ
    init(day: String) throws {
        guard let date = try? Date(day, strategy: .iso8601.year().month().day()),
              date.dayText == day else {
            throw Abort(.badRequest, reason: "Date invalide, format attendu : AAAA-MM-JJ")
        }
        self = date
    }

    // La date au format AAAA-MM-JJ
    var dayText: String {
        formatted(.iso8601.year().month().day())
    }
}
