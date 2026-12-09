//
//  PublicationFilmContainer.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
//
import Foundation
import SwiftData

@MainActor
final class PublicationFilmContainer {

    // MARK: - Instance partagée

    static let shared = PublicationFilmContainer()

    // MARK: - Conteneur SwiftData

    private(set) var container: ModelContainer?

    private(set) var erreurInitialisation: Error?

    // MARK: - Initialisation

    private init() {

        do {

            let schema = Schema([
                FilmPublication.self
            ])

            let configuration = ModelConfiguration(
                "CLAP_Publications",
                schema: schema,
                isStoredInMemoryOnly: false
            )

            container = try ModelContainer(
                for: FilmPublication.self,
                configurations: configuration
            )

        } catch {

            erreurInitialisation = error

            print(
                "CLAP : erreur d'initialisation du conteneur des publications."
            )
        }
    }

    // MARK: - Gestion des erreurs

    enum ErreurContainer: Error {

        case containerIndisponible
    }

    // MARK: - Accès au contexte SwiftData

    func obtenirContexte() throws -> ModelContext {

        guard let container else {

            throw ErreurContainer.containerIndisponible
        }

        return container.mainContext
    }
    
    // MARK: - Création du repository

    func creerRepository() throws -> PublicationFilmRepository {

        let contexte = try obtenirContexte()

        return PublicationFilmRepository(
            modelContext: contexte
        )
    }
}
