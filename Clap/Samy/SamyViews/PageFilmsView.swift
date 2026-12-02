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
        GridItem(.flexible(), spacing: .espace4),
        GridItem(.flexible(), spacing: .espace4)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                // manque logo Clap
                entete
                sousTitre
                grille
            }
            .padding(.horizontal, .espace4)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
    }

    // Titre + boutons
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
        .foregroundStyle(.white)
    }

    // "À l'affiche" + compteur
    private var sousTitre: some View {
        HStack {
            Text("À l'affiche")
                .font(.titreSection)
                .foregroundStyle(.white)
            Spacer()
            Text(viewModel.compteurTexte)
                .font(.sousTitreItalique)
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    // Grille 2 colonnes
    private var grille: some View {
        LazyVGrid(columns: colonnes, spacing: .espace6) {
            ForEach(viewModel.filmsAffiches) { film in
                FilmCardView(film: film,
                             sallesTexte: viewModel.sallesTexte(pour: film))
            }
        }
    }
}

#Preview {
    PageFilmsView()
}
