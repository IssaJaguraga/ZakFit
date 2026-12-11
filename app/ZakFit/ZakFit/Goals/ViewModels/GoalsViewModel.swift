import Foundation
import Observation

@Observable
final class GoalsViewModel {
    let activityTypes = ["cardio", "musculation", "natation", "marche"]

    var calorieMode = "manuel"
    var computedCalories: Int?
    var dailyCalories = ""
    var proteins = ""
    var carbs = ""
    var fats = ""
    var weeklySessions = ""
    var caloriesBurned = ""
    var dailyMinutes = ""
    var sessionCalories = ""
    var activityType = ""

    var message: String?
    var errorMessage: String?
    var isLoading = false

    func load() async {
        do {
            let goal: Goal = try await APIService.request("GET", "/goals")
            calorieMode = goal.calorieMode
            if goal.calorieMode == "automatique" {
                computedCalories = goal.dailyCalories
            } else {
                dailyCalories = goal.dailyCalories.map { String($0) } ?? ""
            }
            proteins = goal.proteins.map { String(format: "%g", $0) } ?? ""
            carbs = goal.carbs.map { String(format: "%g", $0) } ?? ""
            fats = goal.fats.map { String(format: "%g", $0) } ?? ""
            weeklySessions = goal.weeklySessions.map { String($0) } ?? ""
            caloriesBurned = goal.caloriesBurned.map { String($0) } ?? ""
            dailyMinutes = goal.dailyMinutes.map { String($0) } ?? ""
            sessionCalories = goal.sessionCalories.map { String($0) } ?? ""
            activityType = goal.activityType ?? ""
        } catch let error as APIError {
            // Un nouvel utilisateur n'a pas encore d'objectif, ce n'est pas une erreur
            if error.message != "Aucun objectif défini" {
                errorMessage = error.message
            }
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    func save() async {
        message = nil
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let goal = Goal(
                calorieMode: calorieMode,
                dailyCalories: calorieMode == "manuel" ? try integer(dailyCalories, 1000...8000, "Calories par jour") : nil,
                proteins: try decimal(proteins, 1...400, "Protéines"),
                carbs: try decimal(carbs, 1...1000, "Glucides"),
                fats: try decimal(fats, 1...300, "Lipides"),
                weeklySessions: try integer(weeklySessions, 1...14, "Séances par semaine"),
                caloriesBurned: try integer(caloriesBurned, 1...5000, "Calories brûlées par jour"),
                dailyMinutes: try integer(dailyMinutes, 1...600, "Minutes par jour"),
                sessionCalories: try integer(sessionCalories, 1...3000, "Calories par séance"),
                activityType: activityType.isEmpty ? nil : activityType
            )
            if goal.calorieMode == "manuel" && goal.dailyCalories == nil {
                throw APIError(message: "L'objectif de calories est obligatoire en mode manuel")
            }
            try await APIService.send("PUT", "/goals", body: goal)
            message = "Objectifs enregistrés"
            // On recharge pour afficher les calories calculées en mode automatique
            await load()
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    private func integer(_ text: String, _ range: ClosedRange<Int>, _ name: String) throws -> Int? {
        if text.isEmpty {
            return nil
        }
        guard let value = Int(text), range.contains(value) else {
            throw APIError(message: "\(name) : entre \(range.lowerBound) et \(range.upperBound)")
        }
        return value
    }

    private func decimal(_ text: String, _ range: ClosedRange<Double>, _ name: String) throws -> Double? {
        if text.isEmpty {
            return nil
        }
        guard let value = text.number, range.contains(value) else {
            throw APIError(message: "\(name) : entre \(Int(range.lowerBound)) et \(Int(range.upperBound))")
        }
        return value
    }
}
