import Foundation

struct APIError: Error {
    let message: String
}

private struct ErrorResponse: Decodable {
    let reason: String
}

// Tous les appels à l'API passent par ici
struct APIService {
    // Le simulateur utilise le réseau du Mac, donc localhost pointe vers l'API lancée sur le Mac
    private static let baseURL = "http://localhost:8080"

    static func request<T: Decodable>(_ method: String, _ path: String, body: (any Encodable)? = nil) async throws -> T {
        let data = try await send(method, path, body: body)
        return try JSONDecoder().decode(T.self, from: data)
    }

    @discardableResult
    static func send(_ method: String, _ path: String, body: (any Encodable)? = nil) async throws -> Data {
        guard let url = URL(string: baseURL + path) else {
            throw APIError(message: "Adresse invalide")
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = KeychainService.read() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError(message: "Réponse invalide du serveur")
        }

        // Si le token a expiré, on déconnecte l'utilisateur
        if httpResponse.statusCode == 401 && KeychainService.read() != nil {
            SessionViewModel.shared.logout()
            throw APIError(message: "Ta session a expiré, reconnecte-toi.")
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            // On récupère le message d'erreur envoyé par l'API pour l'afficher
            let error = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError(message: error?.reason ?? "Erreur du serveur")
        }
        return data
    }
}
