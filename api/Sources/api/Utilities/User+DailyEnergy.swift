import Vapor

extension User {
    func age() throws -> Int? {
        guard let birthdate else { return nil }
        let birthdateText = try Encryption.decrypt(birthdate)
        guard let date = try? Date(birthdateText, strategy: .iso8601.year().month().day()) else {
            return nil
        }
        return Calendar.current.dateComponents([.year], from: date, to: Date()).year
    }

    // Métabolisme de base (formule de Mifflin-St Jeor) × coefficient d'activité. nil si le profil est incomplet.
    func dailyEnergy() throws -> Int? {
        guard let age = try age(),
              let genderText = try gender.map({ try Encryption.decrypt($0) }),
              let heightValue = try height.map({ try Encryption.decrypt($0) }).flatMap({ Double($0) }),
              let weightValue = try weight.map({ try Encryption.decrypt($0) }).flatMap({ Double($0) }),
              let activityLevel else {
            return nil
        }

        let genderAdjustment = genderText == "homme" ? 5.0 : -161.0
        let basalMetabolism = 10 * weightValue + 6.25 * heightValue - 5 * Double(age) + genderAdjustment

        let activityFactors = ["sédentaire": 1.2, "léger": 1.375, "modéré": 1.55, "actif": 1.725, "très actif": 1.9]
        guard let activityFactor = activityFactors[activityLevel] else {
            return nil
        }
        return Int((basalMetabolism * activityFactor).rounded())
    }
}
