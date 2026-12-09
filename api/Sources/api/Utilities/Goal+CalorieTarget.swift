import Vapor

extension Goal {
    // Objectif calorique : saisi en mode manuel, calculé avec le profil en mode automatique
    func calorieTarget(for user: User) throws -> Int? {
        calorieMode == "automatique" ? try user.dailyEnergy() : dailyCalories
    }
}
