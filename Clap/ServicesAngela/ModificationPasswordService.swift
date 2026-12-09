//
//  ModificationPasswordService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//


import Foundation

@MainActor
struct ModificationPasswordService {

    // MARK: - Configuration

    static let longueurMinimale = 14

    // MARK: - Gestion des erreurs métier

    enum ErreurModification: Error {

        case fournisseurIncompatible
        case motDePasseActuelIncorrect
        case nouveauMotDePasseInvalide
        case confirmationIncorrecte
        case motDePasseIdentique
        case authentificationIntrouvable
    }

    // MARK: - Modification du mot de passe

    static func modifierMotDePasse(
        profil: Profil,
        motDePasseActuel: String,
        nouveauMotDePasse: String,
        confirmationMotDePasse: String
    ) throws {

        // 1. Vérification du fournisseur

        guard profil.fournisseur == "local" else {

            throw ErreurModification.fournisseurIncompatible
        }

        // 2. Vérification du nouveau mot de passe

        guard nouveauMotDePasse.count >= longueurMinimale else {

            throw ErreurModification.nouveauMotDePasseInvalide
        }

        // 3. Vérification de la confirmation

        guard nouveauMotDePasse == confirmationMotDePasse else {

            throw ErreurModification.confirmationIncorrecte
        }

        // 4. Lecture des données d'authentification

        guard let donneesActuelles = try KeychainService.lire(
            email: profil.email
        ) else {

            throw ErreurModification.authentificationIntrouvable
        }

        // 5. Vérification du mot de passe actuel

        guard try PasswordService.verifierMotDePasse(
            motDePasseActuel,
            donnees: donneesActuelles
        ) else {

            throw ErreurModification.motDePasseActuelIncorrect
        }

        // 6. Interdiction de réutiliser le mot de passe actuel

        guard nouveauMotDePasse != motDePasseActuel else {

            throw ErreurModification.motDePasseIdentique
        }

        // 7. Génération des nouvelles données sécurisées

        let nouvellesDonnees = try PasswordService.renouvelerMotDePasse(
            nouveauMotDePasse,
            donneesActuelles: donneesActuelles
        )
        
        // 8. Mise à jour du Keychain

        try KeychainService.mettreAJour(
            donnees: nouvellesDonnees,
            email: profil.email
        )
    }
}
