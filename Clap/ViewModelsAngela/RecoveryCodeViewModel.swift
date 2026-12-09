//
//  RecoveryCodeViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
//

import Foundation
import Observation

@MainActor
@Observable
final class RecoveryCodeViewModel {

    // MARK: - Données du formulaire

    var motDePasseActuel: String = ""

    // MARK: - États de la vue

    private(set) var codeRecuperation: String? = nil

    private(set) var messageErreur: String? = nil

    // MARK: - Propriétés calculées

    var formulaireValide: Bool {

        !motDePasseActuel.isEmpty &&
        codeRecuperation == nil
    }

    var generationReussie: Bool {

        codeRecuperation != nil
    }

    // MARK: - Génération du code de récupération

    func genererCode(session: SessionViewModel) {

        messageErreur = nil

        guard formulaireValide else { return }

        defer {

            motDePasseActuel = ""
        }

        do {

            codeRecuperation = try PasswordRecoveryService.genererCode(
                session: session,
                motDePasseActuel: motDePasseActuel
            )

        } catch let erreur as PasswordRecoveryService.ErreurRecuperation {

            traiterErreur(erreur)

        } catch {

            messageErreur = """
            Impossible de générer le code de récupération.
            Veuillez réessayer.
            """
        }
    }

    // MARK: - Gestion des erreurs

    private func traiterErreur(
        _ erreur: PasswordRecoveryService.ErreurRecuperation
    ) {

        switch erreur {

        case .accesInterdit:

            messageErreur = "Vous devez être connecté."

        case .fournisseurIncompatible:

            messageErreur = """
            Cette fonctionnalité est réservée aux comptes locaux.
            """

        case .authentificationIntrouvable:

            messageErreur = """
            Les données d'authentification sont indisponibles.
            """

        case .motDePasseIncorrect:

            messageErreur = "Le mot de passe actuel est incorrect."

        default:

            messageErreur = """
            Impossible de générer le code de récupération.
            """
        }
    }

    // MARK: - Nettoyage des données sensibles

    func effacerChamps() {

        motDePasseActuel = ""
        codeRecuperation = nil
        messageErreur = nil
    }
}
