//
//  ConnexionViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
class ConnexionViewModel {

    var pEmail: String = ""
    var pPWD: String = ""

    var messageErreur: String = ""

    var formulaireValide: Bool {

        !pEmail.isEmpty && !pPWD.isEmpty
    }

    // MARK: - Validation

    func validerFormulaire() -> Bool {

        messageErreur = ""

        guard formulaireValide else {

            messageErreur = "Veuillez renseigner tous les champs."

            return false
        }

        return true
    }

    // MARK: - Recherche du profil
    // MARK: - Authentification locale

    func rechercherProfil(
        repository: ProfilRepository
    ) -> Profil? {

        guard validerFormulaire() else {
            return nil
        }

        let emailNormalise = pEmail
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        do {

            // 1. Recherche du profil dans SwiftData

            guard let profil = try repository.rechercherProfil(
                email: emailNormalise
            ),
            profil.fournisseur == "local" else {

                messageErreur = "Identifiants incorrects."
                return nil
            }

            // 2. Récupération des données du Keychain

            guard let donneesAuthentification = try KeychainService
                .lire(email: emailNormalise) else {

                messageErreur = "Identifiants incorrects."
                return nil
            }

            // 3. Vérification cryptographique du mot de passe

            let motDePasseCorrect = try PasswordService
                .verifierMotDePasse(
                    pPWD,
                    donnees: donneesAuthentification
                )

            guard motDePasseCorrect else {

                messageErreur = "Identifiants incorrects."
                return nil
            }

            // 4. Réinitialisation du mot de passe

            pPWD = ""

            // 5. Retour du profil authentifié

            return profil

        } catch {

            messageErreur = "Impossible de procéder à la connexion."

            return nil
        }
    }
}
