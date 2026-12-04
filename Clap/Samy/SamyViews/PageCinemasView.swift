import SwiftUI
import MapKit

// Page "Cinémas à proximité" : aperçu carte, recherche, filtre position/km et liste des cinémas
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

    // Cinémas liés au film sélectionné (ou tous si aucun film n'est passé), filtrés et triés par distance
    private var cinemasTries: [Cinema] {
        let rechercheVide = searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        let cinemasDeBase: [Cinema]
        if let film {
            let idsCinemasDuFilm = Set(
                toutesLesSeances
                    .filter { $0.film == film }
                    .map(\.cinema.id)
            )
            cinemasDeBase = listeCinemas.filter { idsCinemasDuFilm.contains($0.id) }
        } else {
            cinemasDeBase = listeCinemas
        }

        return cinemasDeBase
            .filter { cinema in
                let rechercheOK = rechercheVide
                    || cinema.nom.localizedCaseInsensitiveContains(searchText)
                    || cinema.ville.localizedCaseInsensitiveContains(searchText)

                let distanceOK = !filtreActif || localisation.distanceKm(vers: cinema) <= Double(distanceMax)
                return rechercheOK && distanceOK
            }
            .sorted { localisation.distanceKm(vers: $0) < localisation.distanceKm(vers: $1) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .espace6) {
                enteteLogo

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

                enTeteListe

                listeCartesCinemas
            }
            .foregroundStyle(.white)
            .padding(.horizontal, .espace4)
            .padding(.bottom, .espace6)
        }
        .background(Color(.fondEcran).ignoresSafeArea())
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

    // Logo Clap + bouton loupe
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
                if !rechercheVisible {
                    searchText = ""
                }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.title3)
            }
            .accessibilityLabel("Rechercher un cinéma")
        }
    }

    // Titre principal et sous-titre (précise le film si on vient de sa page)
    private var titreSection: some View {
        VStack(alignment: .leading, spacing: .espace1) {
            Text("Cinémas à proximité")
                .font(.grandTitre)

            Text(film != nil ? "Séances pour \(film!.titre)" : "Dans la ville et à proximité")
                .font(.sousTitreItalique)
                .foregroundStyle(.white.opacity(0.75))
        }
    }

    // Encadré carte avec les cinémas filtrés et bouton plein écran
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

    // Ligne "CINÉMAS À PROXIMITÉ"
    private var enTeteListe: some View {
        Text("CINÉMAS À PROXIMITÉ")
            .font(.etiquette)
            .foregroundStyle(.white.opacity(0.75))
    }

    // Liste verticale des cartes cinéma
    private var listeCartesCinemas: some View {
        VStack(spacing: .espace4) {
            ForEach(cinemasTries) { cinema in
                carteCinema(cinema)
            }
        }
    }

    // Carte d'un cinéma : image, nom, adresse, distance et bouton "Voir →"
    private func carteCinema(_ cinema: Cinema) -> some View {
        let km = localisation.distanceKm(vers: cinema)

        return VStack(alignment: .leading, spacing: .espace2) {
            HStack(alignment: .top, spacing: .espace2) {
                imageCinema(cinema)

                VStack(alignment: .leading, spacing: .espace1) {
                    Text("CINÉMA")
                        .font(.etiquette)
                        .foregroundStyle(.white.opacity(0.65))

                    Text(cinema.nom)
                        .font(.corpsFort)
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Label(cinema.adresse, systemImage: "mappin.and.ellipse")
                        .font(.sousTitreItalique)
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)
                }

                Spacer()

                Text(String(format: "%.1f km", km).replacingOccurrences(of: ".", with: ","))
                    .font(.sousTitreItalique)
                    .foregroundStyle(.white.opacity(0.8))
            }

            Divider()
                .overlay(.white.opacity(0.15))

            HStack {
                Text("Séances aujourd'hui")
                    .font(.sousTitreItalique)
                    .foregroundStyle(.white.opacity(0.75))

                Spacer()

                if let urlString = cinema.siteWeb, let url = URL(string: urlString) {
                    Link(destination: url) {
                        HStack(spacing: .espace2) {
                            Text("Voir")
                                .font(.subheadline.bold())
                            Image(systemName: "arrow.right")
                                .font(.caption.bold())
                        }
                        .foregroundStyle(Color(.fondText))
                        .padding(.horizontal, .espace4)
                        .padding(.vertical, .espace2)
                        .background(.yellow)
                        .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(.espace4)
        .background(Color.fondRS.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: .rayonM))
    }

    // Image du cinéma depuis l'Asset Catalog avec repli icône si absente
    private func imageCinema(_ cinema: Cinema) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: .rayonS)
                .fill(Color(.fondEcran).opacity(0.65))

            if UIImage(named: cinema.image) != nil {
                Image(cinema.image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "film")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: .rayonS))
    }
}

#Preview {
    PageCinemasView(localisation: LocalisationManager(), film: braves)
}
