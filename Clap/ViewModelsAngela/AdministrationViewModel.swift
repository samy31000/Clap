//
//  AdministrationViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class AdministrationViewModel {

    // MARK: - Propriétés

    private(set) var habilitations: [HabilitationProfessionnelle] = []

    private(set) var messageErreur: String = ""

    // MARK: - Demandes en attente

    var demandesEnAttente: [HabilitationProfessionnelle] {

        habilitations.filter {
            $0.statut == .enAttente
        }
    }

    // MARK: - Habilitations validées

    var habilitationsValidees: [HabilitationProfessionnelle] {

        habilitations.filter {
            $0.statut == .validee
        }
    }

    // MARK: - Habilitations refusées ou révoquées

    var habilitationsInactives: [HabilitationProfessionnelle] {

        habilitations.filter {
            $0.statut == .refusee ||
            $0.statut == .revoquee
        }
    }

    // MARK: - Chargement des habilitations

    func chargerHabilitations(administrateur: Profil) {

        messageErreur = ""
        habilitations = []

        guard AdministrateurService.estAdministrateur(
            profil: administrateur
        ) else {

            messageErreur = "Accès administrateur interdit."
            return
        }

        do {

            let repository = try HabilitationContainer.shared
                .creerRepository()

            habilitations = try repository
                .recupererHabilitations()

        } catch {

            messageErreur = "Impossible de charger les habilitations."
        }
    }

    // MARK: - Traitement d'une habilitation

    func traiterHabilitation(
        habilitation: HabilitationProfessionnelle,
        decision: StatutHabilitation,
        administrateur: Profil,
        motif: String? = nil,
        profilRepository: ProfilRepository
    ) {

        messageErreur = ""

        do {

            let repository = try HabilitationContainer.shared
                .creerRepository()

            try HabilitationService.traiterHabilitation(
                emailProfil: habilitation.emailProfil,
                decision: decision,
                administrateur: administrateur,
                motif: motif,
                repository: repository,
                profilRepository: profilRepository
            )

            chargerHabilitations(
                administrateur: administrateur
            )

        } catch {

            messageErreur = "Impossible de traiter cette habilitation."
        }
    }
}
