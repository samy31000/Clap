//
//  AfficheFilmService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//


import Foundation
import UIKit

@MainActor
struct AfficheFilmService {

    // MARK: - Configuration

    private static let dossierAffiches = "AffichesFilms"

    // MARK: - Gestion des erreurs

    enum ErreurAffiche: Error {

        case imageInvalide
        case referenceInvalide
        case urlInvalide
    }

    // MARK: - Répertoire de stockage

    private static func obtenirDossier() throws -> URL {

        let dossier = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        .appendingPathComponent(
            dossierAffiches,
            isDirectory: true
        )

        try FileManager.default.createDirectory(
            at: dossier,
            withIntermediateDirectories: true
        )

        return dossier
    }

    // MARK: - Validation d'une URL distante

    static func validerURL(_ adresse: String) throws -> String {

        let adresseNormalisee = adresse.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard let url = URL(string: adresseNormalisee),
              url.scheme?.lowercased() == "https",
              let host = url.host,
              !host.isEmpty else {

            throw ErreurAffiche.urlInvalide
        }

        return url.absoluteString
    }

    // MARK: - Enregistrement d'une affiche locale

    static func enregistrerAffiche(
        donnees: Data
    ) throws -> String {

        guard let image = UIImage(data: donnees),
              let donneesJPEG = image.jpegData(
                compressionQuality: 0.85
              ) else {

            throw ErreurAffiche.imageInvalide
        }

        let nomFichier = UUID().uuidString + ".jpg"

        let destination = try obtenirDossier()
            .appendingPathComponent(nomFichier)

        try donneesJPEG.write(
            to: destination,
            options: .atomic
        )

        return nomFichier
    }

    // MARK: - Résolution d'une référence locale

    private static func obtenirURLLocale(
        reference: String
    ) throws -> URL {

        guard reference.hasSuffix(".jpg"),
              UUID(
                uuidString: String(reference.dropLast(4))
              ) != nil else {

            throw ErreurAffiche.referenceInvalide
        }

        return try obtenirDossier()
            .appendingPathComponent(reference)
    }

    // MARK: - Chargement d'une affiche locale

    static func chargerAffiche(
        reference: String
    ) -> UIImage? {

        guard let url = try? obtenirURLLocale(
            reference: reference
        ) else {

            return nil
        }

        return UIImage(contentsOfFile: url.path)
    }

    // MARK: - Suppression d'une affiche locale

    static func supprimerAffiche(
        reference: String
    ) throws {

        let url = try obtenirURLLocale(
            reference: reference
        )

        if FileManager.default.fileExists(
            atPath: url.path
        ) {

            try FileManager.default.removeItem(at: url)
        }
    }
}
