import SwiftUI

struct PageCinemasView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LocalisationManager.self) private var localisation
    //ATE: Ajout variables pour gérer les favoris :
    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(SessionViewModel.self) private var session
    //ATE: fin ajout

    var film: Film? = nil
    var listeCinemas: [Cinema] = cinemas
    var toutesLesSeances: [Seance] = seances

    @State private var searchText = ""
    @State private var rechercheVisible = false
    @State private var cartePleinEcran = false
    @State private var villeFiltre = ""

    // Cinémas qui correspondent aux filtres, triés du plus proche au plus loin
    private var cinemasTries: [Cinema] {
        let texte = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        // IDs des cinémas qui diffusent le film sélectionné (si un film est choisi)
        let idsFilm: Set<Cinema.ID>?
        if let filmSelectionne = film {
            let seancesDuFilm = toutesLesSeances.filter { seance in
                seance.film == filmSelectionne
            }
            idsFilm = Set(seancesDuFilm.map(\.cinema.id))
        } else {
            idsFilm = nil
        }

        let filtres = listeCinemas.filter { cinema in
            estValide(cinema, texte: texte, idsFilm: idsFilm)
        }

        return filtres.sorted { cinemaA, cinemaB in
            localisation.distanceKm(vers: cinemaA) < localisation.distanceKm(vers: cinemaB)
        }
    }

    var body: some View {
        @Bindable var loc = localisation

        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                boutonRetour

                if rechercheVisible {
                    BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un cinéma")
                }

                enteteSection

                // Mini carte avec bouton pour passer en plein écran
                ZStack(alignment: .topTrailing) {
                    CarteCinemasView(
                        localisation: loc,
                        cinemas: cinemasTries,
                        ville: $villeFiltre,
                        autourDeMaPosition: $loc.autourDeMaPosition,
                        distanceKm: loc.distance,
                        afficheBarreRecherche: false,
                        closeMap: nil
                    )
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                    .allowsHitTesting(false)

                    Button {
                        cartePleinEcran = true
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.footnote.bold())
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(Color(.fondEcran).opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: .rayonS))
                    }
                    .buttonStyle(.plain)
                    .padding(.espace2)
                    .accessibilityLabel("Agrandir la carte")
                }

                FiltrePositionView(
                    autourDeMaPosition: $loc.autourDeMaPosition,
                    distance: $loc.distance,
                    titre: loc.autourDeMaPosition ? loc.nomLieuActif : "Autour de ma position",
                    onOuvrirCarte: {
                        loc.demanderPositionActuelle()
                        cartePleinEcran = true
                    }
                )

                Text("CINÉMAS À PROXIMITÉ")
                    .font(.etiquette)
                    .foregroundStyle(.white.opacity(0.75))

                VStack(spacing: .espace4) {
                    ForEach(cinemasTries) { cinema in
//                        //ATE: Début des modifications
//                        CinemaCardView(cinema: cinema, distanceKm: localisation.distanceKm(vers: cinema))
                    
                        // ATE : Gestion des favoris des cinémas

                        CinemaCardView(
                            cinema: cinema,
                            distanceKm: localisation.distanceKm(vers: cinema),

                            estFavori: session.isConnected &&
                                viewModel.cinemasFavorisIDs.contains(cinema.id),

                            onToggleFavori: session.isConnected ? {
                                viewModel.toggleFavoriCinema(
                                    cinema.id,
                                    session: session
                                )
                            } : nil
                        )

                        // ATE : Fin gestion des favoris
                        
                        
                    //ATE: fin des modifications
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, .espace4)
            .padding(.bottom, .espace6)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $cartePleinEcran) {
            CarteCinemasView(
                localisation: loc,
                cinemas: cinemasTries,
                ville: $villeFiltre,
                autourDeMaPosition: $loc.autourDeMaPosition,
                distanceKm: loc.distance,
                afficheBarreRecherche: true,
                closeMap: { cartePleinEcran = false }
            )
        }
    }

    private func estValide(_ cinema: Cinema, texte: String, idsFilm: Set<Cinema.ID>?) -> Bool {
        let filmOK = idsFilm?.contains(cinema.id) ?? true
        let texteOK = texte.isEmpty
            || cinema.nom.localizedCaseInsensitiveContains(texte)
            || cinema.ville.localizedCaseInsensitiveContains(texte)
        let distanceOK = !localisation.autourDeMaPosition
            || localisation.distanceKm(vers: cinema) <= Double(localisation.distance)
        return filmOK && texteOK && distanceOK
    }

    private var boutonRetour: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 44, height: 44)
                .background(Color(red: 0.45, green: 0.65, blue: 0.80))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Retour")
    }

    private var enteteSection: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            HStack {
                Image(.logo)
                    .resizable()
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                    .accessibilityLabel("Clap")

                Text("Cinémas à proximité")
                    .font(.system(size: 32, weight: .regular, design: .serif))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)

                Spacer()

                Button {
                    rechercheVisible.toggle()
                    if !rechercheVisible { searchText = "" }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 25))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Rechercher un cinéma")
            }

            Text(film != nil ? "Séances pour \(film!.titre)" : "Dans la ville et à proximité")
                .font(.corpsFort)
                .foregroundStyle(.white.opacity(0.75))
        }
    }
}

////ATE: Modification de la Preview
//#Preview {
//    NavigationStack { PageCinemasView(film: braves).environment(LocalisationManager()) }
//}
#Preview {

    NavigationStack {

        PageCinemasView(film: braves)
    }
    .environment(LocalisationManager())
    .environment(FilmsViewModel())
    .environment(SessionViewModel())
}
