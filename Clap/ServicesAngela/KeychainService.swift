//
//  KeychainService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 07/12/2026.
//

import Foundation
import Security

struct KeychainService {

    // MARK: - Configuration

    private static let service = "CLAP.auth.local"

    // MARK: - Gestion des erreurs

    enum ErreurKeychain: Error {

        case erreurSysteme(OSStatus)
        case donneesInvalides
    }

    // MARK: - Requête de base

    private static func requete(
        email: String
    ) -> [String: Any] {

        [
            kSecClass as String:
                kSecClassGenericPassword,

            kSecAttrService as String:
                service,

            kSecAttrAccount as String:
                email
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
        ]
    }

    // MARK: - Enregistrement

    static func enregistrer(
        donnees: Data,
        email: String
    ) throws {

        var query = requete(email: email)

        query[kSecValueData as String] = donnees

        query[kSecAttrAccessible as String] =
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let statut = SecItemAdd(
            query as CFDictionary,
            nil
        )

        guard statut == errSecSuccess else {

            throw ErreurKeychain.erreurSysteme(statut)
        }
    }

    // MARK: - Lecture

    static func lire(
        email: String
    ) throws -> Data? {

        var query = requete(email: email)

        query[kSecReturnData as String] = true

        query[kSecMatchLimit as String] =
            kSecMatchLimitOne

        var resultat: CFTypeRef?

        let statut = SecItemCopyMatching(
            query as CFDictionary,
            &resultat
        )

        if statut == errSecItemNotFound {

            return nil
        }

        guard statut == errSecSuccess else {

            throw ErreurKeychain.erreurSysteme(statut)
        }

        guard let donnees = resultat as? Data else {

            throw ErreurKeychain.donneesInvalides
        }

        return donnees
    }
    
    // MARK: - Mise à jour

    static func mettreAJour(
        donnees: Data,
        email: String
    ) throws {

        let query = requete(email: email)

        let attributs: [String: Any] = [

            kSecValueData as String: donnees
        ]

        let statut = SecItemUpdate(
            query as CFDictionary,
            attributs as CFDictionary
        )

        guard statut == errSecSuccess else {

            throw ErreurKeychain.erreurSysteme(statut)
        }
    }

    // MARK: - Suppression

    static func supprimer(
        email: String
    ) throws {

        let query = requete(email: email)

        let statut = SecItemDelete(
            query as CFDictionary
        )

        guard statut == errSecSuccess ||
              statut == errSecItemNotFound else {

            throw ErreurKeychain.erreurSysteme(statut)
        }
    }
}
