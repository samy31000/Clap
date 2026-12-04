//
//  ConditionsViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
class ConditionsViewModel {

    // MARK: - Configuration

    static let versionActuelle = "1.0"

    private let nomDocument = "CLAP"
    private let extensionDocument = "md"

    // MARK: - Propriétés observables

    private(set) var contenuDocument = ""
    private(set) var messageErreur = ""

    var acceptationCGU = false
    var lectureConfidentialite = false

    // MARK: - Propriétés calculées

    var peutValider: Bool {

        !contenuDocument.isEmpty &&
        messageErreur.isEmpty &&
        acceptationCGU &&
        lectureConfidentialite
    }

    // MARK: - Chargement du document

    func chargerDocument() {

        contenuDocument = ""
        messageErreur = ""

        guard let url = Bundle.main.url(
            forResource: nomDocument,
            withExtension: extensionDocument
        ) else {

            messageErreur = "Document juridique introuvable."
            return
        }

        do {

            contenuDocument = try String(
                contentsOf: url,
                encoding: .utf8
            )

            if contenuDocument.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty {

                contenuDocument = ""
                messageErreur = "Le document juridique est vide."
            }

        } catch {

            messageErreur = error.localizedDescription
        }
    }

    // MARK: - Réinitialisation

    func reinitialiserAcceptation() {

        acceptationCGU = false
        lectureConfidentialite = false
    }
}
