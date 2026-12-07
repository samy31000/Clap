//
//  CreateProfilViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class CreationProfilViewModel {

    // MARK: - Informations personnelles

    var nom: String = ""
    var prenom: String = ""
    var email: String = ""
    var ville: String = ""

    // MARK: - Informations du profil

    var role: RoleProfil = .utilisateur
    var biographie: String = ""
    var siteOuReseau: String = ""
    var photo: String = "avatar"

    // MARK: - Authentification

    var motDePasse: String = ""
    var confirmationMotDePasse: String = ""

    // MARK: - Gestion des erreurs

    private(set) var messageErreur: String = ""

    // MARK: - Validation du formulaire

    var emailValide: Bool {

        email.range(
            of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#,
            options: .regularExpression
        ) != nil
    }

    var motsDePasseIdentiques: Bool {

        motDePasse == confirmationMotDePasse
    }

    var motDePasseValide: Bool {

        motDePasse.count >= 14
    }

    var formulaireValide: Bool {

        !nom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !prenom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !ville.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        emailValide &&
        motDePasseValide &&
        motsDePasseIdentiques
    }
}
