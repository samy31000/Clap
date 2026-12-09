//
//  HabilitationRepository.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation
import SwiftData

@MainActor
final class HabilitationRepository {

    // MARK: - Contexte SwiftData

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Recherche par email

    func rechercherHabilitation(
        email: String
    ) throws -> HabilitationProfessionnelle? {

        let emailRecherche = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        var descriptor = FetchDescriptor<HabilitationProfessionnelle>(
            predicate: #Predicate {
                $0.emailProfil == emailRecherche
            }
        )

        descriptor.fetchLimit = 1

        return try modelContext.fetch(descriptor).first
    }

    // MARK: - Récupération des habilitations

    func recupererHabilitations() throws -> [HabilitationProfessionnelle] {

        let descriptor = FetchDescriptor<HabilitationProfessionnelle>(
            sortBy: [
                SortDescriptor(\.dateDemande, order: .reverse)
            ]
        )

        return try modelContext.fetch(descriptor)
    }

    // MARK: - Demandes en attente

    func recupererDemandesEnAttente() throws -> [HabilitationProfessionnelle] {

        try recupererHabilitations().filter {
            $0.statut == .enAttente
        }
    }

    // MARK: - Ajout d'une habilitation

    func ajouterHabilitation(
        _ habilitation: HabilitationProfessionnelle
    ) throws {

        guard try rechercherHabilitation(
            email: habilitation.emailProfil
        ) == nil else {
            throw ErreurHabilitation.habilitationExistante
        }

        modelContext.insert(habilitation)

        do {
            try modelContext.save()
        } catch {
            modelContext.delete(habilitation)
            throw error
        }
    }

    // MARK: - Sauvegarde des modifications

    func sauvegarderModifications() throws {

        try modelContext.save()
    }
    
    // MARK: - Reprise des habilitations existantes

    func migrerHabilitationsExistantes() throws {

        let habilitations = try recupererHabilitations()

        let habilitationsAMigrer = habilitations.filter {

            $0.statut == .validee &&
            $0.roleHabilite == nil &&
            HabilitationService.estRoleProfessionnel($0.roleDemande)
        }

        guard !habilitationsAMigrer.isEmpty else {
            return
        }

        for habilitation in habilitationsAMigrer {

            habilitation.roleHabilite = habilitation.roleDemande

            habilitation.dateHabilitation = habilitation.dateDecision
        }

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            throw error
        }
    }

    // MARK: - Erreurs

    enum ErreurHabilitation: Error {

        case habilitationExistante
    }
}
