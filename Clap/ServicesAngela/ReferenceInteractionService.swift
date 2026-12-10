//
//  ReferenceInteractionService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
import Foundation

struct ReferenceInteractionService {

    // MARK: - Référence stable d'un film

    static func referenceFilm(
        _ film: Film
    ) -> String {

        construireReference(
            prefixe: "film",
            composants: [
                film.titre,
                film.realisateur
            ]
        )
    }

    // MARK: - Référence stable d'un cinéma

    static func referenceCinema(
        _ cinema: Cinema
    ) -> String {

        construireReference(
            prefixe: "cinema",
            composants: [
                cinema.nom,
                cinema.adresse,
                cinema.ville
            ]
        )
    }

    // MARK: - Construction de la référence

    private static func construireReference(
        prefixe: String,
        composants: [String]
    ) -> String {

        let valeurs = composants.map {

            let valeur = normaliser($0)

            return "\(valeur.utf8.count):\(valeur)"
        }

        return prefixe + "|" + valeurs.joined(
            separator: "|"
        )
    }

    // MARK: - Normalisation des chaînes

    private static func normaliser(
        _ valeur: String
    ) -> String {

        valeur
            .folding(
                options: [
                    .caseInsensitive,
                    .diacriticInsensitive
                ],
                locale: Locale(identifier: "fr_FR")
            )
            .lowercased()
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }
}
