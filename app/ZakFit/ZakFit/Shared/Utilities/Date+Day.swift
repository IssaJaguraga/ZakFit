import Foundation

extension Date {
    // Date au format attendu par l'API, à l'heure du téléphone
    var dayText: String {
        formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
    }

    var fullDateText: String {
        let text = formatted(.dateTime.weekday(.wide).day().month(.wide).year().locale(Locale(identifier: "fr_FR")))
        return text.prefix(1).uppercased() + text.dropFirst()
    }
    
    var shortDateText: String {
        let text = formatted(.dateTime.weekday(.abbreviated).day().month(.wide).year().locale(Locale(identifier: "fr_FR")))
        return text.prefix(1).uppercased() + text.dropFirst()
    }
    
    init?(dayText: String) {
        guard let date = try? Date(dayText, strategy: Date.ISO8601FormatStyle(timeZone: .current).year().month().day()) else {
            return nil
        }
        self = date
    }
}
