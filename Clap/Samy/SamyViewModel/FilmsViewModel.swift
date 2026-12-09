import Foundation
import Observation

@Observable
final class FilmsViewModel {
    private(set) var tousLesFilms = films
    private let toutesLesSeances = seances

    private(set) var filmsFavorisIDs: Set<Film.ID> = []
    private(set) var cinemasFavorisIDs: Set<Cinema.ID> = []

    // AJOUTÉ : stockage des likes totaux par film, des likes de l'utilisateur connecté et du seuil à 100 likes
    private var likesParFilm: [Film.ID: Int] = [:]
    private var filmsLikesUtilisateur: Set<Film.ID> = []
    private let seuilCoupDeCoeur = 100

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

    // AJOUTÉ : renvoie le nombre de likes actuel du film (0 par défaut)
    func nombreLikes(pour film: Film) -> Int {
        likesParFilm[film.id] ?? 0
    }

    // AJOUTÉ : indique si l'utilisateur connecté a déjà liké ce film
    func estLikeParUtilisateur(_ film: Film) -> Bool {
        filmsLikesUtilisateur.contains(film.id)
    }

    // AJOUTÉ : affiche la bannière / badge Coup de cœur uniquement à partir de 100 likes (séparé des favoris)
    func estCoupDeCoeur(_ film: Film) -> Bool {
        nombreLikes(pour: film) >= seuilCoupDeCoeur
    }

    // AJOUTÉ : ajoute ou retire un like uniquement si l'utilisateur est connecté
    func basculerLike(pour film: Film, estConnecte: Bool) {
        guard estConnecte else { return } // bloque si non connecté

        let actuel = nombreLikes(pour: film)
        if filmsLikesUtilisateur.contains(film.id) {
            filmsLikesUtilisateur.remove(film.id)
            likesParFilm[film.id] = max(0, actuel - 1) // retire le like sans descendre sous 0
        } else {
            filmsLikesUtilisateur.insert(film.id)
            likesParFilm[film.id] = actuel + 1 // ajoute 1 like
        }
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
