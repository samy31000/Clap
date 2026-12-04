import SwiftUI

// Page des cinémas : carte, filtres et liste des salles
struct PageCinemasView: View {
    var localisation: LocalisationManager
    var film: Film? = nil
    var listeCinemas: [Cinema] = cinemas
    var toutesLesSeances: [Seance] = seances

    @State private var searchText = ""
    @State private var rechercheVisible = false
    @State private var cartePleinEcran = false
    @State private var villeFiltre = ""
    @State private var filtreActif = false
    @State private var distanceMax = 10

    // Cinémas filtrés (par film, recherche et distance) puis triés du plus proche au plus loin
    private var cinemasTries: [Cinema] {
        let texte = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        let idsFilm = film.map { f in
            Set(toutesLesSeances.filter { $0.film == f }.map(\.cinema.id))
        }

        return listeCinemas
            .filter { cinema in
                let filmOK = idsFilm?.contains(cinema.id) ?? true
                let rechercheOK = texte.isEmpty
                    || cinema.nom.localizedCaseInsensitiveContains(texte)
                    || cinema.ville.localizedCaseInsensitiveContains(texte)
                let distanceOK = !filtreActif || localisation.distanceKm(vers: cinema) <= Double(distanceMax)
                return filmOK && rechercheOK && distanceOK
            }
            .sorted { localisation.distanceKm(vers: $0) < localisation.distanceKm(vers: $1) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                enteteLogo

                // Barre de recherche affichée uniquement quand on clique sur la loupe
                if rechercheVisible {
                    BarreRechercheView(searchText: $searchText, placeholder: "Rechercher un cinéma")
                }

                titreSection
                apercuCarte

                FiltrePositionView(
                    autourDeMaPosition: $filtreActif,
                    distance: $distanceMax,
                    titre: filtreActif ? localisation.nomLieuActif : "Autour de ma position",
                    onOuvrirCarte: {
                        localisation.demanderPositionActuelle()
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
            CarteCinemasView(
                localisation: localisation,
                cinemas: cinemasTries,
                ville: $villeFiltre,
                autourDeMaPosition: $filtreActif,
                distanceKm: distanceMax,
                afficheBarreRecherche: true,
                closeMap: { cartePleinEcran = false }
            )
        }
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
    private var apercuCarte: some View {
        ZStack(alignment: .topTrailing) {
            CarteCinemasView(
                localisation: localisation,
                cinemas: cinemasTries,
                ville: $villeFiltre,
                autourDeMaPosition: $filtreActif,
                distanceKm: distanceMax,
                afficheBarreRecherche: false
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
    }
}

#Preview {
    PageCinemasView(localisation: LocalisationManager(), film: braves)
}
