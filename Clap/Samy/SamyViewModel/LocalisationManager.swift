import Foundation
import CoreLocation
import MapKit
import Observation

@Observable
final class LocalisationManager: NSObject, CLLocationManagerDelegate, MKLocalSearchCompleterDelegate {
    private let locationManager = CLLocationManager()
    private let completer = MKLocalSearchCompleter()

    // Toulouse par défaut avant la première localisation ou recherche
    var positionActive = CLLocationCoordinate2D(latitude: 43.6047, longitude: 1.4442)
    var nomLieuActif = "Autour de ma position"
    var autourDeMaPosition = false
    var distance = 10
    var suggestionsVilles: [MKLocalSearchCompletion] = []
    var estEnCoursDeRecherche = false

    override init() {
        super.init()
        locationManager.delegate = self; locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        completer.delegate = self; completer.resultTypes = .address
    }

    // Demande l'autorisation GPS et lance une récupération de position
    func demanderPositionActuelle() {
        nomLieuActif = "Autour de ma position"
        locationManager.requestWhenInUseAuthorization(); locationManager.requestLocation()
    }

    // Lance l'autocomplétion ou vide les suggestions si le champ est vide
    func mettreAJourSuggestions(texte: String) {
        let propre = texte.trimmingCharacters(in: .whitespacesAndNewlines)
        if propre.isEmpty { suggestionsVilles = [] } else { completer.queryFragment = propre }
    }

    // Cherche la ville ou la suggestion choisie, met à jour la position puis exécute onTermine
    func rechercherVille(_ texte: String, completion: MKLocalSearchCompletion? = nil, onTermine: (() -> Void)? = nil) {
        let recherche = texte.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !recherche.isEmpty else { return }

        estEnCoursDeRecherche = true; suggestionsVilles = []

        Task { @MainActor in
            defer { estEnCoursDeRecherche = false; onTermine?() }

            let request = completion.map(MKLocalSearch.Request.init(completion:)) ?? {
                let req = MKLocalSearch.Request(); req.naturalLanguageQuery = recherche; req.resultTypes = .address; return req
            }()

            if let item = try? await MKLocalSearch(request: request).start().mapItems.first {
                positionActive = item.location.coordinate
                nomLieuActif = item.addressRepresentations?.cityName ?? item.name ?? recherche
                autourDeMaPosition = true
            }
        }
    }

    // Calcule la distance en km entre la position active et un cinéma
    func distanceKm(vers cinema: Cinema) -> Double {
        CLLocation(latitude: positionActive.latitude, longitude: positionActive.longitude)
            .distance(from: CLLocation(latitude: cinema.latitude, longitude: cinema.longitude)) / 1000.0
    }

    // Récupère le nom de ville à partir d'une coordonnée GPS
    private func mettreAJourNomLieu(depuis location: CLLocation) {
        Task { @MainActor in
            if let request = MKReverseGeocodingRequest(location: location),
               let item = try? await request.mapItems.first {
                nomLieuActif = item.addressRepresentations?.cityName ?? item.name ?? nomLieuActif
            }
        }
    }

    // Délégués autocomplétion et GPS
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) { suggestionsVilles = completer.results }
    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) { suggestionsVilles = [] }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        positionActive = location.coordinate; mettreAJourNomLieu(depuis: location)
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
