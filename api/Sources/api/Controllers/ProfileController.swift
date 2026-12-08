import Fluent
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
        guard let user = try await User.find(req.userID(), on: req.db) else {
            throw Abort(.notFound)
        }
        return ProfileDTO(
            lastname: user.lastname,
            firstname: user.firstname,
            email: user.email,
            birthdate: try user.birthdate.map { try Encryption.decrypt($0) },
            gender: try user.gender.map { try Encryption.decrypt($0) },
            height: try user.height.map { try Encryption.decrypt($0) }.flatMap { Double($0) },
            weight: try user.weight.map { try Encryption.decrypt($0) }.flatMap { Double($0) },
            healthGoal: user.healthGoal,
            activityLevel: user.activityLevel
        )
    }

    func updateProfile(req: Request) async throws -> HTTPStatus {
        try ProfileDTO.validate(content: req)
        let dto = try req.content.decode(ProfileDTO.self)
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

        try await UserPreference.query(on: req.db)
            .filter(\.$user.$id == userID)
            .delete()

        for preferenceID in dto.preferenceIDs {
            let userPreference = UserPreference(userID: userID, preferenceID: preferenceID)
            try await userPreference.save(on: req.db)
        }

        return .ok
    }
}
