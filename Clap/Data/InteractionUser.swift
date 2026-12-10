//
//  InteractionUser.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
import Foundation
import SwiftData

// MARK: - Types d'interactions

enum TypeInteraction: String, Codable, CaseIterable {

    case likeFilm
    case favoriFilm
    case favoriCinema
}

// MARK: - Modèle persistant

@Model
final class InteractionUser {

    @Attribute(.unique)
    var id: UUID

    var emailUtilisateur: String

    var typeInteraction: TypeInteraction

    var referenceCible: String

    var dateInteraction: Date

    // MARK: - Initialisation

    init(
        emailUtilisateur: String,
        typeInteraction: TypeInteraction,
        referenceCible: String
    ) {

        self.id = UUID()

        self.emailUtilisateur = emailUtilisateur
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .lowercased()

        self.typeInteraction = typeInteraction

        self.referenceCible = referenceCible

        self.dateInteraction = Date()
    }
}
