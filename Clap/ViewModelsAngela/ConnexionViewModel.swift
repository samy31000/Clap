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

    func rechercherProfil(
        repository: ProfilRepository
    ) -> Profil? {

        guard validerFormulaire() else {
            return nil
        }

        do {

            guard let profil = try repository.rechercherProfil(
                email: pEmail
            ) else {

                messageErreur = "Identifiants incorrects."

                return nil
            }

            return profil

        } catch {

            messageErreur = "Erreur d'accès aux données."

            return nil
        }
    }
}
