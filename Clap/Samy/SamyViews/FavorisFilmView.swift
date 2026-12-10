import SwiftUI

struct FavorisFilm: View {
    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(LocalisationManager.self) private var localisation
    @Environment(\.dismiss) private var dismiss
    
    //ATE : Début ajout

    @Environment(SessionViewModel.self) private var session
    
    //ATE: Fin ajout

    @State private var searchText = ""
    @State private var rechercheVisible = false

    // Grille 2 colonnes comme sur la page films
    private let colonnes = [
        GridItem(.flexible(), spacing: .espace4),
        GridItem(.flexible(), spacing: .espace4)
    ]

    var body: some View {
        let liste = viewModel.filmsFavoris(recherche: searchText)

        ScrollView {
            VStack(alignment: .leading, spacing: .espace4) {
                enTete(nb: liste.count)

                // Affiche un message si la liste est vide
                if liste.isEmpty {
                    Text("Aucun film favori pour le moment.")
                        .font(.sousTitreItalique)
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, .espace6)
                } else {
                    LazyVGrid(columns: colonnes, spacing: .espace6) {
                        ForEach(liste) { film in
                            NavigationLink {
                                FilmDetailsView(film: film)
                            } label: {
                                FilmCardView(
                                    film: film,
                                    sallesTexte: viewModel.sallesTexte(
                                        pour: film,
                                        autourDeMaPosition: localisation.autourDeMaPosition,
                                        distanceKm: localisation.distance,
                                        localisation: localisation
                                    ),
                                    estFavori: viewModel.filmsFavorisIDs.contains(film.id),
                                    //ATE : début modif : ajout session
                                    
                                    onToggleFavori: { viewModel.toggleFavoriFilm(film.id, session: session) }
                                    //ATE: fin modif
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, .espace4)
            .padding(.bottom, .espace6)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    // Bouton retour, barre de recherche, logo + titre + loupe et compteur
    private func enTete(nb: Int) -> some View {
        VStack(alignment: .leading, spacing: .espace2) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            if rechercheVisible {
                BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un film favori")
            }

            HStack(spacing: .espace2) {
                Image(.logo)
                    .resizable()
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: .rayonM))

                Text("Favoris")
                    .font(.titrePage)
                    .foregroundStyle(.white)

                Spacer()

                Button {
                    rechercheVisible.toggle()
                    if !rechercheVisible {
                        searchText = ""
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }

            Text("\(nb) \(nb > 1 ? "films" : "film")")
                .font(.sousTitreItalique)
                .foregroundStyle(Color(.fondTextItalique))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

#Preview {
    NavigationStack {
        FavorisFilm()
            .environment(FilmsViewModel())
            .environment(LocalisationManager())
            .environment(SessionViewModel())
    }
}
