//
//  ProfilViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//
import Foundation
import Observation

@MainActor
@Observable
final class ProfilViewModel {

    // MARK: - Profil connecté

    private let profil: Profil

    // MARK: - Informations personnelles

    var nom: String
    var prenom: String
    var ville: String
    var role: RoleProfil
    var biographie: String {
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
    var siteOuReseau: String
    var photo: String

    // MARK: - Commune sélectionnée

    var communeSelectionnee: Commune? = nil

    // MARK: - État de l'interface

    private(set) var isEditing: Bool = false
    private(set) var messageErreur: String = ""

    // MARK: - Informations non modifiables

    var email: String {
        profil.email
    }

    var dateCreation: Date {
        profil.dateCreation
    }

    var fournisseur: String {
        profil.fournisseur
    }
    
    // MARK: - Habilitations professionnelles

    private(set) var statutHabilitation: StatutHabilitation?

    private(set) var peutPublierFilm: Bool = false

    private(set) var erreurHabilitation: String = ""

    var estAdministrateur: Bool {

        AdministrateurService.estAdministrateur(profil: profil)
    }

    var estProfessionnel: Bool {

        HabilitationService.estRoleProfessionnel(profil.role)
    }
    
    // MARK: - Publications professionnelles

    private(set) var filmsPublies: [FilmPublication] = []

    private(set) var erreurPublications: String?

    var nombreFilmsPublies: Int {

        filmsPublies.count
    }
    
    

    // MARK: - Initialisation

    init(profil: Profil) {

        self.profil = profil

        self.nom = profil.nom
        self.prenom = profil.prenom
        self.ville = profil.ville
        self.role = profil.role
        self.biographie = profil.biographie
        self.siteOuReseau = profil.siteOuReseau ?? ""
        self.photo = profil.photo
    }

    // MARK: - Modification du profil

    func activerModification() {

        messageErreur = ""
        isEditing = true
    }

    func annulerModification() {

        nom = profil.nom
        prenom = profil.prenom
        ville = profil.ville
        role = profil.role
        biographie = profil.biographie
        siteOuReseau = profil.siteOuReseau ?? ""
        photo = profil.photo

        communeSelectionnee = nil
        messageErreur = ""
        isEditing = false
    }
    
    // MARK: - Validation du formulaire

    var villeValide: Bool {

        if ville == profil.ville {
            return !ville.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty
        }

        return communeSelectionnee?.nom == ville
    }

    var formulaireValide: Bool {

        !nom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !prenom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        villeValide &&
        biographie.count <= Self.limiteBiographie
    }
    
    // MARK: - Enregistrement des modifications

    func enregistrerModifications(
        repository: ProfilRepository,
        photoData: Data? = nil
    ) -> Bool {

        messageErreur = ""

        guard formulaireValide else {
            messageErreur = "Le formulaire est incomplet ou incorrect."
            return false
        }

        // Conservation des anciennes valeurs

        let ancienNom = profil.nom
        let ancienPrenom = profil.prenom
        let ancienneVille = profil.ville
        let ancienRole = profil.role
        let nouveauRoleDemande = role
        let ancienneBiographie = profil.biographie
        let ancienSiteOuReseau = profil.siteOuReseau
        let anciennePhoto = profil.photo

        var nouvellePhoto: String?

        do {

            // Enregistrement de la nouvelle photo

            if let photoData {

                nouvellePhoto = try PhotoProfilService.enregistrerPhoto(
                    donnees: photoData
                )
            }

            // Application des modifications

            profil.nom = nom.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            profil.prenom = prenom.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            profil.ville = ville
//            profil.role = role
            // Le changement de rôle professionnel nécessite
            // une validation administrative.

            if nouveauRoleDemande == .utilisateur {

                profil.role = .utilisateur

            } else {

                profil.role = ancienRole
            }
            
            
            profil.biographie = biographie

            profil.siteOuReseau = siteOuReseau.isEmpty
                ? nil
                : siteOuReseau

            if let nouvellePhoto {
                profil.photo = nouvellePhoto
            }

            // Persistance dans SwiftData

            try repository.sauvegarderModifications()
            
            // Demande de changement de rôle professionnel

            if nouveauRoleDemande != ancienRole &&
                HabilitationService.estRoleProfessionnel(
                    nouveauRoleDemande
                ) {

                let habilitationRepository = try HabilitationContainer.shared
                    .creerRepository()

                try HabilitationService.demanderHabilitation(
                    profil: profil,
                    roleDemande: nouveauRoleDemande,
                    repository: habilitationRepository
                )
            }

        } catch {

            // Restauration des anciennes valeurs

            profil.nom = ancienNom
            profil.prenom = ancienPrenom
            profil.ville = ancienneVille
            profil.role = ancienRole
            profil.biographie = ancienneBiographie
            profil.siteOuReseau = ancienSiteOuReseau
            profil.photo = anciennePhoto

            // Suppression de la nouvelle photo en cas d'échec

            if let nouvellePhoto {

                try? PhotoProfilService.supprimerPhoto(
                    nomFichier: nouvellePhoto
                )
            }

            messageErreur = "Impossible d'enregistrer les modifications."

            return false
        }

        // Suppression de l'ancienne photo après sauvegarde réussie

        if let nouvellePhoto,
           nouvellePhoto != anciennePhoto,
           anciennePhoto != "avatar" {

            do {

                try PhotoProfilService.supprimerPhoto(
                    nomFichier: anciennePhoto
                )

            } catch {

                print("Impossible de supprimer l'ancienne photo.")
            }
        }

        // Synchronisation du ViewModel

        nom = profil.nom
        prenom = profil.prenom
        photo = profil.photo
        role = profil.role

        isEditing = false

        return true
    }
    
    // MARK: - Chargement des habilitations

    func chargerHabilitation() {

        statutHabilitation = nil
        peutPublierFilm = false
        erreurHabilitation = ""

        guard estProfessionnel else {
            return
        }

        do {

            let repository = try HabilitationContainer.shared
                .creerRepository()

            let habilitation = try repository
                .rechercherHabilitation(email: profil.email)

//            if habilitation?.roleDemande == profil.role {

                statutHabilitation = habilitation?.statut
//            }

            peutPublierFilm = HabilitationService.peutPublierFilm(
                profil: profil,
                repository: repository
            )

        } catch {

            erreurHabilitation = "Impossible de charger les habilitations."
        }
    }
    
    // MARK: - Demande d'habilitation professionnelle

    func demanderHabilitation() {

        erreurHabilitation = ""

        do {

            let repository = try HabilitationContainer.shared
                .creerRepository()

            try HabilitationService.demanderHabilitation(
                profil: profil,
                roleDemande: role,
                repository: repository
            )

            chargerHabilitation()

        } catch {

            erreurHabilitation = "Impossible d'enregistrer la demande d'habilitation."
        }
    }
    
    // MARK: - Chargement des publications professionnelles

    func chargerPublications() {

        filmsPublies = []
        erreurPublications = nil

        guard estProfessionnel else {
            return
        }

        do {

            let repository = try PublicationFilmContainer
                .shared.creerRepository()

            filmsPublies = try repository
                .recupererPublications(
                    emailPublieur: email
                )

        } catch {

            erreurPublications =
                "Impossible de récupérer vos films publiés."

            print(
                "CLAP : erreur de chargement des publications : \(error)"
            )
        }
    }
}
