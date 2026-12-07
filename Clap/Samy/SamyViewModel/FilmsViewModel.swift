import Foundation
import Observation

@Observable
final class FilmsViewModel {
    private let tousLesFilms = films
    private let toutesLesSeances = seances

    // Liste des genres triés avec "Tous" au début
    var themesDisponibles: [String] {
        ["Tous"] + Set(tousLesFilms.map(\.genre)).sorted()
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
            let distanceOK = !autourDeMaPosition || localisation == nil || toutesLesSeances.contains {
                $0.film == film && localisation!.distanceKm(vers: $0.cinema) <= Double(distanceKm)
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
        var cinemas = Set(toutesLesSeances.filter { $0.film == film }.map(\.cinema))
        if autourDeMaPosition, let localisation {
            cinemas = cinemas.filter { localisation.distanceKm(vers: $0) <= Double(distanceKm) }
        }
        guard !cinemas.isEmpty else { return nil }
        return cinemas.count == 1 ? "1 salle près de vous" : "\(cinemas.count) salles près de vous"
    }
}
