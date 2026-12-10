import SwiftUI

struct PageFilmsView: View {
    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(LocalisationManager.self) private var localisation
    //ATE: Ajout variable d'environnement pour gérer les favoris et like
    @Environment(SessionViewModel.self) private var session
    // fin ajout

    private let colonnes = [GridItem(.flexible()), GridItem(.flexible())]

    @State private var searchText = ""
    @State private var rechercheVisible = false
    @State private var themeSelectionne = "Tous"
    @State private var ville = ""
    @State private var carteOuverte = false

    // Liste des films déjà filtrés selon les critères actifs
    private var filmsFiltres: [Film] {
        viewModel.filmsAffiches(
            recherche: searchText, theme: themeSelectionne,
            autourDeMaPosition: localisation.autourDeMaPosition,
            distanceKm: localisation.distance, localisation: localisation
        )
    }

    var body: some View {
        @Bindable var loc = localisation

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: .espace6) {
                    // Barre de recherche affichée tout en haut quand la loupe est activée (comme Allan)
                    if rechercheVisible {
                        BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un film")
                    }

                    entete

                    // Filtre lieu + rayon en km, ouvre la carte quand on clique
                    FiltrePositionView(
                        autourDeMaPosition: $loc.autourDeMaPosition, distance: $loc.distance,
                        titre: loc.autourDeMaPosition ? loc.nomLieuActif : "Autour de ma position",
                        onOuvrirCarte: { loc.demanderPositionActuelle(); carteOuverte = true }
                    )

                    sousTitre
                    grille
                }
                .foregroundStyle(.white).padding(.horizontal, .espace4)
            }
            .background(Color(.fondEcran).ignoresSafeArea())
            // Ouvre la carte des cinémas
            .sheet(isPresented: $carteOuverte) {
                CarteCinemasView(
                    localisation: loc, cinemas: cinemas, ville: $ville,
                    autourDeMaPosition: $loc.autourDeMaPosition, distanceKm: loc.distance,
                    afficheBarreRecherche: true, closeMap: { carteOuverte = false }
                )
            }
            .navigationDestination(for: Film.self) { film in FilmDetailsView(film: film) }
        }
    }

    // Logo + Titre "Films" en serif + menu thèmes + loupe
    private var entete: some View {
        HStack {
            Image(.logo)
                .resizable()
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                .accessibilityLabel("Clap")

            Text("Films")
                .font(.titrePage)
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Menu {
                ForEach(viewModel.themesDisponibles, id: \.self) { theme in
                    Button { themeSelectionne = theme } label: {
                        Label(theme, systemImage: themeSelectionne == theme ? "checkmark" : "")
                    }
                }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 22))
                    .foregroundStyle(themeSelectionne == "Tous" ? .white : Color(.fondAffiche))
            }
            .accessibilityLabel("Filtrer par thème")

            Button {
                rechercheVisible.toggle()
                if !rechercheVisible { searchText = "" }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 25))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Rechercher")
        }
    }

    // Sous-titre "À l'affiche" et compteur calculé à partir de filmsFiltres
    private var sousTitre: some View {
        let nb = filmsFiltres.count
        return HStack {
            Text("À l'affiche").font(.titreSection)
            Spacer()
            Text(nb > 1 ? "\(nb) films" : "\(nb) film")
                .font(.sousTitreItalique).foregroundStyle(.white.opacity(0.7))
        }
    }

    // Grille des films sur 2 colonnes avec lien vers la description
    private var grille: some View {
        LazyVGrid(columns: colonnes, spacing: .espace4) {
            ForEach(filmsFiltres) { film in
                NavigationLink(value: film) {
                    FilmCardView(
                        film: film,
                        sallesTexte: viewModel.sallesTexte(
                            pour: film, autourDeMaPosition: localisation.autourDeMaPosition,
                            distanceKm: localisation.distance, localisation: localisation
                            //ATE: Début modification ajout code
                        ),

                                            estFavori: session.isConnected &&
                                                viewModel.filmsFavorisIDs.contains(film.id),

                                            onToggleFavori: session.isConnected ? {

                                                viewModel.toggleFavoriFilm(
                                                    film.id,
                                                    session: session
                                                )

                                            } : nil
                                        )
                    //ATE: fin modification ajout code
                }.buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    PageFilmsView()
        .environment(FilmsViewModel())
        .environment(LocalisationManager())
        .environment(SessionViewModel())
}
