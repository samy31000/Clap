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
    private static let maximumTentativesRecuperation = 5
    private static let dureeBlocageRecuperation: TimeInterval = 15 * 60

    // MARK: - Gestion des erreurs

    enum ErreurPassword: Error {

        case generationSelImpossible
        case derivationImpossible
        case donneesInvalides
        case generationCodeImpossible
        case motDePasseIncorrect
    }
    
    // MARK: - Résultat de la récupération

    enum ResultatRecuperation {

        case reussie(donnees: Data)

        case codeIncorrect(
            donnees: Data,
            tentativesRestantes: Int
        )

        case bloquee(
            donnees: Data,
            jusquAu: Date
        )

        case codeIndisponible
    }
    

    // MARK: - Structure des données sécurisées

    private struct DonneesAuthentification: Codable {

        // MARK: - Authentification principale

        let version: Int
        let sel: Data
        let verificateur: Data
        let iterations: UInt32

        // MARK: - Récupération du mot de passe

        var recuperation: DonneesRecuperation? = nil
    }

    private struct DonneesRecuperation: Codable {

        let sel: Data
        let verificateur: Data
        let iterations: UInt32
        let dateCreation: Date

        var tentativesEchouees: Int = 0
        var dateBlocageJusqua: Date? = nil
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
    
    // MARK: - Génération du code de récupération

    private static func genererCodeRecuperation() throws -> String {

        var octets = [UInt8](repeating: 0, count: 16)

        let statut = octets.withUnsafeMutableBytes { buffer in

            SecRandomCopyBytes(
                kSecRandomDefault,
                buffer.count,
                buffer.baseAddress!
            )
        }

        guard statut == errSecSuccess else {

            throw ErreurPassword.generationCodeImpossible
        }

        let groupes = stride(
            from: 0,
            to: octets.count,
            by: 2
        ).map { index in

            String(
                format: "%02X%02X",
                Int(octets[index]),
                Int(octets[index + 1])
            )
        }

        return groupes.joined(separator: "-")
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
    
    // MARK: - Renouvellement du mot de passe

    static func renouvelerMotDePasse(
        _ nouveauMotDePasse: String,
        donneesActuelles: Data
    ) throws -> Data {

        // Lecture des données existantes

        let authentificationActuelle = try JSONDecoder().decode(
            DonneesAuthentification.self,
            from: donneesActuelles
        )

        // Vérification de leur intégrité structurelle

        guard authentificationActuelle.version == version,
              authentificationActuelle.sel.count == tailleSel,
              authentificationActuelle.verificateur.count == tailleCle,
              authentificationActuelle.iterations == iterations else {

            throw ErreurPassword.donneesInvalides
        }

        // Génération du nouveau mot de passe sécurisé

        let nouvellesDonnees = try preparerMotDePasse(
            nouveauMotDePasse
        )

        var nouvelleAuthentification = try JSONDecoder().decode(
            DonneesAuthentification.self,
            from: nouvellesDonnees
        )

        // Conservation des données de récupération

        nouvelleAuthentification.recuperation =
            authentificationActuelle.recuperation

        // Encodage de l'enregistrement complet

        return try JSONEncoder().encode(
            nouvelleAuthentification
        )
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
    
    // MARK: - Préparation de la récupération

    static func preparerRecuperation(
        motDePasseActuel: String,
        donnees: Data
    ) throws -> (code: String, donnees: Data) {

        // Vérification du mot de passe actuel

        guard try verifierMotDePasse(
            motDePasseActuel,
            donnees: donnees
        ) else {

            throw ErreurPassword.motDePasseIncorrect
        }

        // Lecture des données existantes

        var authentification = try JSONDecoder().decode(
            DonneesAuthentification.self,
            from: donnees
        )

        // Génération du code et de son sel

        let code = try genererCodeRecuperation()
        let sel = try genererSel()

        // Dérivation cryptographique du code

        let verificateur = try deriverMotDePasse(
            code,
            sel: sel,
            iterations: iterations
        )

        // Enregistrement des données de récupération

        authentification.recuperation = DonneesRecuperation(
            sel: sel,
            verificateur: verificateur,
            iterations: iterations,
            dateCreation: Date()
        )

        // Encodage des données complètes

        let nouvellesDonnees = try JSONEncoder().encode(
            authentification
        )

        return (
            code: code,
            donnees: nouvellesDonnees
        )
    }
    
    // MARK: - Normalisation du code de récupération

    private static func normaliserCodeRecuperation(
        _ code: String
    ) -> String? {

        let codeNormalise = code
            .uppercased()
            .filter { !$0.isWhitespace && $0 != "-" }

        let caracteresAutorises = Set("0123456789ABCDEF")

        guard codeNormalise.count == 32,
              codeNormalise.allSatisfy({
                  caracteresAutorises.contains($0)
              }) else {

            return nil
        }

        let caracteres = Array(codeNormalise)

        return stride(
            from: 0,
            to: caracteres.count,
            by: 4
        ).map { index in

            String(caracteres[index..<(index + 4)])

        }.joined(separator: "-")
    }
    
    // MARK: - Récupération du mot de passe

    static func reinitialiserMotDePasse(
        code: String,
        nouveauMotDePasse: String,
        donnees: Data
    ) throws -> ResultatRecuperation {

        // 1. Validation du nouveau mot de passe

        guard nouveauMotDePasse.count >= 14 else {

            throw ErreurPassword.donneesInvalides
        }

        // 2. Lecture des données d'authentification

        var authentification = try JSONDecoder().decode(
            DonneesAuthentification.self,
            from: donnees
        )

        guard authentification.version == version,
              authentification.sel.count == tailleSel,
              authentification.verificateur.count == tailleCle,
              authentification.iterations == iterations else {

            throw ErreurPassword.donneesInvalides
        }

        // 3. Vérification de l'existence du code

        guard var recuperation = authentification.recuperation else {

            return .codeIndisponible
        }

        guard recuperation.sel.count == tailleSel,
              recuperation.verificateur.count == tailleCle,
              recuperation.iterations == iterations,
              recuperation.tentativesEchouees >= 0,
              recuperation.tentativesEchouees <=
                  maximumTentativesRecuperation else {

            throw ErreurPassword.donneesInvalides
        }

        // 4. Vérification du blocage temporaire

        let maintenant = Date()

        if let dateBlocage = recuperation.dateBlocageJusqua {

            if dateBlocage > maintenant {

                return .bloquee(
                    donnees: donnees,
                    jusquAu: dateBlocage
                )
            }

            recuperation.dateBlocageJusqua = nil
            recuperation.tentativesEchouees = 0
        }

        // 5. Vérification cryptographique du code

        var codeValide = false

        if let codeNormalise = normaliserCodeRecuperation(code) {

            let verificateur = try deriverMotDePasse(
                codeNormalise,
                sel: recuperation.sel,
                iterations: recuperation.iterations
            )

            codeValide = comparer(
                verificateur,
                recuperation.verificateur
            )
        }

        // 6. Traitement d'une tentative incorrecte

        guard codeValide else {

            recuperation.tentativesEchouees += 1

            if recuperation.tentativesEchouees >=
                maximumTentativesRecuperation {

                let dateBlocage = maintenant.addingTimeInterval(
                    dureeBlocageRecuperation
                )

                recuperation.dateBlocageJusqua = dateBlocage

                authentification.recuperation = recuperation

                return .bloquee(
                    donnees: try JSONEncoder().encode(authentification),
                    jusquAu: dateBlocage
                )
            }

            authentification.recuperation = recuperation

            return .codeIncorrect(
                donnees: try JSONEncoder().encode(authentification),
                tentativesRestantes:
                    maximumTentativesRecuperation -
                    recuperation.tentativesEchouees
            )
        }

        // 7. Génération du nouveau vérificateur

        let nouvellesDonnees = try preparerMotDePasse(
            nouveauMotDePasse
        )

        // 8. Le nouvel enregistrement ne contient
        // plus les anciennes données de récupération.

        return .reussie(donnees: nouvellesDonnees)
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
