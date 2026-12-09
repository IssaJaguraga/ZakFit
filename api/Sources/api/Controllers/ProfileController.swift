import Fluent
import SQLKit
import Vapor

struct ProfileController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let profile = routes.grouped("profile")
        profile.get(use: getProfile)
        profile.put(use: updateProfile)
        profile.put("password", use: updatePassword)
        profile.get("preferences", use: getUserPreferences)
        profile.put("preferences", use: updateUserPreferences)
    }

    func getProfile(req: Request) async throws -> ProfileDTO {
        let userID = try req.userID()
        guard let user = try await User.find(userID, on: req.db) else {
            throw Abort(.notFound)
        }
        let reminderTime = try await getReminderTime(userID: userID, req: req)

        return ProfileDTO(
            lastname: user.lastname,
            firstname: user.firstname,
            email: user.email,
            birthdate: try user.birthdate.map { try Encryption.decrypt($0) },
            gender: try user.gender.map { try Encryption.decrypt($0) },
            height: try user.height.map { try Encryption.decrypt($0) }.flatMap { Int($0) },
            weight: try user.weight.map { try Encryption.decrypt($0) }.flatMap { Double($0) },
            healthGoal: user.healthGoal,
            activityLevel: user.activityLevel,
            reminderTime: reminderTime
        )
    }

    func updateProfile(req: Request) async throws -> HTTPStatus {
        try ProfileDTO.validate(content: req)
        let dto = try req.content.decode(ProfileDTO.self)
        if let birthdate = dto.birthdate {
            let date = try Date(day: birthdate)
            if date > Date() {
                throw Abort(.badRequest, reason: "La date de naissance ne peut pas être dans le futur")
            }
        }
        guard let user = try await User.find(req.userID(), on: req.db) else {
            throw Abort(.notFound)
        }

        if dto.email != user.email {
            let existingUser = try await User.query(on: req.db)
                .filter(\.$email == dto.email)
                .first()
            if existingUser != nil {
                throw Abort(.conflict, reason: "Cet email est déjà utilisé")
            }
        }

        user.lastname = dto.lastname
        user.firstname = dto.firstname
        user.email = dto.email
        user.birthdate = try dto.birthdate.map { try Encryption.encrypt($0) }
        user.gender = try dto.gender.map { try Encryption.encrypt($0) }
        user.height = try dto.height.map { try Encryption.encrypt(String($0)) }
        user.weight = try dto.weight.map { try Encryption.encrypt(String($0)) }
        user.healthGoal = dto.healthGoal
        user.activityLevel = dto.activityLevel
        try await user.save(on: req.db)
        try await updateReminderTime(dto.reminderTime, userID: user.requireID(), req: req)

        return .ok
    }

    func updatePassword(req: Request) async throws -> HTTPStatus {
        try PasswordDTO.validate(content: req)
        let dto = try req.content.decode(PasswordDTO.self)
        guard let user = try await User.find(req.userID(), on: req.db) else {
            throw Abort(.notFound)
        }

        user.password = try Bcrypt.hash(dto.password)
        try await user.save(on: req.db)

        return .ok
    }

    func getUserPreferences(req: Request) async throws -> [PreferenceDTO] {
        let userID = try req.userID()
        let userPreferences = try await UserPreference.query(on: req.db)
            .filter(\.$user.$id == userID)
            .with(\.$preference)
            .all()
        return try userPreferences.map {
            PreferenceDTO(id: try $0.preference.requireID(), name: $0.preference.name)
        }
    }

    func updateUserPreferences(req: Request) async throws -> HTTPStatus {
        let dto = try req.content.decode(UserPreferencesDTO.self)
        let userID = try req.userID()

        if Set(dto.preferenceIDs).count != dto.preferenceIDs.count {
            throw Abort(.badRequest, reason: "Une préférence ne peut être choisie qu'une fois")
        }

        let knownCount = try await Preference.query(on: req.db)
            .filter(\.$id ~~ dto.preferenceIDs)
            .count()
        if knownCount != dto.preferenceIDs.count {
            throw Abort(.badRequest, reason: "Préférence inconnue")
        }

        try await req.db.transaction { database in
            try await UserPreference.query(on: database)
                .filter(\.$user.$id == userID)
                .delete()
            for preferenceID in dto.preferenceIDs {
                let userPreference = UserPreference(userID: userID, preferenceID: preferenceID)
                try await userPreference.save(on: database)
            }
        }

        return .ok
    }

    private func getReminderTime(userID: UUID, req: Request) async throws -> String {
        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(.internalServerError)
        }
        let query: SQLQueryString = """
            SELECT TIME_FORMAT(reminder_time_user, '%H:%i') AS reminder_time
            FROM user
            WHERE id_user = \(bind: userID)
            """
        guard let row = try await sql.raw(query).first() else {
            throw Abort(.notFound)
        }
        return try row.decode(column: "reminder_time", as: String.self)
    }

    private func updateReminderTime(_ reminderTime: String, userID: UUID, req: Request) async throws {
        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(.internalServerError)
        }
        let query: SQLQueryString = """
            UPDATE user
            SET reminder_time_user = \(bind: reminderTime)
            WHERE id_user = \(bind: userID)
            """
        try await sql.raw(query).run()
    }
}
