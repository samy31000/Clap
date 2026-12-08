import Foundation
import Observation

@Observable
final class FilmsViewModel {
    private(set) var tousLesFilms = films
    private let toutesLesSeances = seances

    private(set) var filmsFavorisIDs: Set<Film.ID> = []
    private(set) var cinemasFavorisIDs: Set<Cinema.ID> = []

    // Liste des genres triés avec "Tous" au début
    var themesDisponibles: [String] {
        ["Tous"] + Set(tousLesFilms.map(\.genre)).sorted()
    }

    func toggleFavoriFilm(_ id: Film.ID) {
        if filmsFavorisIDs.contains(id) { filmsFavorisIDs.remove(id) } else { filmsFavorisIDs.insert(id) }
    }

    func toggleFavoriCinema(_ id: Cinema.ID) {
        if cinemasFavorisIDs.contains(id) { cinemasFavorisIDs.remove(id) } else { cinemasFavorisIDs.insert(id) }
    }

    func filmsFavoris(recherche: String = "") -> [Film] {
        let q = recherche.trimmingCharacters(in: .whitespacesAndNewlines)
        return tousLesFilms.filter { filmsFavorisIDs.contains($0.id) && (q.isEmpty || $0.titre.localizedCaseInsensitiveContains(q)) }
    }

    func cinemasFavoris(from liste: [Cinema], recherche: String = "") -> [Cinema] {
        let q = recherche.trimmingCharacters(in: .whitespacesAndNewlines)
        return liste.filter { cinemasFavorisIDs.contains($0.id) && (q.isEmpty || $0.nom.localizedCaseInsensitiveContains(q)) }
    }

    // Ajoute le film seulement s'il n'est pas déjà dans la liste
    func ajouterFilm(_ film: Film) {
        let existeDeja = tousLesFilms.contains { filmExistant in
            filmExistant.titre.lowercased() == film.titre.lowercased() &&
            filmExistant.realisateur.lowercased() == film.realisateur.lowercased()
        }
        if existeDeja { return }
        tousLesFilms.append(film)
    }

    // Filtre les films selon la recherche, le thème et le rayon en km
    func filmsAffiches(
        recherche: String, theme: String = "Tous", autourDeMaPosition: Bool = false,
        distanceKm: Int = 10, localisation: LocalisationManager? = nil
    ) -> [Film] {
        let rechercheVide = recherche.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return tousLesFilms.filter { film in
            let themeOK = theme == "Tous" || film.genre == theme
            let rechercheOK = rechercheVide || film.titre.localizedCaseInsensitiveContains(recherche)
            // Garde le film dès qu'une séance est dans un cinéma à portée
            let distanceOK = !autourDeMaPosition || localisation == nil || toutesLesSeances.contains { seance in
                seance.film == film && localisation!.distanceKm(vers: seance.cinema) <= Double(distanceKm)
            }
            return themeOK && rechercheOK && distanceOK
        }
    }

    // Renvoie "1 film" ou "X films" selon le résultat filtré
    func compteurTexte(
        pour recherche: String, theme: String = "Tous", autourDeMaPosition: Bool = false,
        distanceKm: Int = 10, localisation: LocalisationManager? = nil
    ) -> String {
        let nb = filmsAffiches(
            recherche: recherche, theme: theme, autourDeMaPosition: autourDeMaPosition,
            distanceKm: distanceKm, localisation: localisation
        ).count
        return nb > 1 ? "\(nb) films" : "\(nb) film"
    }

    // Renvoie le texte des salles à proximité (filtrées par rayon si actif), ou nil si aucune
    func sallesTexte(
        pour film: Film, autourDeMaPosition: Bool = false,
        distanceKm: Int = 10, localisation: LocalisationManager? = nil
    ) -> String? {
        var cinemas = Set(toutesLesSeances.filter { seance in seance.film == film }.map(\.cinema))
        if autourDeMaPosition, let localisation {
            cinemas = cinemas.filter { cinema in localisation.distanceKm(vers: cinema) <= Double(distanceKm) }
        }
        guard !cinemas.isEmpty else { return nil }
        return cinemas.count == 1 ? "1 salle près de vous" : "\(cinemas.count) salles près de vous"
    }
}
