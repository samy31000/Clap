import SwiftUI

// Page des cinémas : carte, filtres et liste des salles
struct PageCinemasView: View {
    @Environment(LocalisationManager.self) private var localisation
    var film: Film? = nil
    var listeCinemas: [Cinema] = cinemas
    var toutesLesSeances: [Seance] = seances

    @State private var searchText = ""
    @State private var rechercheVisible = false
    @State private var cartePleinEcran = false
    @State private var villeFiltre = ""

    // Cinémas filtrés puis triés du plus proche au plus loin
    private var cinemasTries: [Cinema] {
        let texte = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let idsFilm = film.map { f in
            Set(toutesLesSeances.filter { $0.film == f }.map(\.cinema.id))
        }

        return listeCinemas
            .filter { cinema in
                let filmOK = idsFilm?.contains(cinema.id) ?? true
                return filmOK
                    && correspondRecherche(cinema, texte: texte)
                    && correspondDistance(cinema)
            }
            .sorted { localisation.distanceKm(vers: $0) < localisation.distanceKm(vers: $1) }
    }

    var body: some View {
        @Bindable var loc = localisation

        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                enteteLogo

                // Barre de recherche affichée uniquement quand on clique sur la loupe
                if rechercheVisible {
                    BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un cinéma")
                }

                titreSection
                apercuCarte(loc)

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

                // Liste des cartes cinéma
                VStack(spacing: .espace4) {
                    ForEach(cinemasTries) { cinema in
                        CinemaCardView(
                            cinema: cinema,
                            distanceKm: localisation.distanceKm(vers: cinema)
                        )
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, .espace4)
            .padding(.bottom, .espace6)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
        // Ouverture de la carte en grand
        .sheet(isPresented: $cartePleinEcran) {
            vueCarte(loc, pleinEcran: true)
        }
    }

    private func correspondRecherche(_ cinema: Cinema, texte: String) -> Bool {
        if texte.isEmpty { return true }
        if cinema.nom.localizedCaseInsensitiveContains(texte) { return true }
        return cinema.ville.localizedCaseInsensitiveContains(texte)
    }

    private func correspondDistance(_ cinema: Cinema) -> Bool {
        if !localisation.autourDeMaPosition { return true }
        return localisation.distanceKm(vers: cinema) <= Double(localisation.distance)
    }

    private func vueCarte(_ loc: LocalisationManager, pleinEcran: Bool) -> some View {
        @Bindable var loc = loc

        return CarteCinemasView(
            localisation: loc,
            cinemas: cinemasTries,
            ville: $villeFiltre,
            autourDeMaPosition: $loc.autourDeMaPosition,
            distanceKm: loc.distance,
            afficheBarreRecherche: pleinEcran,
            closeMap: pleinEcran ? { cartePleinEcran = false } : nil
        )
    }

    // Logo et bouton loupe
    private var enteteLogo: some View {
        HStack {
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(height: 36)
                .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                .accessibilityLabel("Clap")

            Spacer()

            Button {
                rechercheVisible.toggle()
                if !rechercheVisible { searchText = "" }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.title3)
            }
            .accessibilityLabel("Rechercher un cinéma")
        }
    }

    // Titre et rappel du film si filtré
    private var titreSection: some View {
        VStack(alignment: .leading, spacing: .espace1) {
            Text("Cinémas à proximité")
                .font(.grandTitre)

            Text(film != nil ? "Séances pour \(film!.titre)" : "Dans la ville et à proximité")
                .font(.sousTitreItalique)
                .foregroundStyle(.white.opacity(0.75))
        }
    }

    // Aperçu carte avec bouton agrandir
    private func apercuCarte(_ loc: LocalisationManager) -> some View {
        ZStack(alignment: .topTrailing) {
            vueCarte(loc, pleinEcran: false)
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
    }
}

#Preview {
    NavigationStack {
        PageCinemasView(film: braves)
            .environment(LocalisationManager())
    }
}
