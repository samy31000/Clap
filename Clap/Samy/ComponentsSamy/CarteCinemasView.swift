import SwiftUI
import MapKit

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
            // Carte avec position GPS et un marqueur jaune par cinéma
            Map(position: $cameraPosition) {
                UserAnnotation()
                ForEach(cinemas) { cinema in
                    Marker(cinema.nom, coordinate: CLLocationCoordinate2D(latitude: cinema.latitude, longitude: cinema.longitude))
                        .tint(.yellow)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .onAppear { centrerSurPositionActive() }
            .onChange(of: localisation.positionActive.latitude + localisation.positionActive.longitude) { _, _ in centrerSurPositionActive() }
            .onChange(of: distanceKm) { _, _ in centrerSurPositionActive() }

            if afficheBarreRecherche {
                VStack(spacing: 10) {
                    barreRechercheVille
                    listeSuggestions
                    barreActionsRapides
                }
                .padding(.horizontal, 16).padding(.top, 14)
            }
        }
    }

    // Champ de saisie pour chercher une ville ou un lieu
    private var barreRechercheVille: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.75))

            TextField("", text: $ville, prompt: Text("Saisir une ville ou un lieu...").foregroundStyle(.white.opacity(0.6)))
                .foregroundStyle(.white).submitLabel(.search)
                .onChange(of: ville) { _, texte in localisation.mettreAJourSuggestions(texte: texte) }
                .onSubmit { validerRechercheVille() }

            // Loader pendant la recherche, sinon croix pour vider le champ
            if localisation.estEnCoursDeRecherche { ProgressView().tint(.yellow) }
            else if !ville.isEmpty {
                Button(action: effacerRecherche) { Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.75)) }.buttonStyle(.plain)
            }

            Button("OK", action: validerRechercheVille).font(.subheadline.bold()).foregroundStyle(.yellow)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(Color(.fondEcran).opacity(0.92)).clipShape(Capsule())
    }

    // Max 5 suggestions / Lance la recherche puis ferme la carte
    @ViewBuilder
    private var listeSuggestions: some View {
        if !localisation.suggestionsVilles.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(localisation.suggestionsVilles.prefix(5), id: \.self) { suggestion in
                    Button {
                        ville = suggestion.title
                        autourDeMaPosition = true
                        localisation.rechercherVille(suggestion.title, completion: suggestion) { closeMap?() }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(suggestion.title).font(.subheadline.bold()).foregroundStyle(.white)
                            if !suggestion.subtitle.isEmpty { Text(suggestion.subtitle).font(.caption).foregroundStyle(.white.opacity(0.7)) }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 14).padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(.white.opacity(0.15))
                }
            }
            .background(Color(.fondEcran).opacity(0.95)).clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // Boutons: revenir sur sa position ou tout réinitialiser
    private var barreActionsRapides: some View {
        HStack {
            Button {
                effacerRecherche(); autourDeMaPosition = true; localisation.demanderPositionActuelle(); centrerSurPositionActive()
            } label: {
                Label("Ma position", systemImage: "location.fill").font(.caption.bold()).foregroundStyle(.white).capsuleAction()
            }.buttonStyle(.plain)

            Spacer()

            // Coupe le filtre de position et ferme la carte
            Button {
                effacerRecherche(); autourDeMaPosition = false; closeMap?()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise").font(.caption.bold()).foregroundStyle(.yellow).capsuleAction()
            }.buttonStyle(.plain)
        }
    }

    // Vide et réinitialise les suggestions
    private func effacerRecherche() { ville = ""; localisation.mettreAJourSuggestions(texte: "") }

    // Valide et ferme la carte une fois la ville trouvée
    private func validerRechercheVille() {
        let propre = ville.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !propre.isEmpty else { return }
        autourDeMaPosition = true
        localisation.rechercherVille(propre) { closeMap?() }
    }

    // Centre la carte et adapte le zoom selon la distance en km
    private func centrerSurPositionActive() {
        let degres = max(Double(distanceKm) / 55.0, 0.08)
        let region = MKCoordinateRegion(center: localisation.positionActive, span: MKCoordinateSpan(latitudeDelta: degres, longitudeDelta: degres))
        withAnimation(.easeInOut(duration: 0.35)) { cameraPosition = .region(region) }
    }
}

// Style partagé pour les boutons position et reset
private extension View {
    func capsuleAction() -> some View {
        padding(.horizontal, 13).padding(.vertical, 8).background(Color(.fondEcran).opacity(0.9)).clipShape(Capsule())
    }
}

#Preview {
    struct ApercuCarte: View {
        @State private var ville = ""
        @State private var autourDeMaPosition = true
        var body: some View {
            CarteCinemasView(localisation: LocalisationManager(), cinemas: cinemas, ville: $ville, autourDeMaPosition: $autourDeMaPosition)
        }
    }
    return ApercuCarte()
}
