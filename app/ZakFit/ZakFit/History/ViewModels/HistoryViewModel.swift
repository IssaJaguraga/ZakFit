import Foundation
import Observation

@Observable
final class HistoryViewModel {
    var periodDays = 7
    var toDate = Date()
    var fromDate = Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()
    var history: History?
    var errorMessage: String?

    var periodText: String {
        let french = Locale(identifier: "fr_FR")
        let start = fromDate.formatted(.dateTime.day().month(.abbreviated).locale(french))
        let end = toDate.formatted(.dateTime.day().month(.abbreviated).year().locale(french))
        return "\(start) - \(end)"
    }

    func load() async {
        errorMessage = nil
        do {
            history = try await APIService.request("GET", "/history?from=\(fromDate.dayText)&to=\(toDate.dayText)")
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    func selectPeriod(days: Int) async {
        periodDays = days
        toDate = Date()
        fromDate = Calendar.current.date(byAdding: .day, value: -(days - 1), to: toDate) ?? toDate
        await load()
    }

    func move(by direction: Int) async {
        let shift = direction * periodDays
        let newToDate = Calendar.current.date(byAdding: .day, value: shift, to: toDate) ?? toDate
        // On ne peut pas avancer après aujourd'hui
        if newToDate > Date() {
            await selectPeriod(days: periodDays)
            return
        }
        toDate = newToDate
        fromDate = Calendar.current.date(byAdding: .day, value: shift, to: fromDate) ?? fromDate
        await load()
    }

    func dayText(_ day: DayHistory) -> String {
        Date(dayText: day.date)?.shortDateText ?? day.date
    }
}
