import SwiftUI

struct FavorisCinemasView: View {
    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(LocalisationManager.self) private var localisation
    @Environment(\.dismiss) private var dismiss
    //ATE : début ajout:
    @Environment(SessionViewModel.self) private var session
    //ATE : fin ajout

    var listeCinemas: [Cinema] = cinemas
    @State private var searchText = ""
    @State private var rechercheVisible = false

    var body: some View {
        let liste = viewModel.cinemasFavoris(from: listeCinemas, recherche: searchText)

        ScrollView {
            VStack(alignment: .leading, spacing: .espace4) {
                enTete(nb: liste.count)

                // Affiche un message si la liste est vide
                if liste.isEmpty {
                    Text("Aucun cinéma favori pour le moment.")
                        .font(.sousTitreItalique)
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, .espace6)
                } else {
                    VStack(spacing: .espace4) {
                        ForEach(liste) { cinema in
                            CinemaCardView(
                                cinema: cinema,
                                distanceKm: localisation.distanceKm(vers: cinema),
                                estFavori: viewModel.cinemasFavorisIDs.contains(cinema.id),
                                // ATE: Début modification : ajout session
                                onToggleFavori: { viewModel.toggleFavoriCinema(cinema.id, session: session) }
                                //ATE: fin modification
                            )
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
                BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un cinéma favori")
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

            Text("\(nb) \(nb > 1 ? "cinémas" : "cinéma")")
                .font(.sousTitreItalique)
                .foregroundStyle(Color(.fondTextItalique))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

#Preview {
    NavigationStack {
        FavorisCinemasView()
            .environment(FilmsViewModel())
            .environment(LocalisationManager())
            .environment(SessionViewModel())
    }
}
