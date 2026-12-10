//
//  PublishedFilmsView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 10/12/2026.
//
//
//  FilmsPubliesView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 10/12/2026.
//

import SwiftUI

struct PublishedFilmsView: View {

    // MARK: - ViewModel

    let viewModel: ProfilViewModel

    // MARK: - Interface principale

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 16) {

                enTete

                if let erreur = viewModel.erreurPublications {

                    Text(erreur)
                        .font(.footnote)
                        .foregroundStyle(.red)

                } else if viewModel.filmsPublies.isEmpty {

                    listeVide

                } else {

                    listePublications
                }
            }
            .padding()
        }
        .background(Color.fondEcran.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {

            viewModel.chargerPublications()
        }
    }

    // MARK: - En-tête

    private var enTete: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Mes films publiés")
                .titreFieldStyle()

            if viewModel.erreurPublications == nil {

                HStack {

                    Spacer()

                    Text(
                        "\(viewModel.nombreFilmsPublies) \(viewModel.nombreFilmsPublies > 1 ? "films publiés" : "film publié")"
                    )
                    .font(.sousTitreItalique)
                    .foregroundStyle(Color.fondTextItalique)
                }
            }
        }
    }

    // MARK: - Liste vide

    private var listeVide: some View {

        VStack(spacing: 16) {

            Image(systemName: "film")
                .font(.system(size: 40))
                .foregroundStyle(Color.fondAffiche)

            Text("Vous n'avez encore publié aucun film.")
                .font(.sousTitreItalique)
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    // MARK: - Liste des publications

    private var listePublications: some View {

        LazyVStack(spacing: 12) {

            ForEach(
                viewModel.filmsPublies,
                id: \.id
            ) { publication in

                cartePublication(publication)
            }
        }
    }

    // MARK: - Présentation d'un film publié

    private func cartePublication(
        _ publication: FilmPublication
    ) -> some View {

        HStack(alignment: .top, spacing: 12) {

            AfficheFilmView(
                reference: publication.affiche
            )
            .frame(width: 80, height: 115)
            .clipShape(
                RoundedRectangle(cornerRadius: 8)
            )

            VStack(alignment: .leading, spacing: 6) {

                Text(publication.titre)
                    .font(.corpsFort)
                    .foregroundStyle(.white)

                Text(
                    "\(publication.genre) · \(publication.duree) min"
                )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.75))

                Text(publication.realisateur)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))

                Text(
                    "Publié le \(publication.datePublication.formatted(date: .numeric, time: .omitted))"
                )
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Preview

#Preview {

    let profil = Profil(
        nom: "Dupont",
        prenom: "Camille",
        email: "camille@example.com",
        role: .producteur,
        ville: "Nîmes",
        biographie: "Producteur de cinéma indépendant."
    )

    NavigationStack {

        PublishedFilmsView(
            viewModel: ProfilViewModel(profil: profil)
        )
    }
}
