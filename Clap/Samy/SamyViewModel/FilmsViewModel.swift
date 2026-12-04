//
//  FilmsViewModel.swift
//  Clap
//
//  Created by Apprenant 100 on 02/12/2026.
//

import Foundation
import Observation

// Gère le filtrage des films et le calcul des infos affichées sur la page films
@Observable
final class FilmsViewModel {

    private let tousLesFilms = films
    private let toutesLesSeances = seances

    // Thèmes disponibles avec "Tous" en premier
    var themesDisponibles: [String] {
        ["Tous"] + Set(tousLesFilms.map(\.genre)).sorted()
    }

    // Films filtrés par recherche, thème et distance
    func filmsAffiches(
        recherche: String,
        theme: String = "Tous",
        autourDeMaPosition: Bool = false,
        distanceKm: Int = 10,
        localisation: LocalisationManager? = nil
    ) -> [Film] {
        let rechercheVide = recherche.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return tousLesFilms.filter { film in
            let themeOK = theme == "Tous" || film.genre == theme
            let rechercheOK = rechercheVide || film.titre.localizedCaseInsensitiveContains(recherche)

            // Garde le film s'il a au moins une séance dans un cinéma dans le rayon choisi
            let distanceOK: Bool
            if autourDeMaPosition, let localisation {
                distanceOK = toutesLesSeances.contains { seance in
                    seance.film == film && localisation.distanceKm(vers: seance.cinema) <= Double(distanceKm)
                }
            } else {
                distanceOK = true
            }

            return themeOK && rechercheOK && distanceOK
        }
    }

    // Texte du compteur ("1 film" ou "X films")
    func compteurTexte(
        pour recherche: String,
        theme: String = "Tous",
        autourDeMaPosition: Bool = false,
        distanceKm: Int = 10,
        localisation: LocalisationManager? = nil
    ) -> String {
        let nombre = filmsAffiches(
            recherche: recherche,
            theme: theme,
            autourDeMaPosition: autourDeMaPosition,
            distanceKm: distanceKm,
            localisation: localisation
        ).count
        return nombre > 1 ? "\(nombre) films" : "\(nombre) film"
    }

    // Nombre de cinémas uniques pour ce film
    private func nombreDeSalles(pour film: Film) -> Int {
        Set(toutesLesSeances.filter { $0.film == film }.map(\.cinema)).count
    }

    // Texte des salles ou nil si aucune
    func sallesTexte(pour film: Film) -> String? {
        let nombre = nombreDeSalles(pour: film)
        guard nombre > 0 else { return nil }
        return nombre == 1 ? "1 salle près de vous" : "\(nombre) salles près de vous"
    }
}
