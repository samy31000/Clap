//
//  ModificationPasswordViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//


import Foundation
import Observation

@MainActor
@Observable
final class ModificationPasswordViewModel {

    // MARK: - Profil connecté

    private let profil: Profil

    // MARK: - Champs du formulaire

    var motDePasseActuel: String = ""
    var nouveauMotDePasse: String = ""
    var confirmationMotDePasse: String = ""

    // MARK: - État de l'interface

    private(set) var messageErreur: String = ""
    private(set) var modificationReussie: Bool = false

    // MARK: - Initialisation

    init(profil: Profil) {

        self.profil = profil
    }

    // MARK: - Validation du formulaire

    var longueurValide: Bool {

        nouveauMotDePasse.count >=
            ModificationPasswordService.longueurMinimale
    }

    var confirmationValide: Bool {

        !confirmationMotDePasse.isEmpty &&
        nouveauMotDePasse == confirmationMotDePasse
    }

    var motDePasseDifferent: Bool {

        nouveauMotDePasse != motDePasseActuel
    }

    var formulaireValide: Bool {

        !motDePasseActuel.isEmpty &&
        longueurValide &&
        confirmationValide &&
        motDePasseDifferent
    }

    // MARK: - Modification du mot de passe

    func modifierMotDePasse() {

        messageErreur = ""
        modificationReussie = false

        guard formulaireValide else {

            messageErreur = "Veuillez vérifier les champs du formulaire."
            return
        }

        do {

            try ModificationPasswordService.modifierMotDePasse(
                profil: profil,
                motDePasseActuel: motDePasseActuel,
                nouveauMotDePasse: nouveauMotDePasse,
                confirmationMotDePasse: confirmationMotDePasse
            )

            effacerChamps()

            modificationReussie = true

        } catch let erreur as ModificationPasswordService.ErreurModification {

            switch erreur {

            case .fournisseurIncompatible:

                messageErreur = "Le mot de passe doit être modifié auprès de votre fournisseur de connexion."

            case .motDePasseActuelIncorrect:

                messageErreur = "Le mot de passe actuel est incorrect."
                motDePasseActuel = ""

            case .nouveauMotDePasseInvalide:

                messageErreur = "Le nouveau mot de passe doit contenir au minimum 14 caractères."

            case .confirmationIncorrecte:

                messageErreur = "Les mots de passe ne correspondent pas."

            case .motDePasseIdentique:

                messageErreur = "Le nouveau mot de passe doit être différent du mot de passe actuel."

            case .authentificationIntrouvable:

                messageErreur = "Les données d'authentification sont indisponibles."
            }

        } catch {

            messageErreur = "Impossible de modifier le mot de passe."
        }
    }

    // MARK: - Effacement des champs sensibles

    func effacerChamps() {

        motDePasseActuel = ""
        nouveauMotDePasse = ""
        confirmationMotDePasse = ""
    }
}
