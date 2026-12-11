import Crypto
import Vapor

// Chiffre et déchiffre les données sensibles du profil
enum Encryption {
    static func encrypt(_ value: String) throws -> String {
        let box = try AES.GCM.seal(Data(value.utf8), using: key())
        guard let combined = box.combined else {
            throw Abort(.internalServerError)
        }
        return combined.base64EncodedString()
    }

    static func decrypt(_ value: String) throws -> String {
        guard let data = Data(base64Encoded: value) else {
            throw Abort(.internalServerError)
        }
        let box = try AES.GCM.SealedBox(combined: data)
        let decrypted = try AES.GCM.open(box, using: key())
        return String(decoding: decrypted, as: UTF8.self)
    }

    private static func key() throws -> SymmetricKey {
        guard let base64 = Environment.get("ENCRYPTION_KEY"),
              let data = Data(base64Encoded: base64) else {
            throw Abort(.internalServerError, reason: "ENCRYPTION_KEY manquante dans le .env")
        }
        return SymmetricKey(data: data)
    }
}
