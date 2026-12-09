//
//  HabilitationProfessionnelle.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//
import Foundation
import SwiftData

// MARK: - Statut de l'habilitation

enum StatutHabilitation: String, Codable, CaseIterable {

    case enAttente = "En attente"
    case validee = "Validée"
    case refusee = "Refusée"
    case revoquee = "Révoquée"
    case annulee = "Annulée"
}

// MARK: - Habilitation professionnelle

@Model
final class HabilitationProfessionnelle {

    @Attribute(.unique)
    var emailProfil: String

    var roleDemande: RoleProfil

    var statut: StatutHabilitation

    var dateDemande: Date

    var dateDecision: Date?

    var administrateurDecision: String?

    var motifDecision: String?
    
    // MARK: - Habilitation effective

    var roleHabilite: RoleProfil? = nil

    var dateHabilitation: Date? = nil

    // MARK: - Initialisation

    init(emailProfil: String, roleDemande: RoleProfil) {

        self.emailProfil = emailProfil
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        self.roleDemande = roleDemande
        self.statut = .enAttente
        self.dateDemande = Date()
    }
}
