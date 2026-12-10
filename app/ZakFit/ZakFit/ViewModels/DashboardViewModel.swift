import Foundation
import Observation

@Observable
final class DashboardViewModel {
    var firstname = ""
    var dashboard: Dashboard?
    var errorMessage: String?

    func load() async {
        errorMessage = nil
        do {
            let profile: Profile = try await APIService.request("GET", "/profile")
            firstname = profile.firstname
            dashboard = try await APIService.request("GET", "/dashboard?date=\(Date().dayText)")
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    func progress(_ value: Double, goal: Double?) -> Double {
        guard let goal, goal > 0 else {
            return 0
        }
        return min(value / goal, 1)
    }
}
