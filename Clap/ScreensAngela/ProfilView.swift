//
//  ProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import SwiftUI
import SwiftData
import PhotosUI

struct ProfilView: View {
    
    // MARK: - Environnement
    
    @Environment(SessionViewModel.self) private var session
    @Environment(\.modelContext) private var modelContext
    @Environment(FilmsViewModel.self) private var filmsViewModel
    
    // MARK: - ViewModel
    
    @State private var viewModel: ProfilViewModel
    
    // MARK: - Paramètres du profil
    
    @State private var afficherModificationPassword = false
    @State private var afficherRecoveryCode = false
    @State private var afficherInformationsCompte = false
    
    // MARK: - Modification de la photo
    
    @State private var photoSelectionnee: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var erreurPhoto: String = ""
    
    // MARK: - Initialisation
    
    init(profilConnected: Profil) {
        
        _viewModel = State(
            initialValue: ProfilViewModel(profil: profilConnected)
        )
    }
    
    // MARK: - Interface principale
    
    var body: some View {
        
        ZStack {
            
            Color.fondEcran.ignoresSafeArea()
            
            ScrollView {
                
                VStack(spacing: 16) {
                    
                    titre
                    identite
                    if !erreurPhoto.isEmpty {
                        
                        Text(erreurPhoto)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                    roleEtVille
                    biographie
                    siteOuReseau
                    if session.isConnected && !viewModel.isEditing {

                        mesInteractions
                    }
                    if viewModel.estProfessionnel && !viewModel.isEditing {
                        
                        habilitationProfessionnelle
                        publicationsProfessionnelles
                    }
                    if !viewModel.messageErreur.isEmpty {
                        
                        Text(viewModel.messageErreur)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                    }
                    boutonsActions
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            
            viewModel.chargerHabilitation()
            viewModel.chargerPublications()
        }
        .navigationDestination(
            isPresented: $afficherModificationPassword
        ) {
            
            if let profil = session.profilConnected {
                
                ModificationPasswordView(profil: profil)
            }
        }
        .navigationDestination(
            isPresented: $afficherRecoveryCode
        ) {
            
            RecoveryCodeView()
        }
        .navigationDestination(
            isPresented: $afficherInformationsCompte
        ) {

            InformationsCompteView(
                viewModel: viewModel
            )
        }
    }
    
    // MARK: - Titre
    
    private var titre: some View {
        
        HStack {
            
            Text("Mon profil")
                .titreFieldStyle()
            
            Spacer()
            
            if !viewModel.isEditing {
                
                menuParametres
            }
        }
    }
    
    // MARK: - Paramètres du profil
    
    private var menuParametres: some View {
        
        Menu {
            Button {

                afficherInformationsCompte = true

            } label: {

                Label(
                    "Informations du compte",
                    systemImage: "info.circle"
                )
            }

            Divider()
            
            Button {
                
                viewModel.activerModification()
                
            } label: {
                
                Label(
                    "Modifier mon profil",
                    systemImage: "person.crop.circle"
                )
            }
            if viewModel.fournisseur == "local" {
                
                Button {
                    
                    afficherModificationPassword = true
                    
                } label: {
                    
                    Label(
                        "Modifier mon mot de passe",
                        systemImage: "lock.rotation"
                    )
                }
                
                Button {
                    
                    afficherRecoveryCode = true
                    
                } label: {
                    
                    Label(
                        "Code de récupération",
                        systemImage: "key.circle.fill"
                    )
                }
            }
            
            Divider()
            
            Button(role: .destructive) {
                
                session.deconnexionUser()
                
            } label: {
                
                Label(
                    "Se déconnecter",
                    systemImage: "rectangle.portrait.and.arrow.right"
                )
            }
            
        } label: {
            
            Image(systemName: "gearshape.fill")
                .font(.system(size: 26))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Paramètres du profil")
    }
    
    // MARK: - Identité
    
    private var identite: some View {
        
        HStack(alignment: .center, spacing: 16) {
            
            photoProfil
            
            VStack(spacing: 12) {
                
                ChampProfilView(
                    titre: "NOM *",
                    placeholder: "Votre nom",
                    texte: $viewModel.nom,
                    modifiable: viewModel.isEditing
                )
                
                ChampProfilView(
                    titre: "PRÉNOM *",
                    placeholder: "Votre prénom",
                    texte: $viewModel.prenom,
                    modifiable: viewModel.isEditing
                )
            }
        }
    }
    
    // MARK: - Photo de profil
    
    private var photoProfil: some View {
        
        Group {
            
            if viewModel.isEditing {
                
                PhotosPicker(
                    selection: $photoSelectionnee,
                    matching: .images
                ) {
                    
                    ZStack(alignment: .bottomTrailing) {
                        
                        imageProfil
                        
                        Image(systemName: "camera.fill")
                            .font(.system(size: 15))
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(Color.blue)
                            .clipShape(Circle())
                    }
                }
                .accessibilityLabel("Modifier la photo de profil")
                
            } else {
                
                imageProfil
            }
        }
        .task(id: photoSelectionnee) {
            
            guard let photoSelectionnee,
                  viewModel.isEditing else {
                return
            }
            
            do {
                
                let donnees = try await photoSelectionnee
                    .loadTransferable(type: Data.self)
                
                guard !Task.isCancelled,
                      viewModel.isEditing else {
                    return
                }
                
                guard let donnees,
                      UIImage(data: donnees) != nil else {
                    
                    erreurPhoto = "Photo non valide."
                    return
                }
                
                photoData = donnees
                erreurPhoto = ""
                
            } catch {
                
                guard !Task.isCancelled else {
                    return
                }
                
                erreurPhoto = "Impossible de charger la photo."
            }
        }
    }
    
    private var imageProfil: some View {
        
        ZStack {
            
            Circle()
                .fill(Color.fondCase)
            
            if let photoData,
               let image = UIImage(data: photoData) {
                
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                
            } else if let image = PhotoProfilService.chargerPhoto(
                nomFichier: viewModel.photo
            ) {
                
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                
            } else {
                
                Image("avatar")
                    .resizable()
                    .scaledToFit()
            }
        }
        .frame(width: 105, height: 105)
        .clipShape(Circle())
        .overlay {
            
            Circle()
                .strokeBorder(.fondAffiche, lineWidth: 2)
        }
    }
    
    
    // MARK: - Rôle et ville
    
    private var roleEtVille: some View {
        
        HStack(alignment: .top, spacing: 12) {
            
            VStack(alignment: .leading, spacing: 5) {
                
                Text("RÔLE *")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                
                Picker("Rôle", selection: $viewModel.role) {
                    
                    ForEach(RoleProfil.allCases) { role in
                        
                        Text(role.rawValue)
                            .tag(role)
                    }
                }
                .pickerStyle(.menu)
                .tint(.white)
                .disabled(!viewModel.isEditing)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.fondCase)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            ChampVilleView(
                ville: $viewModel.ville,
                communeSelectionnee: $viewModel.communeSelectionnee,
                modifiable: viewModel.isEditing
            )
        }
    }
    
    // MARK: - Biographie
    
    private var biographie: some View {
        
        VStack(alignment: .leading, spacing: 5) {
            
            Text("BIOGRAPHIE")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            
            TextEditor(text: $viewModel.biographie)
                .scrollContentBackground(.hidden)
                .foregroundStyle(.white)
                .frame(height: 110)
                .disabled(!viewModel.isEditing)
        }
        .font(.corpsFort)
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Site ou réseau social
    
    private var siteOuReseau: some View {
        
        ChampProfilView(
            titre: "SITE OU RÉSEAU SOCIAL",
            placeholder: "Lien Instagram, site...",
            texte: $viewModel.siteOuReseau,
            modifiable: viewModel.isEditing
        )
    }
      
    // MARK: - Interactions personnelles

    private var mesInteractions: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("MES INTERACTIONS")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            NavigationLink {

                LikesFilmView()

            } label: {

                ligneInteraction(
                    titre: "Mes films likés",
                    icone: "hand.thumbsup.fill",
                    couleur: .fondAffiche,
                    nombre: filmsViewModel.nombreFilmsLikes
                )
            }
            .buttonStyle(.plain)

            Divider()
                .overlay(.white.opacity(0.2))

            NavigationLink {

                FavorisFilm()

            } label: {

                ligneInteraction(
                    titre: "Mes films favoris",
                    icone: "heart.fill",
                    couleur: .red,
                    nombre: filmsViewModel.nombreFilmsFavoris
                )
            }
            .buttonStyle(.plain)

            Divider()
                .overlay(.white.opacity(0.2))

            NavigationLink {

                FavorisCinemasView()

            } label: {

                ligneInteraction(
                    titre: "Mes cinémas favoris",
                    icone: "heart.fill",
                    couleur: .red,
                    nombre: filmsViewModel.nombreCinemasFavoris
                )
            }
            .buttonStyle(.plain)

            if let erreur = filmsViewModel.erreurInteractions {

                Text(erreur)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Présentation d'une interaction

    private func ligneInteraction(
        titre: String,
        icone: String,
        couleur: Color,
        nombre: Int
    ) -> some View {

        HStack(spacing: 12) {

            Image(systemName: icone)
                .font(.title3)
                .foregroundStyle(couleur)
                .frame(width: 28)

            Text(titre)
                .font(.corpsFort)
                .foregroundStyle(.white)

            Spacer()

            Text("\(nombre)")
                .font(.title3.bold())
                .foregroundStyle(Color.fondAffiche)
                .monospacedDigit()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
    
    // MARK: - Habilitation professionnelle
    
    private var habilitationProfessionnelle: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            Text("HABILITATION PROFESSIONNELLE")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            
            switch viewModel.statutHabilitation {
                
            case nil:
                
                Text("Votre compte professionnel doit être validé par CLAP.")
                
                Button {
                    
                    viewModel.demanderHabilitation()
                    
                } label: {
                    
                    Text("Demander une habilitation")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())
                
            case .enAttente:
                
                Label(
                    "Demande en cours de validation",
                    systemImage: "clock"
                )
                .foregroundStyle(.orange)
                
            case .validee:
                
                Label(
                    "Habilitation professionnelle validée",
                    systemImage: "checkmark.shield.fill"
                )
                .foregroundStyle(.green)
                
            case .refusee:
                
                Label(
                    "Demande d'habilitation refusée",
                    systemImage: "xmark.shield"
                )
                .foregroundStyle(.red)
                
            case .revoquee:
                
                Label(
                    "Habilitation professionnelle révoquée",
                    systemImage: "lock.shield"
                )
                .foregroundStyle(.red)
                
            case .annulee:
                
                Label(
                    "Habilitation professionnelle annulée",
                    systemImage: "lock.shield"
                )
                .foregroundStyle(.red)
            }
            
            if !viewModel.erreurHabilitation.isEmpty {
                
                Text(viewModel.erreurHabilitation)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .font(.corpsFort)
        .foregroundStyle(.white)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
//    // MARK: - Présentation d'un film publié
//
//    private func cartePublication(
//        _ publication: FilmPublication
//    ) -> some View {
//
//        HStack(alignment: .top, spacing: 12) {
//
//            AfficheFilmView(
//                reference: publication.affiche
//            )
//            .frame(width: 80, height: 115)
//            .clipShape(
//                RoundedRectangle(cornerRadius: 8)
//            )
//
//            VStack(alignment: .leading, spacing: 6) {
//
//                Text(publication.titre)
//                    .font(.corpsFort)
//                    .foregroundStyle(.white)
//
//                Text(
//                    "\(publication.genre) · \(publication.duree) min"
//                )
//                .font(.caption)
//                .foregroundStyle(.white.opacity(0.75))
//
//                Text(publication.realisateur)
//                    .font(.caption)
//                    .foregroundStyle(.white.opacity(0.75))
//
//                Text(
//                    "Publié le \(publication.datePublication.formatted(date: .numeric, time: .omitted))"
//                )
//                .font(.caption2)
//                .foregroundStyle(.white.opacity(0.6))
//            }
//
//            Spacer()
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color.fondCase)
//        .clipShape(RoundedRectangle(cornerRadius: 12))
//    }
////    // MARK: - Publications professionnelles
//
//    private var publicationsProfessionnelles: some View {
//
//        VStack(alignment: .leading, spacing: 12) {
//
//            HStack {
//
//                Text("Mes films publiés")
//                    .font(.corpsFort)
//                    .foregroundStyle(.white)
//
//                Spacer()
//
//                if viewModel.erreurPublications == nil {
//
//                    Text("\(viewModel.nombreFilmsPublies)")
//                        .font(.title2.bold())
//                        .foregroundStyle(.fondAffiche)
//                }
//            }
//
//            if let erreur = viewModel.erreurPublications {
//
//                Text(erreur)
//                    .font(.caption)
//                    .foregroundStyle(.red)
//
//            } else if viewModel.filmsPublies.isEmpty {
//
//                Text("Vous n'avez encore publié aucun film.")
//                    .font(.caption)
//                    .foregroundStyle(.white.opacity(0.7))
//
//            } else {
//
//                ForEach(
//                    viewModel.filmsPublies,
//                    id: \.id
//                ) { publication in
//
//                    cartePublication(publication)
//                }
//            }
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color.fondCase)
//        .clipShape(RoundedRectangle(cornerRadius: 12))
//    }
    
    // MARK: - Publications professionnelles

    private var publicationsProfessionnelles: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("MES PUBLICATIONS")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            if let erreur = viewModel.erreurPublications {

                Text(erreur)
                    .font(.footnote)
                    .foregroundStyle(.red)

            } else {

                NavigationLink {

                    PublishedFilmsView(
                        viewModel: viewModel
                    )

                } label: {

                    ligneInteraction(
                        titre: "Mes films publiés",
                        icone: "film",
                        couleur: .fondAffiche,
                        nombre: viewModel.nombreFilmsPublies
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    
    
    // MARK: - Actions
    
    private var boutonsActions: some View {
        
        VStack(spacing: 12) {
            
            if viewModel.isEditing {
                
                Button {
                    
                    let repository = ProfilRepository(
                        modelContext: modelContext
                    )
                    
                    if viewModel.enregistrerModifications(
                        repository: repository,
                        photoData: photoData
                    ) {
                        
                        photoSelectionnee = nil
                        photoData = nil
                        erreurPhoto = ""
                        viewModel.chargerHabilitation()
                    }
                    
                } label: {
                    
                    Text("Enregistrer les modifications")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())
                .disabled(!viewModel.formulaireValide)
                .opacity(viewModel.formulaireValide ? 1 : 0.5)
                
                Button {
                    photoSelectionnee = nil
                    photoData = nil
                    erreurPhoto = ""
                    
                    viewModel.annulerModification()
                    
                } label: {
                    
                    Text("Annuler")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())
                
            } else {
                
                // MARK: - Mode Administrateur
                
                if viewModel.estAdministrateur {
                    
                    NavigationLink {
                        
                        AdministrationView()
                        
                    } label: {
                        
                        Label(
                            "Administration CLAP",
                            systemImage: "shield.lefthalf.filled"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(CinemaButtonStyle())
                }
                
                // MARK: - Publication de films
                
                if viewModel.estProfessionnel &&
                    viewModel.peutPublierFilm {
                    
                    NavigationLink {
                        
                        NouveauFilmView()
                        
                    } label: {
                        
                        Label(
                            "Ajouter un film",
                            systemImage: "plus.circle.fill"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(CinemaButtonStyle())
                }
                //
                //                Button {
                //
                //                    viewModel.activerModification()
                //
                //                } label: {
                //
                //                    Text("Modifier mon profil")
                //                        .frame(maxWidth: .infinity)
                //                }
                //                .buttonStyle(CinemaButtonStyle())
                //
                //                Button {
                //
                //                    session.deconnexionUser()
                //
                //                } label: {
                //
                //                    Label(
                //                        "Se déconnecter",
                //                        systemImage: "rectangle.portrait.and.arrow.right"
                //                    )
                //                    .frame(maxWidth: .infinity)
                //                }
                //                .buttonStyle(CinemaButtonStyle())
            }
        }
    }
}

// MARK: - Preview

#Preview {
    
    let profil = Profil(
        nom: "Dupont",
        prenom: "Camille",
        email: "camille@example.com",
        role: .utilisateur,
        ville: "Nîmes",
        biographie: "Passionné de cinéma indépendant.",
        siteOuReseau: "https://example.com"
    )
    
    NavigationStack {
        
        ProfilView(profilConnected: profil)
    }
    .environment(
        SessionViewModel(profilConnected: profil)
    )
    .environment(FilmsViewModel())
    .environment(LocalisationManager())
    .modelContainer(for: Profil.self, inMemory: true)
}
