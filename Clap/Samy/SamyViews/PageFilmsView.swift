//
//  PageFilmsView.swift
//  Clap
//
//  Created by Apprenant 100 on 02/12/2026.
//

import SwiftUI

struct PageFilmsView: View {
    @State private var viewModel = FilmsViewModel()

    private let colonnes = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        // NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                Image(.logo)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                    .accessibilityLabel("Clap")

                entete
                sousTitre
                grille
            }
            .foregroundStyle(.white)
            .padding(.horizontal, .espace4)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
        // .navigationDestination(for: Film.self) { film in
        //     FilmDetailsView(film: film)
        // }
        // }
    }

    // Titre page + Boutons filtre et recherche
    private var entete: some View {
        HStack {
            Text("Films")
                .font(.grandTitre)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button { } label: { Image(systemName: "slider.horizontal.3") }
                .accessibilityLabel("Filtrer")
            Button { } label: { Image(systemName: "magnifyingglass") }
                .accessibilityLabel("Rechercher")
        }
    }

    // "À l'affiche" + compteur
    private var sousTitre: some View {
        HStack {
            Text("À l'affiche")
                .font(.titreSection)
            Spacer()
            Text(viewModel.compteurTexte)
                .font(.sousTitreItalique)
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    // Grille 2 colonnes
    private var grille: some View {
        LazyVGrid(columns: colonnes, spacing: .espace4) {
            ForEach(viewModel.filmsAffiches) { film in
                // NavigationLink {
                //     FilmDetailsView(film: film)
                // } label: {
                FilmCardView(film: film,
                             sallesTexte: viewModel.sallesTexte(pour: film))
                // }
                // .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    PageFilmsView()
}
