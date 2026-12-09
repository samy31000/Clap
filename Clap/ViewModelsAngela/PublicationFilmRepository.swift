//
//  PublicationFilmRepository.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
//


import Foundation
import SwiftData

@MainActor
final class PublicationFilmRepository {

    // MARK: - Contexte SwiftData

    private let modelContext: ModelContext

    // MARK: - Initialisation

    init(modelContext: ModelContext) {

        self.modelContext = modelContext
    }

    // MARK: - Gestion des erreurs

    enum ErreurRepository: Error {

        case publicationExistante
    }

    // MARK: - Recherche par identifiant

    func rechercherPublication(
        id: UUID
    ) throws -> FilmPublication? {

        var descriptor = FetchDescriptor<FilmPublication>(
            predicate: #Predicate<FilmPublication> {
                $0.id == id
            }
        )

        descriptor.fetchLimit = 1

        return try modelContext.fetch(descriptor).first
    }

    // MARK: - Lecture de toutes les publications

    func recupererPublications() throws -> [FilmPublication] {

        let descriptor = FetchDescriptor<FilmPublication>(
            sortBy: [
                SortDescriptor(
                    \FilmPublication.datePublication,
                    order: .reverse
                )
            ]
        )

        return try modelContext.fetch(descriptor)
    }

    // MARK: - Lecture des publications d'un professionnel

    func recupererPublications(
        emailPublieur: String
    ) throws -> [FilmPublication] {

        let emailRecherche = emailPublieur
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let descriptor = FetchDescriptor<FilmPublication>(
            predicate: #Predicate<FilmPublication> {
                $0.emailPublieur == emailRecherche
            },
            sortBy: [
                SortDescriptor(
                    \FilmPublication.datePublication,
                    order: .reverse
                )
            ]
        )

        return try modelContext.fetch(descriptor)
    }

    // MARK: - Comptage des publications d'un professionnel

    func compterPublications(
        emailPublieur: String
    ) throws -> Int {

        let emailRecherche = emailPublieur
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let descriptor = FetchDescriptor<FilmPublication>(
            predicate: #Predicate<FilmPublication> {
                $0.emailPublieur == emailRecherche
            }
        )

        return try modelContext.fetchCount(descriptor)
    }

    // MARK: - Enregistrement d'une publication

    func ajouterPublication(
        _ publication: FilmPublication
    ) throws {

        guard try rechercherPublication(
            id: publication.id
        ) == nil else {

            throw ErreurRepository.publicationExistante
        }

        modelContext.insert(publication)

        do {

            try modelContext.save()

        } catch {

            modelContext.delete(publication)

            throw error
        }
    }
}
