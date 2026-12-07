//
//  PasswordService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 07/12/2026.
//

import Foundation
import Security
import CommonCrypto

struct PasswordService {

    // MARK: - Configuration cryptographique

    private static let tailleSel = 32
    private static let tailleCle = 32
    private static let iterations: UInt32 = 600_000
    private static let version = 1

    // MARK: - Gestion des erreurs

    enum ErreurPassword: Error {

        case generationSelImpossible
        case derivationImpossible
        case donneesInvalides
    }

    // MARK: - Structure des données sécurisées

    private struct DonneesAuthentification: Codable {

        let version: Int
        let sel: Data
        let verificateur: Data
        let iterations: UInt32
    }

    // MARK: - Génération du sel

    private static func genererSel() throws -> Data {

        var sel = Data(count: tailleSel)

        let statut = sel.withUnsafeMutableBytes { buffer in

            SecRandomCopyBytes(
                kSecRandomDefault,
                tailleSel,
                buffer.baseAddress!
            )
        }

        guard statut == errSecSuccess else {

            throw ErreurPassword.generationSelImpossible
        }

        return sel
    }

    // MARK: - Dérivation cryptographique

    private static func deriverMotDePasse(
        _ motDePasse: String,
        sel: Data,
        iterations: UInt32
    ) throws -> Data {

        let password = Array(motDePasse.utf8)
        let salt = Array(sel)

        var cle = [UInt8](
            repeating: 0,
            count: tailleCle
        )

        let statut = CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2),
            password,
            password.count,
            salt,
            salt.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
            iterations,
            &cle,
            tailleCle
        )

        guard statut == kCCSuccess else {

            throw ErreurPassword.derivationImpossible
        }

        return Data(cle)
    }

    // MARK: - Préparation des données d'authentification

    static func preparerMotDePasse(
        _ motDePasse: String
    ) throws -> Data {

        let sel = try genererSel()

        let verificateur = try deriverMotDePasse(
            motDePasse,
            sel: sel,
            iterations: iterations
        )

        let donnees = DonneesAuthentification(
            version: version,
            sel: sel,
            verificateur: verificateur,
            iterations: iterations
        )

        return try JSONEncoder().encode(donnees)
    }

    // MARK: - Vérification du mot de passe

    static func verifierMotDePasse(
        _ motDePasse: String,
        donnees: Data
    ) throws -> Bool {

        let authentification = try JSONDecoder().decode(
            DonneesAuthentification.self,
            from: donnees
        )

        guard authentification.version == version,
              authentification.sel.count == tailleSel,
              authentification.verificateur.count == tailleCle,
              authentification.iterations == iterations else {

            throw ErreurPassword.donneesInvalides
        }

        let verificateur = try deriverMotDePasse(
            motDePasse,
            sel: authentification.sel,
            iterations: authentification.iterations
        )

        return comparer(
            verificateur,
            authentification.verificateur
        )
    }

    // MARK: - Comparaison sans arrêt anticipé

    private static func comparer(
        _ premier: Data,
        _ second: Data
    ) -> Bool {

        guard premier.count == second.count else {

            return false
        }

        var difference: UInt8 = 0

        for (a, b) in zip(premier, second) {

            difference |= a ^ b
        }

        return difference == 0
    }
}
