//
//  ProfilRepository.swift
//  Clap
//
//  Created by Angela TEOTONIO on 02/12/2026.
//

import Foundation
import SwiftData

@MainActor
class ProfilRepository {

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Lecture

    func rechercherProfil(email: String) throws -> Profil? {

        let emailRecherche = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let descriptor = FetchDescriptor<Profil>(
            predicate: #Predicate<Profil> {
                $0.email == emailRecherche
//                &&
//                $0.fournisseur == "local"
            }
        )

        return try modelContext.fetch(descriptor).first
    }

    func recupererProfils() throws -> [Profil] {

        let descriptor = FetchDescriptor<Profil>()

        return try modelContext.fetch(descriptor)
    }

    // MARK: - Création

    func ajouterProfil(_ profil: Profil) throws {

        profil.email = profil.email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        modelContext.insert(profil)

        do {

            try modelContext.save()

        } catch {

            modelContext.delete(profil)

            throw error
        }
    }

    // MARK: - Suppression

    func supprimerProfil(_ profil: Profil) throws {

        modelContext.delete(profil)

        try modelContext.save()
    }

    // MARK: - Modification

    func sauvegarderModifications() throws {

        try modelContext.save()
    }
}
