//
//  PhotoProfilService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 07/12/2026.
//

import Foundation
import UIKit

struct PhotoProfilService {

    // MARK: - Gestion des erreurs

    enum ErreurPhoto: Error {

        case imageInvalide
        case conversionImpossible
    }

    // MARK: - Répertoire de stockage

    private static func repertoirePhotos() throws -> URL {

        let repertoire = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        .appendingPathComponent(
            "PhotosProfils",
            isDirectory: true
        )

        try FileManager.default.createDirectory(
            at: repertoire,
            withIntermediateDirectories: true
        )

        return repertoire
    }

    // MARK: - Enregistrement

    static func enregistrerPhoto(
        donnees: Data
    ) throws -> String {

        guard let image = UIImage(data: donnees) else {

            throw ErreurPhoto.imageInvalide
        }

        guard let donneesJPEG = image.jpegData(
            compressionQuality: 0.8
        ) else {

            throw ErreurPhoto.conversionImpossible
        }

        let nomFichier = UUID().uuidString + ".jpg"

        let url = try repertoirePhotos()
            .appendingPathComponent(nomFichier)

        try donneesJPEG.write(
            to: url,
            options: .atomic
        )

        return nomFichier
    }

    // MARK: - Lecture

    static func chargerPhoto(
        nomFichier: String
    ) -> UIImage? {

        if nomFichier == "avatar" {

            return UIImage(named: "avatar")
        }

        guard let repertoire = try? repertoirePhotos() else {

            return nil
        }

        let url = repertoire
            .appendingPathComponent(nomFichier)

        return UIImage(contentsOfFile: url.path)
    }

    // MARK: - Suppression

    static func supprimerPhoto(
        nomFichier: String
    ) throws {

        guard nomFichier != "avatar" else { return }

        let url = try repertoirePhotos()
            .appendingPathComponent(nomFichier)

        if FileManager.default.fileExists(atPath: url.path) {

            try FileManager.default.removeItem(at: url)
        }
    }
}
