import Foundation
import CoreLocation
import MapKit
import Observation

// Gère la position GPS, les suggestions/recherche de ville et le calcul de distance aux cinémas
@Observable
final class LocalisationManager: NSObject, CLLocationManagerDelegate, MKLocalSearchCompleterDelegate {
    private let locationManager = CLLocationManager()
    private let completer = MKLocalSearchCompleter()

    // Toulouse par défaut tant qu'on n'a pas d'autre position ou ville
    var positionActive = CLLocationCoordinate2D(latitude: 43.6047, longitude: 1.4442)
    var nomLieuActif = "Autour de ma position"
    var autourDeMaPosition = false
    var distance = 10
    var suggestionsVilles: [MKLocalSearchCompletion] = []
    var estEnCoursDeRecherche = false

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters

        completer.delegate = self
        completer.resultTypes = .address
    }

    // Demande l'autorisation si besoin et récupère la position actuelle
    func demanderPositionActuelle() {
        nomLieuActif = "Autour de ma position"
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }

    // Met à jour les suggestions de villes pendant la saisie
    func mettreAJourSuggestions(texte: String) {
        let propre = texte.trimmingCharacters(in: .whitespacesAndNewlines)
        if propre.isEmpty {
            suggestionsVilles = []
            return
        }
        completer.queryFragment = propre
    }

    // Cherche une ville saisie ou une suggestion choisie, met à jour le lieu et exécute onTermine
    func rechercherVille(
        _ texte: String,
        completion: MKLocalSearchCompletion? = nil,
        onTermine: (() -> Void)? = nil
    ) {
        let recherche = texte.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !recherche.isEmpty else { return }

        estEnCoursDeRecherche = true
        suggestionsVilles = []

        Task { @MainActor in
            defer {
                estEnCoursDeRecherche = false
                onTermine?()
            }

            let request: MKLocalSearch.Request
            if let completion {
                request = MKLocalSearch.Request(completion: completion)
            } else {
                request = MKLocalSearch.Request()
                request.naturalLanguageQuery = recherche
                request.resultTypes = .address
            }

            if let item = try? await MKLocalSearch(request: request).start().mapItems.first {
                positionActive = item.location.coordinate
                nomLieuActif = item.addressRepresentations?.cityName ?? item.name ?? recherche
                autourDeMaPosition = true
            }
        }
    }

    // Calcule la distance en km entre la position active et un cinéma
    func distanceKm(vers cinema: Cinema) -> Double {
        let depart = CLLocation(latitude: positionActive.latitude, longitude: positionActive.longitude)
        let arrivee = CLLocation(latitude: cinema.latitude, longitude: cinema.longitude)
        return depart.distance(from: arrivee) / 1000.0
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        suggestionsVilles = completer.results
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        suggestionsVilles = []
    }

    // Met à jour les coordonnées et le nom de lieu quand le GPS répond
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        positionActive = location.coordinate

        Task { @MainActor in
            if let request = MKReverseGeocodingRequest(location: location),
               let item = try? await request.mapItems.first {
                nomLieuActif = item.addressRepresentations?.cityName ?? item.name ?? nomLieuActif
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
