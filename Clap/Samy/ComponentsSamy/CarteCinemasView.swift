import SwiftUI
import MapKit

// Affiche la carte avec les marqueurs des cinémas, la recherche de ville et les suggestions
struct CarteCinemasView: View {
    var localisation: LocalisationManager
    var cinemas: [Cinema]
    @Binding var ville: String
    @Binding var autourDeMaPosition: Bool
    var distanceKm: Int = 10
    var afficheBarreRecherche: Bool = true
    var closeMap: (() -> Void)? = nil

    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        ZStack(alignment: .top) {
            Map(position: $cameraPosition) {
                UserAnnotation() // position GPS de l'utilisateur

                ForEach(cinemas) { cinema in
                    Marker(
                        cinema.nom,
                        coordinate: CLLocationCoordinate2D(latitude: cinema.latitude, longitude: cinema.longitude)
                    )
                    .tint(.yellow)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .onAppear {
                centrerSurPositionActive()
            }
            .onChange(of: localisation.positionActive.latitude) { _, _ in
                centrerSurPositionActive()
            }
            .onChange(of: localisation.positionActive.longitude) { _, _ in
                centrerSurPositionActive()
            }
            .onChange(of: distanceKm) { _, _ in
                centrerSurPositionActive()
            }

            if afficheBarreRecherche {
                VStack(spacing: 10) {
                    barreRechercheVille
                    listeSuggestions
                    barreActionsRapides
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
            }
        }
    }

    // Champ texte pour chercher une ville ou un lieu
    private var barreRechercheVille: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.75))

            TextField(
                "",
                text: $ville,
                prompt: Text("Saisir une ville ou un lieu...")
                    .foregroundStyle(.white.opacity(0.6))
            )
            .foregroundStyle(.white)
            .submitLabel(.search)
            .onChange(of: ville) { _, nouvelleValeur in
                localisation.mettreAJourSuggestions(texte: nouvelleValeur)
            }
            .onSubmit {
                validerRechercheVille()
            }

            if localisation.estEnCoursDeRecherche {
                ProgressView()
                    .tint(.yellow)
            } else if !ville.isEmpty {
                Button {
                    ville = ""
                    localisation.mettreAJourSuggestions(texte: "")
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.75))
                }
                .buttonStyle(.plain)
            }

            Button("OK") {
                validerRechercheVille()
            }
            .font(.subheadline.bold())
            .foregroundStyle(.yellow)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color(.fondEcran).opacity(0.92))
        .clipShape(Capsule())
    }

    // Propositions de villes pendant la frappe : sélectionne et ferme la carte
    @ViewBuilder
    private var listeSuggestions: some View {
        if !localisation.suggestionsVilles.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(localisation.suggestionsVilles.prefix(5), id: \.self) { suggestion in
                    Button {
                        ville = suggestion.title
                        autourDeMaPosition = true
                        localisation.rechercherVille(suggestion.title, completion: suggestion) {
                            closeMap?()
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(suggestion.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            if !suggestion.subtitle.isEmpty {
                                Text(suggestion.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)

                    Divider()
                        .overlay(.white.opacity(0.15))
                }
            }
            .background(Color(.fondEcran).opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // Boutons pour revenir sur sa position ou réinitialiser le filtre de distance
    private var barreActionsRapides: some View {
        HStack {
            Button {
                ville = ""
                localisation.mettreAJourSuggestions(texte: "")
                autourDeMaPosition = true
                localisation.demanderPositionActuelle()
                centrerSurPositionActive()
            } label: {
                Label("Ma position", systemImage: "location.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.fondEcran).opacity(0.9))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            // Désactive le filtre de position et ferme la carte pour revoir tous les films
            Button {
                ville = ""
                localisation.mettreAJourSuggestions(texte: "")
                autourDeMaPosition = false
                closeMap?()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .font(.caption.bold())
                    .foregroundStyle(.yellow)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color(.fondEcran).opacity(0.9))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    // Lance la recherche et ferme la carte une fois la position mise à jour
    private func validerRechercheVille() {
        let propre = ville.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !propre.isEmpty else { return }
        autourDeMaPosition = true
        localisation.rechercherVille(propre) {
            closeMap?()
        }
    }

    // Centre la carte et adapte le zoom selon la distance en km
    private func centrerSurPositionActive() {
        let degres = max(Double(distanceKm) / 55.0, 0.08)
        let region = MKCoordinateRegion(
            center: localisation.positionActive,
            span: MKCoordinateSpan(latitudeDelta: degres, longitudeDelta: degres)
        )
        withAnimation(.easeInOut(duration: 0.35)) {
            cameraPosition = .region(region)
        }
    }
}
