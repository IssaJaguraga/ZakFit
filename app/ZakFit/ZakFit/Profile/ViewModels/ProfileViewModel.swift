import Foundation
import Observation

@Observable
final class ProfileViewModel {
    let genders = ["homme", "femme"]
    let healthGoals = ["perte de poids", "prise de masse", "maintien"]
    let activityLevels = ["sédentaire", "léger", "modéré", "actif", "très actif"]

    var lastname = ""
    var firstname = ""
    var email = ""
    var hasBirthdate = false
    var birthdate = Date()
    var gender = ""
    var height = ""
    var weight = ""
    var healthGoal = ""
    var activityLevel = ""
    var reminderTime = Date()

    var preferences: [Preference] = []
    var selectedPreferences: Set<UUID> = []

    var message: String?
    var errorMessage: String?
    var isLoading = false
    // On charge le profil une seule fois, pour ne pas effacer ce que l'utilisateur est en train de modifier
    private var isLoaded = false

    func load() async {
        if isLoaded {
            return
        }
        do {
            let profile: Profile = try await APIService.request("GET", "/profile")
            lastname = profile.lastname
            firstname = profile.firstname
            email = profile.email
            if let text = profile.birthdate, let date = Date(dayText: text) {
                hasBirthdate = true
                birthdate = date
            }
            gender = profile.gender ?? ""
            height = profile.height.map { String($0) } ?? ""
            weight = profile.weight.map { String(format: "%g", $0) } ?? ""
            healthGoal = profile.healthGoal ?? ""
            activityLevel = profile.activityLevel ?? ""
            reminderTime = date(fromTime: profile.reminderTime)

            preferences = try await APIService.request("GET", "/preferences")
            let mine: [Preference] = try await APIService.request("GET", "/profile/preferences")
            selectedPreferences = Set(mine.map { $0.id })
            isLoaded = true
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    func toggle(_ preference: Preference) {
        if selectedPreferences.contains(preference.id) {
            selectedPreferences.remove(preference.id)
        } else {
            selectedPreferences.insert(preference.id)
        }
    }

    func save() async {
        email = email.trimmingCharacters(in: .whitespaces)
        message = nil
        errorMessage = nil

        if lastname.isEmpty || lastname.count > 50 || firstname.isEmpty || firstname.count > 50 {
            errorMessage = "Le nom et le prénom doivent faire entre 1 et 50 caractères"
            return
        }
        if email.wholeMatch(of: /.+@.+\..+/) == nil {
            errorMessage = "Adresse e-mail invalide"
            return
        }
        var heightValue: Int?
        if !height.isEmpty {
            guard let value = Int(height), (50...250).contains(value) else {
                errorMessage = "La taille doit être entre 50 et 250 cm"
                return
            }
            heightValue = value
        }
        var weightValue: Double?
        if !weight.isEmpty {
            guard let value = weight.number, (20...300).contains(value) else {
                errorMessage = "Le poids doit être entre 20 et 300 kg"
                return
            }
            weightValue = value
        }

        let profile = Profile(
            lastname: lastname,
            firstname: firstname,
            email: email,
            birthdate: hasBirthdate ? birthdate.dayText : nil,
            gender: gender.isEmpty ? nil : gender,
            height: heightValue,
            weight: weightValue,
            healthGoal: healthGoal.isEmpty ? nil : healthGoal,
            activityLevel: activityLevel.isEmpty ? nil : activityLevel,
            reminderTime: timeText(reminderTime)
        )

        isLoading = true
        defer { isLoading = false }
        do {
            try await APIService.send("PUT", "/profile", body: profile)
            try await APIService.send("PUT", "/profile/preferences", body: UserPreferencesRequest(preferenceIDs: Array(selectedPreferences)))
            await NotificationService.scheduleDailyReminder(at: reminderTime)
            message = "Profil enregistré"
        } catch let error as APIError {
            errorMessage = error.message
        } catch {
            errorMessage = "Une erreur est survenue, réessaie plus tard."
        }
    }

    private func date(fromTime text: String) -> Date {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else {
            return Date()
        }
        return Calendar.current.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: Date()) ?? Date()
    }

    // L'API attend l'heure au format 18:00
    private func timeText(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
    }
}
