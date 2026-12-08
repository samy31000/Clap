//
//  CreateProfilViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class CreationProfilViewModel {

    // MARK: - Informations personnelles

    var nom: String = ""
    var prenom: String = ""
    var email: String = ""
    var ville: String = ""
    var communeSelectionnee: Commune? = nil

    // MARK: - Informations du profil

    var role: RoleProfil = .utilisateur
//    var biographie: String = ""
    var biographie: String = "" {

        didSet {

            if biographie.count > Self.limiteBiographie {

                biographie = String(
                    biographie.prefix(Self.limiteBiographie)
                )
            }
        }
    }

    static let limiteBiographie: Int = 500

    var nombreCaracteresBiographie: Int {

        biographie.count
    }
    var siteOuReseau: String = ""
    var photo: String = "avatar"

    // MARK: - Authentification

    var motDePasse: String = ""
    var confirmationMotDePasse: String = ""

    // MARK: - Gestion des erreurs

    private(set) var messageErreur: String = ""

    // MARK: - Validation du formulaire

    var emailValide: Bool {

        email.range(
            of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#,
            options: .regularExpression
        ) != nil
    }

    var motsDePasseIdentiques: Bool {

        motDePasse == confirmationMotDePasse
    }
    
    // MARK: - Politique de sécurité

    static let longueurMinimaleMotDePasse: Int = 14

    var motDePasseValide: Bool {

        motDePasse.count >= Self.longueurMinimaleMotDePasse
    }
//
//    var motDePasseValide: Bool {
//
//        motDePasse.count >= 14
//    }

    var formulaireValide: Bool {

        !nom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !prenom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        communeSelectionnee != nil &&
        communeSelectionnee?.nom == ville &&
        emailValide &&
        motDePasseValide &&
        motsDePasseIdentiques
    }
    // MARK: - Vérification du profil

    func verifierDisponibiliteEmail(
        repository: ProfilRepository
    ) -> Bool {

        messageErreur = ""
        
        guard !AdministrateurService.estEmailAdministrateur(email) else {

            messageErreur = "Cette adresse email est réservée."

            return false
        }
        
        guard formulaireValide else {

            messageErreur = "Le formulaire est incomplet ou incorrect."
            return false
        }

        do {

            if try repository.rechercherProfil(email: email) != nil {

                messageErreur = "Un profil existe déjà avec cette adresse email."
                return false
            }

            return true

        } catch {

            messageErreur = "Erreur d'accès aux données."
            return false
        }
    }
    
    // MARK: - Préparation du profil

    private func preparerProfil(
        dateAcceptation: Date,
        versionCGU: String
    ) -> Profil {

        Profil(
            nom: nom.trimmingCharacters(in: .whitespacesAndNewlines),
            prenom: prenom.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased(),
            role: role,
            ville: ville.trimmingCharacters(in: .whitespacesAndNewlines),
            biographie: biographie,
            siteOuReseau: siteOuReseau.isEmpty ? nil : siteOuReseau,
            photo: photo,
            dateAcceptationCGU: dateAcceptation,
            versionCGUAcceptee: versionCGU,
            fournisseur: "local"
        )
    }

    // MARK: - Création du profil

    func creerProfil(
        repository: ProfilRepository,
        photoData: Data? = nil
    ) -> Bool {

        guard verifierDisponibiliteEmail(
            repository: repository
        ) else {
            return false
        }

        let emailNormalise = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        var photoEnregistree: String?
        var authentificationEnregistree = false

        do {

            // 1. Dérivation cryptographique du mot de passe

            let donneesAuthentification = try PasswordService
                .preparerMotDePasse(motDePasse)

            // 2. Enregistrement dans le Keychain

            try KeychainService.enregistrer(
                donnees: donneesAuthentification,
                email: emailNormalise
            )

            authentificationEnregistree = true

            // 3. Enregistrement de la photo

            if let photoData {

                photoEnregistree = try PhotoProfilService
                    .enregistrerPhoto(donnees: photoData)

                photo = photoEnregistree ?? "avatar"

            } else {

                photo = "avatar"
            }

            // 4. Préparation du profil

            let profil = preparerProfil(
                dateAcceptation: Date(),
                versionCGU: ConditionsViewModel.versionActuelle
            )

            // 5. Enregistrement dans SwiftData

            try repository.ajouterProfil(profil)

            // 6. Réinitialisation des mots de passe

            motDePasse = ""
            confirmationMotDePasse = ""

            return true

        } catch {

            // Compensation : suppression de la photo

            if let photoEnregistree {

                try? PhotoProfilService.supprimerPhoto(
                    nomFichier: photoEnregistree
                )
            }

            // Compensation : suppression du Keychain

            if authentificationEnregistree {

                try? KeychainService.supprimer(
                    email: emailNormalise
                )
            }

            photo = "avatar"

            messageErreur = "Impossible d'enregistrer le profil."

            return false
        }
    }
}

