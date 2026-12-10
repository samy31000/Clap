//
//  LikesFilmView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 10/12/2026.
//



import SwiftUI

struct LikesFilmView: View {

    // MARK: - Environnement

    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(LocalisationManager.self) private var localisation
    @Environment(SessionViewModel.self) private var session
    @Environment(\.dismiss) private var dismiss

    // MARK: - Recherche

    @State private var searchText = ""
    @State private var rechercheVisible = false

    // MARK: - Configuration de la grille

    private let colonnes = [
        GridItem(.flexible(), spacing: .espace4),
        GridItem(.flexible(), spacing: .espace4)
    ]

    // MARK: - Films likés

    private var filmsLikes: [Film] {

        guard session.isConnected else {
            return []
        }

        return viewModel.filmsLikes(
            recherche: searchText
        )
    }

    // MARK: - Interface principale

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: .espace4) {

                enTete

                if let erreur = viewModel.erreurInteractions {

                    Text(erreur)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                if filmsLikes.isEmpty {

                    listeVide

                } else {

                    grilleFilms
                }
            }
            .padding(.horizontal, .espace4)
            .padding(.bottom, .espace6)
        }
        .background(Color.fondEcran.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - En-tête

    private var enTete: some View {

        VStack(alignment: .leading, spacing: .espace2) {

            boutonRetour

            if rechercheVisible {

                BarreRechercheView(
                    searchText: $searchText,
                    placeholder: "Rechercher un film liké"
                )
            }

            HStack(spacing: .espace2) {

                Image(.logo)
                    .resizable()
                    .frame(width: 44, height: 44)
                    .clipShape(
                        RoundedRectangle(cornerRadius: .rayonM)
                    )

                Text("Mes films likés")
                    .font(.titrePage)
                    .foregroundStyle(.white)

                Spacer()

                boutonRecherche
            }

            Text(
                "\(filmsLikes.count) \(filmsLikes.count > 1 ? "films" : "film")"
            )
            .font(.sousTitreItalique)
            .foregroundStyle(Color.fondTextItalique)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    // MARK: - Bouton retour

    private var boutonRetour: some View {

        Button {

            dismiss()

        } label: {

            Image(systemName: "chevron.left")
                .font(.title3.bold())
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Retour")
    }

    // MARK: - Bouton recherche

    private var boutonRecherche: some View {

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
        .accessibilityLabel("Rechercher un film")
    }

    // MARK: - Liste vide

    private var listeVide: some View {

        VStack(spacing: .espace4) {

            Image(systemName: "hand.thumbsup")
                .font(.system(size: 40))
                .foregroundStyle(Color.fondAffiche)

            Text(
                searchText.isEmpty
                    ? "Vous n'avez encore liké aucun film."
                    : "Aucun film ne correspond à votre recherche."
            )
            .font(.sousTitreItalique)
            .foregroundStyle(.white.opacity(0.75))
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, .espace6)
    }

    // MARK: - Grille des films likés

    private var grilleFilms: some View {

        LazyVGrid(
            columns: colonnes,
            spacing: .espace6
        ) {

            ForEach(filmsLikes) { film in

                NavigationLink {

                    FilmDetailsView(film: film)

                } label: {

                    FilmCardView(
                        film: film,

                        sallesTexte: viewModel.sallesTexte(
                            pour: film,
                            autourDeMaPosition:
                                localisation.autourDeMaPosition,
                            distanceKm: localisation.distance,
                            localisation: localisation
                        ),

                        estFavori: viewModel.filmsFavorisIDs
                            .contains(film.id),

                        onToggleFavori: {

                            viewModel.toggleFavoriFilm(
                                film.id,
                                session: session
                            )
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        LikesFilmView()
    }
    .environment(FilmsViewModel())
    .environment(LocalisationManager())
    .environment(SessionViewModel())
}
