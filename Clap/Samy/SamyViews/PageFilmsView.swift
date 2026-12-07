//
//  PageFilmsView.swift
//  Clap
//
//  Created by Apprenant 100 on 02/12/2026.
//

import SwiftUI

// Écran principal des films avec recherche, filtre par thème, position et grille
struct PageFilmsView: View {
    @State private var viewModel = FilmsViewModel()

    private let colonnes = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    @State private var searchText = ""
    @State private var rechercheVisible = false
    @State private var themeSelectionne = "Tous"
    @State private var ville = ""
    @Environment(LocalisationManager.self) private var localisation
    @State private var carteOuverte = false

    var body: some View {
        @Bindable var localisation = localisation

        NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                Image(.logo)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                    .accessibilityLabel("Clap")

                if rechercheVisible {
                    BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un film")
                }

                entete

                FiltrePositionView(
                    autourDeMaPosition: $localisation.autourDeMaPosition,
                    distance: $localisation.distance,
                    titre: localisation.autourDeMaPosition ? localisation.nomLieuActif : "Autour de ma position",
                    onOuvrirCarte: {
                        localisation.demanderPositionActuelle()
                        carteOuverte = true
                    }
                )

                sousTitre
                grille
            }
            .foregroundStyle(.white)
            .padding(.horizontal, .espace4)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
        .sheet(isPresented: $carteOuverte) {
            CarteCinemasView(
                localisation: localisation,
                cinemas: cinemas,
                ville: $ville,
                autourDeMaPosition: $localisation.autourDeMaPosition,
                distanceKm: localisation.distance,
                afficheBarreRecherche: true,
                closeMap: { carteOuverte = false }
            )
        }
         .navigationDestination(for: Film.self) { film in
             FilmDetailsView(film: film)
         }
         }
    }

    // Titre de la page + boutons de thème et de recherche
    private var entete: some View {
        HStack {
            Text("Films")
                .font(.grandTitre)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            // Choix du thème dans un menu déroulant
            Menu {
                ForEach(viewModel.themesDisponibles, id: \.self) { theme in
                    Button {
                        themeSelectionne = theme
                    } label: {
                        if themeSelectionne == theme {
                            Label(theme, systemImage: "checkmark")
                        } else {
                            Text(theme)
                        }
                    }
                }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .foregroundStyle(themeSelectionne == "Tous" ? .white : Color(.fondAffiche))
            }
            .accessibilityLabel("Filtrer par thème")

            // Affiche ou cache la barre de recherche et vide le texte à la fermeture
            Button {
                rechercheVisible.toggle()
                if !rechercheVisible {
                    searchText = ""
                }
            } label: {
                Image(systemName: "magnifyingglass")
            }
            .accessibilityLabel("Rechercher")
        }
    }

    // Section "À l'affiche" et nombre de films trouvés
    private var sousTitre: some View {
        HStack {
            Text("À l'affiche")
                .font(.titreSection)

            Spacer()

            Text(
                viewModel.compteurTexte(
                    pour: searchText,
                    theme: themeSelectionne,
                    autourDeMaPosition: localisation.autourDeMaPosition,
                    distanceKm: localisation.distance,
                    localisation: localisation
                )
            )
            .font(.sousTitreItalique)
            .foregroundStyle(.white.opacity(0.7))
        }
    }

    // Grille des films filtrés sur 2 colonnes
    private var grille: some View {
        LazyVGrid(columns: colonnes, spacing: .espace4) {
            ForEach(
                viewModel.filmsAffiches(
                    recherche: searchText,
                    theme: themeSelectionne,
                    autourDeMaPosition: localisation.autourDeMaPosition,
                    distanceKm: localisation.distance,
                    localisation: localisation
                )
            ) { film in
                 NavigationLink(value: film) {
                FilmCardView(
                    film: film,
                    sallesTexte: viewModel.sallesTexte(pour: film)
                )
                 }
                 .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    PageFilmsView()
        .environment(LocalisationManager())
}
