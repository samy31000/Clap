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
        roleDemande: RoleProfil,
        repository: HabilitationRepository
    ) throws {

        guard estRoleProfessionnel(roleDemande) else {
            throw ErreurHabilitation.roleNonProfessionnel
        }

        // Recherche d'une habilitation existante

        if let habilitation = try repository
            .rechercherHabilitation(email: profil.email) {

            // Interdiction de créer deux demandes simultanées

            guard habilitation.statut != .enAttente else {
                throw ErreurHabilitation.demandeExistante
            }

            // Interdiction de redemander un rôle déjà acquis

            guard habilitation.roleHabilite != roleDemande else {
                throw ErreurHabilitation.demandeExistante
            }

            // Conservation de l'état précédent

            let ancienRoleDemande = habilitation.roleDemande
            let ancienStatut = habilitation.statut
            let ancienneDateDemande = habilitation.dateDemande
            let ancienneDateDecision = habilitation.dateDecision
            let ancienAdministrateur = habilitation.administrateurDecision
            let ancienMotif = habilitation.motifDecision

            // Renouvellement de la demande

            habilitation.roleDemande = roleDemande
            habilitation.statut = .enAttente
            habilitation.dateDemande = Date()
            habilitation.dateDecision = nil
            habilitation.administrateurDecision = nil
            habilitation.motifDecision = nil

            do {

                try repository.sauvegarderModifications()

            } catch {

                // Restauration en cas d'échec

                habilitation.roleDemande = ancienRoleDemande
                habilitation.statut = ancienStatut
                habilitation.dateDemande = ancienneDateDemande
                habilitation.dateDecision = ancienneDateDecision
                habilitation.administrateurDecision = ancienAdministrateur
                habilitation.motifDecision = ancienMotif

                throw error
            }

        } else {

            // Première demande d'habilitation

            let habilitation = HabilitationProfessionnelle(
                emailProfil: profil.email,
                roleDemande: roleDemande
            )

            try repository.ajouterHabilitation(habilitation)
        }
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
                .rechercherHabilitation(email: profil.email),

                  let roleHabilite = habilitation.roleHabilite

            else {
                return false
            }

            return roleHabilite == profil.role &&
                   estRoleProfessionnel(roleHabilite)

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
        repository: HabilitationRepository,
        profilRepository: ProfilRepository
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
        
        // Recherche du profil concerné
        
        guard let profilConcerne = try profilRepository
            .rechercherProfil(email: emailProfil) else {
            
            throw ErreurHabilitation.profilIntrouvable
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
        let ancienRoleHabilite = habilitation.roleHabilite
        let ancienneDateHabilitation = habilitation.dateHabilitation
        let ancienRoleProfil = profilConcerne.role
        
        // Enregistrement de la décision
        
        habilitation.statut = decision
        habilitation.dateDecision = Date()
        habilitation.administrateurDecision = administrateur.email
        habilitation.motifDecision = motif
        
        // Mise à jour des droits effectifs
        
        switch decision {
            
        case .validee:
            
            habilitation.roleHabilite = habilitation.roleDemande
            habilitation.dateHabilitation = habilitation.dateDecision
            
        case .revoquee:
            
            habilitation.roleHabilite = nil
            habilitation.dateHabilitation = nil
            
        case .refusee, .annulee, .enAttente:
            
            // Conservation des droits précédemment acquis
            break
        }
        
        // Synchronisation du rôle effectif du profil
        
        profilConcerne.role = habilitation.roleHabilite
        ?? .utilisateur
        
        do {
            
            try repository.sauvegarderModifications()
            
            try profilRepository.sauvegarderModifications()
            
        } catch {
            
            // Restauration de l'habilitation
            
            habilitation.statut = ancienStatut
            habilitation.dateDecision = ancienneDate
            habilitation.administrateurDecision = ancienAdministrateur
            habilitation.motifDecision = ancienMotif
            habilitation.roleHabilite = ancienRoleHabilite
            habilitation.dateHabilitation = ancienneDateHabilitation
            
            // Restauration du rôle du profil
            
            profilConcerne.role = ancienRoleProfil
            
            // Persistance des valeurs restaurées
            
            do {
                
                try repository.sauvegarderModifications()
                
                try profilRepository.sauvegarderModifications()
                
            } catch {
                
                throw ErreurHabilitation.echecRestauration
            }
            
            throw error
        }
    }
    // MARK: - Erreurs métier

    enum ErreurHabilitation: Error {

        case roleNonProfessionnel
        case demandeExistante
        case accesInterdit
        case autoValidationInterdite
        case habilitationIntrouvable
        case transitionInterdite
        case profilIntrouvable
        case echecRestauration
    }

    
}
