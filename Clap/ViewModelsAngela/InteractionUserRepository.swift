//
//  InteractionUserRepository.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
import Foundation
import SwiftData

@MainActor
final class InteractionUserRepository {

    private let modelContext: ModelContext

    // MARK: - Initialisation

    init(modelContext: ModelContext) {

        self.modelContext = modelContext
    }

    // MARK: - Gestion des erreurs

    enum ErreurRepository: Error {

        case donneesInvalides
    }

    // MARK: - Récupération de toutes les interactions

    func recupererInteractions() throws -> [InteractionUser] {

        let descriptor = FetchDescriptor<InteractionUser>(
            sortBy: [
                SortDescriptor(
                    \.dateInteraction,
                    order: .reverse
                )
            ]
        )

        return try modelContext.fetch(descriptor)
    }

    // MARK: - Récupération par utilisateur

    func recupererInteractions(
        emailUtilisateur: String
    ) throws -> [InteractionUser] {

        let email = normaliserEmail(emailUtilisateur)

        let descriptor = FetchDescriptor<InteractionUser>(
            predicate: #Predicate {

                $0.emailUtilisateur == email
            },
            sortBy: [
                SortDescriptor(
                    \.dateInteraction,
                    order: .reverse
                )
            ]
        )

        return try modelContext.fetch(descriptor)
    }

    // MARK: - Recherche d'une interaction

    func rechercherInteraction(
        emailUtilisateur: String,
        typeInteraction: TypeInteraction,
        referenceCible: String
    ) throws -> InteractionUser? {

        let interactions = try recupererInteractions(
            emailUtilisateur: emailUtilisateur
        )

        return interactions.first {

            $0.typeInteraction == typeInteraction &&
            $0.referenceCible == referenceCible
        }
    }

    // MARK: - Ajout d'une interaction

    func ajouterInteraction(
        emailUtilisateur: String,
        typeInteraction: TypeInteraction,
        referenceCible: String
    ) throws {

        let email = normaliserEmail(emailUtilisateur)

        guard !email.isEmpty,
              !referenceCible.isEmpty else {

            throw ErreurRepository.donneesInvalides
        }

        // Empêche les doublons

        guard try rechercherInteraction(
            emailUtilisateur: email,
            typeInteraction: typeInteraction,
            referenceCible: referenceCible
        ) == nil else {

            return
        }

        let interaction = InteractionUser(
            emailUtilisateur: email,
            typeInteraction: typeInteraction,
            referenceCible: referenceCible
        )

        modelContext.insert(interaction)

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            throw error
        }
    }

    // MARK: - Suppression d'une interaction

    func supprimerInteraction(
        emailUtilisateur: String,
        typeInteraction: TypeInteraction,
        referenceCible: String
    ) throws {

        guard let interaction = try rechercherInteraction(
            emailUtilisateur: emailUtilisateur,
            typeInteraction: typeInteraction,
            referenceCible: referenceCible
        ) else {

            return
        }

        modelContext.delete(interaction)

        do {

            try modelContext.save()

        } catch {

            modelContext.rollback()

            throw error
        }
    }

    // MARK: - Normalisation de l'identifiant utilisateur

    private func normaliserEmail(
        _ email: String
    ) -> String {

        email
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .lowercased()
    }
}
