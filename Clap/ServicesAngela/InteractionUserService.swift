//
//  InteractionUserService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//

import Foundation

@MainActor
struct InteractionUserService {

    // MARK: - Gestion des erreurs

    enum ErreurInteraction: Error {

        case utilisateurNonConnecte
    }

    // MARK: - Basculer un like

    @discardableResult
    static func basculerLike(
        film: Film,
        session: SessionViewModel
    ) throws -> Bool {

        try basculerInteraction(
            typeInteraction: .likeFilm,
            referenceCible: ReferenceInteractionService
                .referenceFilm(film),
            session: session
        )
    }

    // MARK: - Basculer un film favori

    @discardableResult
    static func basculerFavoriFilm(
        film: Film,
        session: SessionViewModel
    ) throws -> Bool {

        try basculerInteraction(
            typeInteraction: .favoriFilm,
            referenceCible: ReferenceInteractionService
                .referenceFilm(film),
            session: session
        )
    }

    // MARK: - Basculer un cinéma favori

    @discardableResult
    static func basculerFavoriCinema(
        cinema: Cinema,
        session: SessionViewModel
    ) throws -> Bool {

        try basculerInteraction(
            typeInteraction: .favoriCinema,
            referenceCible: ReferenceInteractionService
                .referenceCinema(cinema),
            session: session
        )
    }

    // MARK: - Gestion générique des interactions

    private static func basculerInteraction(
        typeInteraction: TypeInteraction,
        referenceCible: String,
        session: SessionViewModel
    ) throws -> Bool {

        guard let profil = session.profilConnected else {

            throw ErreurInteraction.utilisateurNonConnecte
        }

        let repository = try InteractionUserContainer
            .shared.creerRepository()

        let interaction = try repository.rechercherInteraction(
            emailUtilisateur: profil.email,
            typeInteraction: typeInteraction,
            referenceCible: referenceCible
        )

        if interaction != nil {

            try repository.supprimerInteraction(
                emailUtilisateur: profil.email,
                typeInteraction: typeInteraction,
                referenceCible: referenceCible
            )

            return false

        } else {

            try repository.ajouterInteraction(
                emailUtilisateur: profil.email,
                typeInteraction: typeInteraction,
                referenceCible: referenceCible
            )

            return true
        }
    }

    // MARK: - Interactions du compte connecté

    static func recupererInteractionsUtilisateur(
        session: SessionViewModel
    ) throws -> [InteractionUser] {

        guard let profil = session.profilConnected else {

            throw ErreurInteraction.utilisateurNonConnecte
        }

        let repository = try InteractionUserContainer
            .shared.creerRepository()

        return try repository.recupererInteractions(
            emailUtilisateur: profil.email
        )
    }

    // MARK: - Récupération des compteurs de likes

    static func recupererCompteursLikes() throws
        -> [String: Int] {

        let repository = try InteractionUserContainer
            .shared.creerRepository()

        let interactions = try repository
            .recupererInteractions()

        var compteurs: [String: Int] = [:]

        for interaction in interactions
        where interaction.typeInteraction == .likeFilm {

            compteurs[
                interaction.referenceCible,
                default: 0
            ] += 1
        }

        return compteurs
    }
}
