//
//  Communes.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation

struct Commune: Codable, Identifiable, Hashable {

    // MARK: - Identification

    let nom: String
    let code: String
    let codesPostaux: [String]
    let codeDepartement: String

    // MARK: - Géolocalisation

    let centre: CentreGeographique

    // MARK: - Propriétés calculées

    var id: String {
        code
    }

    var codeINSEE: String {
        code
    }

    var latitude: Double? {
        centre.latitude
    }

    var longitude: Double? {
        centre.longitude
    }

    var codesPostauxAffiches: String {

        codesPostaux.isEmpty
            ? "Code postal indisponible"
            : codesPostaux.joined(separator: " / ")
    }
}

// MARK: - Structure géographique GeoJSON

struct CentreGeographique: Codable, Hashable {

    let type: String
    let coordinates: [Double]

    var longitude: Double? {

        coordinates.first
    }

    var latitude: Double? {

        guard coordinates.count >= 2 else {
            return nil
        }

        return coordinates[1]
    }
}
