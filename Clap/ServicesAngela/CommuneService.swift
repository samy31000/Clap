//
//  CommuneService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation

struct CommuneService {

    // MARK: - Gestion des erreurs

    enum ErreurCommune: Error {

        case fichierIntrouvable
        case referentielVide
    }

    // MARK: - Index de recherche

    private struct CommuneIndexee {

        let commune: Commune
        let nomNormalise: String
    }

    // MARK: - Cache du référentiel

    private static let referentiel: Result<[CommuneIndexee], Error> = {

        Result {
            try chargerReferentiel()
        }
    }()

    // MARK: - Chargement du fichier JSON

    private static func chargerReferentiel() throws -> [CommuneIndexee] {

        guard let url = Bundle.main.url(
            forResource: "communes_france",
            withExtension: "json"
        ) else {
            throw ErreurCommune.fichierIntrouvable
        }

        let donnees = try Data(contentsOf: url)

        let communes = try JSONDecoder().decode(
            [Commune].self,
            from: donnees
        )

        guard !communes.isEmpty else {
            throw ErreurCommune.referentielVide
        }

        return communes.map { commune in

            CommuneIndexee(
                commune: commune,
                nomNormalise: normaliser(commune.nom)
            )
        }
        .sorted {
            $0.nomNormalise < $1.nomNormalise
        }
    }

    // MARK: - Normalisation des recherches

    private static func normaliser(_ texte: String) -> String {

        texte
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(
                options: [.diacriticInsensitive, .caseInsensitive],
                locale: Locale(identifier: "fr_FR")
            )
            .lowercased()
    }

    // MARK: - Recherche de communes

    static func rechercherCommunes(
        saisie: String,
        limite: Int = 10
    ) throws -> [Commune] {

        let recherche = normaliser(saisie)

        guard recherche.count >= 2,
              limite > 0 else {
            return []
        }

        let communes = try referentiel.get()

        return Array(
            communes.lazy
                .filter {
                    $0.nomNormalise.hasPrefix(recherche)
                }
                .prefix(limite)
                .map {
                    $0.commune
                }
        )
    }

    // MARK: - Recherche par code INSEE

    static func rechercherCommune(
        codeINSEE: String
    ) throws -> Commune? {

        try referentiel.get()
            .first {
                $0.commune.codeINSEE == codeINSEE
            }?
            .commune
    }

    // MARK: - Informations sur le référentiel

    static func nombreCommunes() throws -> Int {

        try referentiel.get().count
    }
}
