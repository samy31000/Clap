//
//  ForgotPasswordViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 10/12/2026.
//
//
//

import Foundation
import Observation

@MainActor
@Observable
final class ForgotPasswordViewModel {

    // MARK: - Champs du formulaire

    var email = ""
    var codeRecuperation = ""
    var nouveauMotDePasse = ""
    var confirmationMotDePasse = ""

    // MARK: - Gestion des erreurs

    private(set) var messageErreur = ""

    // MARK: - Validation du formulaire

    var emailValide: Bool {

        email.trimmingCharacters(in: .whitespacesAndNewlines)
            .range(
                of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#,
                options: .regularExpression
            ) != nil
    }

    var motDePasseValide: Bool {

        nouveauMotDePasse.count >= 14
    }

    var motsDePasseIdentiques: Bool {

        nouveauMotDePasse == confirmationMotDePasse
    }

    var formulaireValide: Bool {

        emailValide &&
        !codeRecuperation.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty &&
        motDePasseValide &&
        motsDePasseIdentiques
    }

    // MARK: - Réinitialisation du mot de passe

    func reinitialiserMotDePasse(
        repository: ProfilRepository
    ) -> Bool {

        messageErreur = ""

        guard formulaireValide else {

            messageErreur = "Le formulaire est incomplet ou incorrect."
            return false
        }

        defer {

            effacerDonneesSensibles()
        }

        do {

            try PasswordRecoveryService.reinitialiserMotDePasse(
                email: email,
                code: codeRecuperation,
                nouveauMotDePasse: nouveauMotDePasse,
                confirmationMotDePasse: confirmationMotDePasse,
                repository: repository
            )

            return true

        } catch {

            messageErreur = """
            Impossible de réinitialiser le mot de passe.
            Vérifiez vos informations ou réessayez ultérieurement.
            """

            return false
        }
    }

    // MARK: - Effacement des données sensibles

    func effacerDonneesSensibles() {

        codeRecuperation = ""
        nouveauMotDePasse = ""
        confirmationMotDePasse = ""
    }

    // MARK: - Réinitialisation du formulaire

    func effacerChamps() {

        email = ""
        messageErreur = ""

        effacerDonneesSensibles()
    }
}
