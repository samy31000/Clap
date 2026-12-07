import SwiftUI

struct PageCinemasView: View {
    @Environment(LocalisationManager.self) private var localisation
    var film: Film? = nil
    var listeCinemas: [Cinema] = cinemas
    var toutesLesSeances: [Seance] = seances

    @State private var searchText = ""
    @State private var rechercheVisible = false
    @State private var cartePleinEcran = false
    @State private var villeFiltre = ""

    // Garde les cinémas valides (film, texte, distance) et les trie du plus proche au plus loin
    private var cinemasTries: [Cinema] {
        let texte = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let idsFilm = film.map { f in Set(toutesLesSeances.filter { $0.film == f }.map(\.cinema.id)) }

        return listeCinemas
            .filter { estValide($0, texte: texte, idsFilm: idsFilm) }
            .sorted { localisation.distanceKm(vers: $0) < localisation.distanceKm(vers: $1) }
    }

    var body: some View {
        @Bindable var loc = localisation

        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                enteteLogo

                // Barre de recherche affichée uniquement quand la loupe est activée
                if rechercheVisible {
                    BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un cinéma")
                }

                titreSection
                apercuCarte(loc)

                // Filtre lieu + rayon en km, ouvre la carte en grand quand on clique sur le lieu
                FiltrePositionView(
                    autourDeMaPosition: $loc.autourDeMaPosition,
                    distance: $loc.distance,
                    titre: loc.autourDeMaPosition ? loc.nomLieuActif : "Autour de ma position",
                    onOuvrirCarte: { loc.demanderPositionActuelle(); cartePleinEcran = true }
                )

                Text("CINÉMAS À PROXIMITÉ").font(.etiquette).foregroundStyle(.white.opacity(0.75))

                // Liste des cartes cinémas
                VStack(spacing: .espace4) {
                    ForEach(cinemasTries) { cinema in
                        CinemaCardView(cinema: cinema, distanceKm: localisation.distanceKm(vers: cinema))
                    }
                }
            }
            .foregroundStyle(.white).padding(.horizontal, .espace4).padding(.bottom, .espace6)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
        // Ouvre la carte en plein écran
        .sheet(isPresented: $cartePleinEcran) { vueCarte(loc, pleinEcran: true) }
    }

    // Vérifie si le cinéma passe les filtres film, texte (nom/ville) et distance
    private func estValide(_ cinema: Cinema, texte: String, idsFilm: Set<Cinema.ID>?) -> Bool {
        let filmOK = idsFilm?.contains(cinema.id) ?? true
        let texteOK = texte.isEmpty
            || cinema.nom.localizedCaseInsensitiveContains(texte)
            || cinema.ville.localizedCaseInsensitiveContains(texte)
        let distanceOK = !localisation.autourDeMaPosition
            || localisation.distanceKm(vers: cinema) <= Double(localisation.distance)
        return filmOK && texteOK && distanceOK
    }

    // Construit la vue carte en mode aperçu ou plein écran
    private func vueCarte(_ loc: LocalisationManager, pleinEcran: Bool) -> some View {
        @Bindable var bindableLoc = loc
        return CarteCinemasView(
            localisation: loc, cinemas: cinemasTries, ville: $villeFiltre,
            autourDeMaPosition: $bindableLoc.autourDeMaPosition, distanceKm: loc.distance,
            afficheBarreRecherche: pleinEcran, closeMap: pleinEcran ? { cartePleinEcran = false } : nil
        )
    }

    // Logo de l'appli et bouton loupe pour ouvrir/fermer la recherche
    private var enteteLogo: some View {
        HStack {
            Image(.logo).resizable().scaledToFit().frame(height: 36)
                .clipShape(RoundedRectangle(cornerRadius: .rayonM)).accessibilityLabel("Clap")
            Spacer()
            Button {
                rechercheVisible.toggle()
                if !rechercheVisible { searchText = "" }
            } label: {
                Image(systemName: "magnifyingglass").font(.title3)
            }.accessibilityLabel("Rechercher un cinéma")
        }
    }

    // Titre de la page et rappel du film sélectionné s'il y en a un
    private var titreSection: some View {
        VStack(alignment: .leading, spacing: .espace1) {
            Text("Cinémas à proximité").font(.grandTitre)
            Text(film != nil ? "Séances pour \(film!.titre)" : "Dans la ville et à proximité")
                .font(.sousTitreItalique).foregroundStyle(.white.opacity(0.75))
        }
    }

    // Mini carte non cliquable directement avec bouton pour passer en plein écran
    private func apercuCarte(_ loc: LocalisationManager) -> some View {
        ZStack(alignment: .topTrailing) {
            vueCarte(loc, pleinEcran: false)
                .frame(height: 190).clipShape(RoundedRectangle(cornerRadius: .rayonM)).allowsHitTesting(false)

            Button { cartePleinEcran = true } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.footnote.bold()).foregroundStyle(.white).padding(10)
                    .background(Color(.fondEcran).opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: .rayonS))
            }.buttonStyle(.plain).padding(.espace2).accessibilityLabel("Agrandir la carte")
        }
    }
}

#Preview {
    NavigationStack { PageCinemasView(film: braves).environment(LocalisationManager()) }
}
