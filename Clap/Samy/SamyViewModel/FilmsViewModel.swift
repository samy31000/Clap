import Foundation
import Observation

@Observable
final class FilmsViewModel {
    private(set) var tousLesFilms = films
    private let toutesLesSeances = seances

    private(set) var filmsFavorisIDs: Set<Film.ID> = []
    private(set) var cinemasFavorisIDs: Set<Cinema.ID> = []
    
    // MARK: - Initialisation du catalogue

    @MainActor
    init() {

        chargerFilmsPublies()
    }

    // MARK: - Chargement des publications persistantes

    @MainActor
    private func chargerFilmsPublies() {

        do {

            let repository = try PublicationFilmContainer
                .shared.creerRepository()

            let publications = try repository
                .recupererPublications()

            for publication in publications {

                ajouterFilm(publication.versFilm())
            }

        } catch {

            print(
                "CLAP : erreur de chargement des films publiés : \(error)"
            )
        }
    }
    // AJOUTÉ : stockage des likes totaux par film, des likes de l'utilisateur connecté et du seuil à 100 likes
    private var likesParFilm: [Film.ID: Int] = [:]
    private var filmsLikesUtilisateur: Set<Film.ID> = []
    private let seuilCoupDeCoeur = 100
    
    // MARK: - Gestion des interactions persistantes

    private(set) var emailUtilisateurActif: String?

    private(set) var erreurInteractions: String?
    

    // Liste des genres triés avec "Tous" au début
    var themesDisponibles: [String] {
        ["Tous"] + Set(tousLesFilms.map(\.genre)).sorted()
    }
    
    //ATE : Début des modifications :

//    func toggleFavoriFilm(_ id: Film.ID) {
//        if filmsFavorisIDs.contains(id) { filmsFavorisIDs.remove(id) } else { filmsFavorisIDs.insert(id) }
//    }
//
//    func toggleFavoriCinema(_ id: Cinema.ID) {
//        if cinemasFavorisIDs.contains(id) { cinemasFavorisIDs.remove(id) } else { cinemasFavorisIDs.insert(id) }
//    }
  
    @MainActor
    func toggleFavoriFilm(
        _ id: Film.ID,
        session: SessionViewModel
    ) {

        guard let film = tousLesFilms.first(
            where: { $0.id == id }
        ) else {

            return
        }

        executerInteraction(session: session) {

            try InteractionUserService.basculerFavoriFilm(
                film: film,
                session: session
            )
        }
    }
    
    @MainActor
    func toggleFavoriCinema(
        _ id: Cinema.ID,
        session: SessionViewModel
    ) {

        guard let cinema = cinemas.first(
            where: { $0.id == id }
        ) else {

            return
        }

        executerInteraction(session: session) {

            try InteractionUserService.basculerFavoriCinema(
                cinema: cinema,
                session: session
            )
        }
    }
    
    
    //ATE : fin des modifications

    func filmsFavoris(recherche: String = "") -> [Film] {
        let q = recherche.trimmingCharacters(in: .whitespacesAndNewlines)
        return tousLesFilms.filter { filmsFavorisIDs.contains($0.id) && (q.isEmpty || $0.titre.localizedCaseInsensitiveContains(q)) }
    }

    func cinemasFavoris(from liste: [Cinema], recherche: String = "") -> [Cinema] {
        let q = recherche.trimmingCharacters(in: .whitespacesAndNewlines)
        return liste.filter { cinemasFavorisIDs.contains($0.id) && (q.isEmpty || $0.nom.localizedCaseInsensitiveContains(q)) }
    }
    //ATE : Début ajout code pour gérer les likes :
    // MARK: - Consultation des films likés

    func filmsLikes(recherche: String = "") -> [Film] {

        let q = recherche.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        return tousLesFilms.filter { film in

            estLikeParUtilisateur(film) &&
            (
                q.isEmpty ||
                film.titre.localizedCaseInsensitiveContains(q)
            )
        }
    }
    // MARK: - Compteurs des interactions personnelles

    var nombreFilmsLikes: Int {
        filmsLikesUtilisateur.count
    }

    var nombreFilmsFavoris: Int {
        filmsFavorisIDs.count
    }

    var nombreCinemasFavoris: Int {
        cinemasFavorisIDs.count
    }
    
    //ATE: fin ajout
    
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
    //ATE: Début des modifications :
//    func basculerLike(pour film: Film, estConnecte: Bool) {
//        guard estConnecte else { return } // bloque si non connecté
//
//        let actuel = nombreLikes(pour: film)
//        if filmsLikesUtilisateur.contains(film.id) {
//            filmsLikesUtilisateur.remove(film.id)
//            likesParFilm[film.id] = max(0, actuel - 1) // retire le like sans descendre sous 0
//        } else {
//            filmsLikesUtilisateur.insert(film.id)
//            likesParFilm[film.id] = actuel + 1 // ajoute 1 like
//        }
//    }
    @MainActor
    func basculerLike(
        pour film: Film,
        session: SessionViewModel
    ) {

        executerInteraction(session: session) {

            try InteractionUserService.basculerLike(
                film: film,
                session: session
            )
        }
    }
    
    
    //ATE : fin des modifications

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
    
    // MARK: - Chargement des interactions persistantes

    @MainActor
    func chargerInteractions(
        session: SessionViewModel
    ) {

        reinitialiserInteractionsPersonnelles()

        likesParFilm.removeAll()

        erreurInteractions = nil

        do {

            // 1. Récupération des compteurs globaux

            let compteurs = try InteractionUserService
                .recupererCompteursLikes()

            for film in tousLesFilms {

                let reference = ReferenceInteractionService
                    .referenceFilm(film)

                likesParFilm[film.id] = compteurs[
                    reference,
                    default: 0
                ]
            }

            // 2. Vérification de la session

            guard let profil = session.profilConnected else {

                return
            }

            // 3. Récupération des interactions personnelles

            let interactions = try InteractionUserService
                .recupererInteractionsUtilisateur(
                    session: session
                )

            // 4. Reconstruction des collections

            for interaction in interactions {

                switch interaction.typeInteraction {

                case .likeFilm:

                    for film in tousLesFilms
                    where ReferenceInteractionService
                        .referenceFilm(film)
                        == interaction.referenceCible {

                        filmsLikesUtilisateur.insert(film.id)
                    }

                case .favoriFilm:

                    for film in tousLesFilms
                    where ReferenceInteractionService
                        .referenceFilm(film)
                        == interaction.referenceCible {

                        filmsFavorisIDs.insert(film.id)
                    }

                case .favoriCinema:

                    for cinema in cinemas
                    where ReferenceInteractionService
                        .referenceCinema(cinema)
                        == interaction.referenceCible {

                        cinemasFavorisIDs.insert(cinema.id)
                    }
                }
            }

            // 5. Identification du compte actif

            emailUtilisateurActif = profil.email
                .trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
                .lowercased()

        } catch {

            reinitialiserInteractionsPersonnelles()

            erreurInteractions =
                "Impossible de charger les interactions."

            print(
                "CLAP : erreur de chargement des interactions : \(error)"
            )
        }
    }
    // MARK: - Réinitialisation des interactions personnelles

    @MainActor
    func reinitialiserInteractionsPersonnelles() {

        filmsFavorisIDs.removeAll()

        cinemasFavorisIDs.removeAll()

        filmsLikesUtilisateur.removeAll()

        emailUtilisateurActif = nil
    }
    // MARK: - Exécution des interactions persistantes

    @MainActor
    private func executerInteraction(
        session: SessionViewModel,
        action: () throws -> Bool
    ) {

        erreurInteractions = nil

        guard session.isConnected else {

            reinitialiserInteractionsPersonnelles()

            erreurInteractions =
                "Vous devez être connecté pour effectuer cette action."

            return
        }

        do {

            _ = try action()

            chargerInteractions(session: session)

        } catch {

            chargerInteractions(session: session)

            erreurInteractions =
                "Impossible d'enregistrer votre interaction."

            print(
                "CLAP : erreur d'enregistrement de l'interaction : \(error)"
            )
        }
    }
    
}
