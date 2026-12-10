//
//  FilmPublication.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//

import Foundation
import SwiftData

@Model
final class FilmPublication {

    @Attribute(.unique)
    var id: UUID

    // MARK: - Propriétaire de la publication

    var emailPublieur: String
    var datePublication: Date

    // MARK: - Informations du film

    var titre: String
    var genre: String
    var duree: Int
    var synopsis: String
    var affiche: String
    var dateSortie: Date?
    var realisateur: String
    var bandeAnnonce: String?
    var estArtEtEssai: Bool
    var estCoupDeCoeur: Bool

    // MARK: - Initialisation

    init(film: Film, emailPublieur: String) {

        self.id = film.id

        self.emailPublieur = emailPublieur
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        self.datePublication = Date()

        self.titre = film.titre
        self.genre = film.genre
        self.duree = film.duree
        self.synopsis = film.synopsis
        self.affiche = film.affiche
        self.dateSortie = film.dateSortie
        self.realisateur = film.realisateur
        self.bandeAnnonce = film.bandeAnnonce
        self.estArtEtEssai = film.estArtEtEssai
        self.estCoupDeCoeur = film.estCoupDeCoeur
    }
    // MARK: - Conversion vers le modèle Film

    func versFilm() -> Film {

        Film(
            titre: titre,
            genre: genre,
            duree: duree,
            synopsis: synopsis,
            affiche: affiche,
            dateSortie: dateSortie,
            realisateur: realisateur,
            bandeAnnonce: bandeAnnonce,
            estArtEtEssai: estArtEtEssai,
            estCoupDeCoeur: estCoupDeCoeur
        )
    }
}
