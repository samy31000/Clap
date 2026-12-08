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
        repository: ProfilRepository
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
        let ancienneBiographie = profil.biographie
        let ancienSiteOuReseau = profil.siteOuReseau

        // Application des modifications

        profil.nom = nom.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        profil.prenom = prenom.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        profil.ville = ville
        profil.role = role
        profil.biographie = biographie

        profil.siteOuReseau = siteOuReseau.isEmpty
            ? nil
            : siteOuReseau

        do {

            try repository.sauvegarderModifications()

            nom = profil.nom
            prenom = profil.prenom
            isEditing = false

            return true

        } catch {

            // Restauration des anciennes valeurs

            profil.nom = ancienNom
            profil.prenom = ancienPrenom
            profil.ville = ancienneVille
            profil.role = ancienRole
            profil.biographie = ancienneBiographie
            profil.siteOuReseau = ancienSiteOuReseau

            messageErreur = "Impossible d'enregistrer les modifications."

            return false
        }
    }
}
