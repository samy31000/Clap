//
//  HabilitationService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import Foundation

@MainActor
struct HabilitationService {

    // MARK: - Identification des rôles professionnels

    static func estRoleProfessionnel(
        _ role: RoleProfil
    ) -> Bool {

        switch role {

        case .realisateur, .producteur:
            return true

        case .utilisateur:
            return false
        }
    }

    // MARK: - Demande d'habilitation

    static func demanderHabilitation(
        profil: Profil,
        repository: HabilitationRepository
    ) throws {

        guard estRoleProfessionnel(profil.role) else {
            throw ErreurHabilitation.roleNonProfessionnel
        }

        guard try repository.rechercherHabilitation(
            email: profil.email
        ) == nil else {
            throw ErreurHabilitation.demandeExistante
        }

        let habilitation = HabilitationProfessionnelle(
            emailProfil: profil.email,
            roleDemande: profil.role
        )

        try repository.ajouterHabilitation(habilitation)
    }

    // MARK: - Autorisation de publication

    static func peutPublierFilm(
        profil: Profil,
        repository: HabilitationRepository
    ) -> Bool {

        guard estRoleProfessionnel(profil.role) else {
            return false
        }

        do {

            guard let habilitation = try repository
                .rechercherHabilitation(email: profil.email) else {
                return false
            }

            return habilitation.statut == .validee &&
                   habilitation.roleDemande == profil.role

        } catch {

            return false
        }
    }
    
    // MARK: - Décision administrative

    static func traiterHabilitation(
        emailProfil: String,
        decision: StatutHabilitation,
        administrateur: Profil,
        motif: String? = nil,
        repository: HabilitationRepository
    ) throws {

        // Contrôle des privilèges administratifs

        guard AdministrateurService.estAdministrateur(
            profil: administrateur
        ) else {
            throw ErreurHabilitation.accesInterdit
        }

        // Interdiction de valider sa propre habilitation

        guard administrateur.email.lowercased() !=
              emailProfil.trimmingCharacters(
                  in: .whitespacesAndNewlines
              ).lowercased() else {

            throw ErreurHabilitation.autoValidationInterdite
        }

        // Recherche de l'habilitation

        guard let habilitation = try repository
            .rechercherHabilitation(email: emailProfil) else {

            throw ErreurHabilitation.habilitationIntrouvable
        }

        // Contrôle des transitions autorisées

        switch (habilitation.statut, decision) {

        case (.enAttente, .validee),
             (.enAttente, .refusee),
             (.validee, .revoquee):

            break

        default:

            throw ErreurHabilitation.transitionInterdite
        }

        // Conservation de l'état précédent

        let ancienStatut = habilitation.statut
        let ancienneDate = habilitation.dateDecision
        let ancienAdministrateur = habilitation.administrateurDecision
        let ancienMotif = habilitation.motifDecision

        // Enregistrement de la décision

        habilitation.statut = decision
        habilitation.dateDecision = Date()
        habilitation.administrateurDecision = administrateur.email
        habilitation.motifDecision = motif

        do {

            try repository.sauvegarderModifications()

        } catch {

            // Restauration en cas d'échec

            habilitation.statut = ancienStatut
            habilitation.dateDecision = ancienneDate
            habilitation.administrateurDecision = ancienAdministrateur
            habilitation.motifDecision = ancienMotif

            throw error
        }
    }

    // MARK: - Erreurs métier

    // MARK: - Erreurs métier

    enum ErreurHabilitation: Error {

        case roleNonProfessionnel
        case demandeExistante
        case accesInterdit
        case autoValidationInterdite
        case habilitationIntrouvable
        case transitionInterdite
    }

    
}
