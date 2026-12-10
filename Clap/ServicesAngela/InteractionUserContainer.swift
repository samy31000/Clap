//
//  InteractionUserContainer.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//

import Foundation
import SwiftData

@MainActor
final class InteractionUserContainer {

    // MARK: - Instance partagée

    static let shared = InteractionUserContainer()

    // MARK: - Propriétés

    private(set) var container: ModelContainer?

    private(set) var erreurInitialisation: Error?

    // MARK: - Gestion des erreurs

    enum ErreurContainer: Error {

        case containerIndisponible
    }

    // MARK: - Initialisation

    private init() {

        do {

            let schema = Schema([
                InteractionUser.self
            ])

            let configuration = ModelConfiguration(
                "CLAP_Interactions",
                schema: schema,
                isStoredInMemoryOnly: false
            )

            container = try ModelContainer(
                for: InteractionUser.self,
                configurations: configuration
            )

        } catch {

            erreurInitialisation = error

            print(
                "CLAP : erreur d'initialisation du conteneur des interactions : \(error)"
            )
        }
    }

    // MARK: - Accès au contexte

    func obtenirContexte() throws -> ModelContext {

        guard let container else {

            throw ErreurContainer.containerIndisponible
        }

        return container.mainContext
    }
    
    // MARK: - Création du repository

    func creerRepository() throws -> InteractionUserRepository {

        let contexte = try obtenirContexte()

        return InteractionUserRepository(
            modelContext: contexte
        )
    }
}
