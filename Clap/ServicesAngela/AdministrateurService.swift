//
//  AdministrateurService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation

@MainActor
struct AdministrateurService {

    // MARK: - Comptes administrateurs autorisés

    private static let emailsAdministrateurs: Set<String> = [
        "administrateur@clap.fr"
    ]

    // MARK: - Vérification des adresses réservées

    static func estEmailAdministrateur(
        _ email: String
    ) -> Bool {

        let emailNormalise = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        return emailsAdministrateurs.contains(emailNormalise)
    }

    // MARK: - Vérification des privilèges

    static func estAdministrateur(
        profil: Profil
    ) -> Bool {

        estEmailAdministrateur(profil.email)
    }
}
