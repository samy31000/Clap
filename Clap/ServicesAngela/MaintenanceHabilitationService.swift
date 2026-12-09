//
//  MaintenanceHabilitationService.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//
//
//  MaintenanceHabilitationService.swift
//  Clap
//

#if DEBUG

import Foundation

@MainActor
struct MaintenanceHabilitationService {

    // MARK: - Audit de cohérence des habilitations

    static func auditer(
        profilRepository: ProfilRepository,
        habilitationRepository: HabilitationRepository
    ) throws {

        let habilitations = try habilitationRepository
            .recupererHabilitations()

        var nombreCoherents = 0
        var nombreIncoherents = 0

        print("\n========== CLAP - AUDIT RBAC ==========")

        for habilitation in habilitations {

            print("\nCompte : \(habilitation.emailProfil)")
            print("Statut : \(habilitation.statut.rawValue)")
            print("Rôle demandé : \(habilitation.roleDemande.rawValue)")
            print("Rôle habilité : \(habilitation.roleHabilite?.rawValue ?? "Aucun")")

            guard let profil = try profilRepository
                .rechercherProfil(email: habilitation.emailProfil)
            else {

                print("ANOMALIE : Profil introuvable")

                nombreIncoherents += 1
                continue
            }

            print("Rôle effectif : \(profil.role.rawValue)")

            let roleAttendu = habilitation.roleHabilite
                ?? .utilisateur

            print("Rôle attendu : \(roleAttendu.rawValue)")

            let publicationAutorisee =
                HabilitationService.peutPublierFilm(
                    profil: profil,
                    repository: habilitationRepository
                )

            print("Publication autorisée : \(publicationAutorisee)")

            if profil.role == roleAttendu &&
                habilitation.statut == .validee &&
                habilitation.roleHabilite == habilitation.roleDemande {

                print("ÉTAT : COHÉRENT")

                nombreCoherents += 1

            } else {

                print("ÉTAT : À VÉRIFIER")

                nombreIncoherents += 1
            }

            print("----------------------------------------")
        }

        print("\n========== BILAN ==========")
        print("Habilitations : \(habilitations.count)")
        print("Comptes cohérents : \(nombreCoherents)")
        print("Comptes à vérifier : \(nombreIncoherents)")
        print("===========================\n")
    }
    
    // MARK: - Réparation ciblée des profils

    static func reparerProfils(
        profilRepository: ProfilRepository,
        habilitationRepository: HabilitationRepository,
        simulation: Bool = true
    ) throws {

        // Compte à préserver impérativement

        let compteProtege = "brad.pitt@gmail.com"

        // Liste des comptes autorisés à être corrigés

        let comptesACorriger: Set<String> = [
            "quentin.tarentino@gmail.com",
            "fred.testod@gmail.com",
            "jean.puriole@gmail.com",
            "jean.vidal@gmail.com"
        ]

        let habilitations = try habilitationRepository
            .recupererHabilitations()

        var corrections: [
            (profil: Profil,
             ancienRole: RoleProfil,
             nouveauRole: RoleProfil)
        ] = []

        print("\n========== CLAP - REPARATION RBAC ==========")

        print("Mode : \(simulation ? "SIMULATION" : "REPARATION")")

        for habilitation in habilitations {

            let email = habilitation.emailProfil

            // Protection explicite du compte fonctionnel

            guard email != compteProtege else {

                print("\nCOMPTE PROTEGE : \(email)")
                continue
            }

            // Limitation aux comptes identifiés par l'audit

            guard comptesACorriger.contains(email) else {
                continue
            }

            // Vérification de la décision administrative

            guard habilitation.statut == .validee,
                  let roleHabilite = habilitation.roleHabilite,
                  roleHabilite == habilitation.roleDemande,
                  HabilitationService.estRoleProfessionnel(
                    roleHabilite
                  )
            else {

                throw ErreurMaintenance.habilitationIncoherente
            }

            // Recherche du profil concerné

            guard let profil = try profilRepository
                .rechercherProfil(email: email)
            else {

                throw ErreurMaintenance.profilIntrouvable
            }

            // Aucune modification si le profil est cohérent

            guard profil.role != roleHabilite else {

                print("\nDEJA COHERENT : \(email)")
                continue
            }

            print("\nCompte : \(email)")
            print("Ancien rôle : \(profil.role.rawValue)")
            print("Nouveau rôle : \(roleHabilite.rawValue)")

            corrections.append((
                profil: profil,
                ancienRole: profil.role,
                nouveauRole: roleHabilite
            ))
        }

        // Mode simulation : aucune écriture

        if simulation {

            print("\nCorrections proposées : \(corrections.count)")
            print("Aucune donnée modifiée.")
            print("========== FIN SIMULATION ==========\n")

            return
        }

        guard !corrections.isEmpty else {

            print("Aucune correction nécessaire.")
            return
        }

        // Application des corrections

        for correction in corrections {

            correction.profil.role = correction.nouveauRole
        }

        do {

            try profilRepository.sauvegarderModifications()

            print("\nProfils corrigés : \(corrections.count)")

        } catch {

            // Restauration des anciennes valeurs

            for correction in corrections {

                correction.profil.role = correction.ancienRole
            }

            throw error
        }

        print("========== FIN REPARATION ==========\n")
    }

    // MARK: - Erreurs de maintenance

    enum ErreurMaintenance: Error {

        case habilitationIncoherente
        case profilIntrouvable
        case ErreurMaintenance
    }
}

#endif
