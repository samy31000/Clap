//
//  HabilitationContainer.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation
import SwiftData

@MainActor
final class HabilitationContainer {

    // MARK: - Instance partagée

    static let shared = HabilitationContainer()

    // MARK: - Conteneur SwiftData

    private(set) var container: ModelContainer?

    private(set) var erreurInitialisation: Error?

    // MARK: - Initialisation

    private init() {

        do {

            let configuration = ModelConfiguration(
                "CLAP_Habilitations",
                schema: Schema([
                    HabilitationProfessionnelle.self
                ]),
                isStoredInMemoryOnly: false
            )

            container = try ModelContainer(
                for: HabilitationProfessionnelle.self,
                configurations: configuration
            )

        } catch {

            erreurInitialisation = error

            print(
                "Erreur d'initialisation des habilitations : \(error)"
            )
        }
    }

    // MARK: - Accès au Repository

    func creerRepository() throws -> HabilitationRepository {

        guard let container else {
            throw ErreurContainer.baseIndisponible
        }

        let repository = HabilitationRepository(
            modelContext: container.mainContext
        )

        // Reprise temporaire des habilitations existantes

//        try repository.migrerHabilitationsExistantes()

        return repository
    }

    // MARK: - Erreurs

    enum ErreurContainer: Error {

        case baseIndisponible
    }
}
