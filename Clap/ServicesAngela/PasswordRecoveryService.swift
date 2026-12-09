//
//  PasswordRecoveryService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//

import Foundation

@MainActor
struct PasswordRecoveryService {

    // MARK: - Gestion des erreurs

    enum ErreurRecuperation: Error {

        case accesInterdit
        case fournisseurIncompatible
        case authentificationIntrouvable
        case motDePasseIncorrect
        case nouveauMotDePasseInvalide
        case confirmationIncorrecte
        case recuperationIndisponible

        case codeIncorrect(tentativesRestantes: Int)
        case recuperationBloquee(jusquAu: Date)
    }

    // MARK: - Génération du code de récupération

    static func genererCode(
        session: SessionViewModel,
        motDePasseActuel: String
    ) throws -> String {

        // Vérification de la session connectée

        guard let profil = session.profilConnected else {

            throw ErreurRecuperation.accesInterdit
        }

        // Vérification du fournisseur

        guard profil.fournisseur == "local" else {

            throw ErreurRecuperation.fournisseurIncompatible
        }

        // Lecture des données d'authentification

        guard let donnees = try KeychainService.lire(
            email: profil.email
        ) else {

            throw ErreurRecuperation.authentificationIntrouvable
        }

        // Préparation du code de récupération

        let resultat: (code: String, donnees: Data)

        do {

            resultat = try PasswordService.preparerRecuperation(
                motDePasseActuel: motDePasseActuel,
                donnees: donnees
            )

        } catch PasswordService.ErreurPassword.motDePasseIncorrect {

            throw ErreurRecuperation.motDePasseIncorrect
        }

        // Sauvegarde dans le Keychain

        try KeychainService.mettreAJour(
            donnees: resultat.donnees,
            email: profil.email
        )

        // Le code est retourné uniquement
        // après une sauvegarde réussie.

        return resultat.code
    }

    // MARK: - Réinitialisation du mot de passe

    static func reinitialiserMotDePasse(
        email: String,
        code: String,
        nouveauMotDePasse: String,
        confirmationMotDePasse: String,
        repository: ProfilRepository
    ) throws {

        // Normalisation de l'adresse email

        let emailNormalise = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        // Validation du nouveau mot de passe

        guard nouveauMotDePasse.count >=
                ModificationPasswordService.longueurMinimale else {

            throw ErreurRecuperation.nouveauMotDePasseInvalide
        }

        guard nouveauMotDePasse == confirmationMotDePasse else {

            throw ErreurRecuperation.confirmationIncorrecte
        }

        // Recherche du profil

        guard let profil = try repository.rechercherProfil(
            email: emailNormalise
        ),
        profil.fournisseur == "local" else {

            throw ErreurRecuperation.recuperationIndisponible
        }

        // Lecture des données d'authentification

        guard let donnees = try KeychainService.lire(
            email: profil.email
        ) else {

            throw ErreurRecuperation.recuperationIndisponible
        }

        // Vérification cryptographique

        let resultat = try PasswordService.reinitialiserMotDePasse(
            code: code,
            nouveauMotDePasse: nouveauMotDePasse,
            donnees: donnees
        )

        // Traitement du résultat

        switch resultat {

        case .reussie(let nouvellesDonnees):

            try KeychainService.mettreAJour(
                donnees: nouvellesDonnees,
                email: profil.email
            )

        case .codeIncorrect(
            let nouvellesDonnees,
            let tentativesRestantes
        ):

            try KeychainService.mettreAJour(
                donnees: nouvellesDonnees,
                email: profil.email
            )

            throw ErreurRecuperation.codeIncorrect(
                tentativesRestantes: tentativesRestantes
            )

        case .bloquee(
            let nouvellesDonnees,
            let jusquAu
        ):

            if nouvellesDonnees != donnees {

                try KeychainService.mettreAJour(
                    donnees: nouvellesDonnees,
                    email: profil.email
                )
            }

            throw ErreurRecuperation.recuperationBloquee(
                jusquAu: jusquAu
            )

        case .codeIndisponible:

            throw ErreurRecuperation.recuperationIndisponible
        }
    }
}
