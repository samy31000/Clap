//
//  InitialisationAdministrateurService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//


#if DEBUG

import Foundation

@MainActor
struct InitialisationAdministrateurService {

    // MARK: - Configuration

    private static let email = "administrateur@clap.fr"

    private static let variableEnvironnement =
        "CLAP_ADMIN_INITIAL_PASSWORD"

    // MARK: - Résultat de l'initialisation

    enum ResultatInitialisation {

        case nonDemandee
        case compteExistant
        case compteCree
    }

    // MARK: - Gestion des erreurs

    enum ErreurInitialisation: Error {

        case motDePasseInvalide
        case authentificationOrpheline
        case authentificationManquante
        case echecCompensation
    }

    // MARK: - Initialisation du compte administrateur

    static func initialiser(
        repository: ProfilRepository
    ) throws -> ResultatInitialisation {

        // 1. Vérification de la demande d'initialisation

        guard let motDePasse = ProcessInfo.processInfo
            .environment[variableEnvironnement] else {

            return .nonDemandee
        }

        // 2. Protection du compte administrateur existant

        if try repository.rechercherProfil(email: email) != nil {

            guard try KeychainService.lire(email: email) != nil else {

                throw ErreurInitialisation.authentificationManquante
            }

            return .compteExistant
        }

        // 3. Vérification du Keychain

        guard try KeychainService.lire(email: email) == nil else {

            throw ErreurInitialisation.authentificationOrpheline
        }

        // 4. Contrôle du mot de passe

        guard motDePasse.count >= 14 else {

            throw ErreurInitialisation.motDePasseInvalide
        }

        // 5. Préparation du profil administrateur

        let profil = Profil(
            nom: "Administration",
            prenom: "CLAP",
            email: email,
            role: .utilisateur,
            ville: "Nîmes",
            biographie: "Compte administrateur CLAP de démonstration.",
            dateAcceptationCGU: Date(),
            versionCGUAcceptee: ConditionsViewModel.versionActuelle,
            fournisseur: "local"
        )

        // 6. Dérivation cryptographique du mot de passe

        let donneesAuthentification = try PasswordService
            .preparerMotDePasse(motDePasse)

        // 7. Enregistrement dans le Keychain

        try KeychainService.enregistrer(
            donnees: donneesAuthentification,
            email: email
        )

        // 8. Enregistrement du profil dans SwiftData

        do {

            try repository.ajouterProfil(profil)

        } catch {

            // Compensation en cas d'échec SwiftData

            do {

                try KeychainService.supprimer(email: email)

            } catch {

                throw ErreurInitialisation.echecCompensation
            }

            throw error
        }

        return .compteCree
    }
}

#endif
