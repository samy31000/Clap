//
//  ResetAdministrateurService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

#if DEBUG

import Foundation

@MainActor
struct ResetAdministrateurService {

    // MARK: - Configuration

    private static let email = "administrateur@clap.fr"

    // MARK: - Gestion des erreurs

    enum ErreurReinitialisation: Error {

        case profilIntrouvable
        case fournisseurIncompatible
        case motDePasseInvalide
        case authentificationIntrouvable
    }

    // MARK: - Réinitialisation

    static func reinitialiser(
        motDePasse: String,
        repository: ProfilRepository
    ) throws {

        guard motDePasse.count >= 14 else {

            throw ErreurReinitialisation.motDePasseInvalide
        }

        guard let profil = try repository.rechercherProfil(
            email: email
        ) else {

            throw ErreurReinitialisation.profilIntrouvable
        }

        guard profil.fournisseur == "local" else {

            throw ErreurReinitialisation.fournisseurIncompatible
        }

        guard try KeychainService.lire(email: email) != nil else {

            throw ErreurReinitialisation.authentificationIntrouvable
        }

        let donnees = try PasswordService.preparerMotDePasse(
            motDePasse
        )

        try KeychainService.mettreAJour(
            donnees: donnees,
            email: email
        )
    }
}

#endif
