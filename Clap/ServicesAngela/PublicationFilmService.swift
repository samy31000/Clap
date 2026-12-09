//
//  PublicationFilmService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//


import Foundation

@MainActor
struct PublicationFilmService {

    // MARK: - Gestion des erreurs

    enum ErreurPublication: Error {

        case utilisateurNonConnecte
        case habilitationInsuffisante
        case informationsInvalides
        case afficheManquante
    }

    // MARK: - Publication d'un film

    @discardableResult
    static func publier(
        film: Film,
        session: SessionViewModel
    ) throws -> FilmPublication {

        // 1. Vérification de la session

        guard let profil = session.profilConnected else {

            throw ErreurPublication.utilisateurNonConnecte
        }

        // 2. Vérification des habilitations

        let habilitationRepository = try HabilitationContainer
            .shared.creerRepository()

        guard HabilitationService.peutPublierFilm(
            profil: profil,
            repository: habilitationRepository
        ) else {

            throw ErreurPublication.habilitationInsuffisante
        }

        // 3. Validation des informations du film

        guard !film.titre.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty,

        !film.realisateur.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty,

        film.duree > 0 else {

            throw ErreurPublication.informationsInvalides
        }

        // 4. Vérification de la présence d'une affiche

        guard !film.affiche.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {

            throw ErreurPublication.afficheManquante
        }

        // 5. Création de la publication

        let publication = FilmPublication(
            film: film,
            emailPublieur: profil.email
        )

        // 6. Accès au repository des publications

        let repository = try PublicationFilmContainer
            .shared.creerRepository()

        // 7. Enregistrement dans SwiftData

        try repository.ajouterPublication(publication)

        return publication
    }
}
