//
//  ConnexionView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import SwiftUI
import SwiftData


struct ConnexionView: View {
    
    // MARK: - Environnement
    
    @Environment(\.modelContext)
    private var modelContext
    
    //    @State private var session = SessionViewModel()
    
    @Environment(SessionViewModel.self)
    private var session
    
    // MARK: - États de la vue
    
    @State private var viewModel = ConnexionViewModel()
    
    // MARK: - Propriétés
    
    
    @State private var showConditions: Bool = false
    
    
    @State private var isPasswordVisible: Bool = false
    @State private var isPasswordForgotten: Bool = false
    
    //    @State private var profilExistant: Profil? = nil
    
    //#if DEBUG
    //
    //    // MARK: - Réinitialisation temporaire administrateur
    //
    //    private func resetAdministrateur() {
    //
    //        guard let motDePasse = ProcessInfo.processInfo
    //            .environment["CLAP_ADMIN_RESET_PASSWORD"] else {
    //
    //            return
    //        }
    //
    //        do {
    //
    //            let repository = ProfilRepository(
    //                modelContext: modelContext
    //            )
    //
    //            try ResetAdministrateurService.reinitialiser(
    //                motDePasse: motDePasse,
    //                repository: repository
    //            )
    //
    //            print("CLAP : mot de passe administrateur réinitialisé.")
    //
    //        } catch {
    //
    //            print("CLAP : échec de la réinitialisation : \(error)")
    //        }
    //    }
    //
    //#endif
    //
    
    // MARK: - Vue principale
    
    var body: some View {
        
        NavigationStack {
            
            ZStack {
                
                Color.fondEcran
                    .ignoresSafeArea()
                ScrollView {
                    VStack {
                        
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150)
                        
                        Text("Bienvenue")
                        //                            .font(.largeTitle)
                        //                            .foregroundStyle(.white)
                            .titreFieldStyle()
                        Text("En vous connectant, vous acceptez nos")
                            .font(.title3)
                            .foregroundStyle(.fondRubrique)
                            .italic()
                        Button {
                            showConditions = true
                        } label: {
                            
                            Text("Conditions et politique de confidentialité")
                                .font(.corpsFort)
                                .foregroundStyle(.fondAffiche)
                                .underline()
                        }
                        HStack {
                            
                            TextField(
                                "E-mail",
                                text: $viewModel.pEmail
                            )
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            
                            Spacer()
                            Image(systemName: "envelope")
                        }
                        .cinemaFieldStyle()
                        .padding()
                        //                    .textFieldStyle(CinemaTextFieldStyle())
                        
                        passwordField
                        
                        HStack {
                            Spacer()
                            Button("Mot de passe oublié ?") {
                                isPasswordForgotten = true
                            }
                            .foregroundStyle(.fondAffiche)
                            .bold()
                            
                            if isPasswordForgotten == true {
                                NavigationLink {
                                    
                                    ForgotPasswordView()
                                    
                                } label: {
                                    
                                    Text("Mot de passe oublié")
                                }
                            }
                        }
                        
                        
                        Button("Se connecter") {
                            
                            connexion()
                        }
                        .buttonStyle(CinemaButtonStyle())
                        
                        if !viewModel.messageErreur.isEmpty {
                            
                            Text(viewModel.messageErreur)
                                .foregroundStyle(.red)
                        }
                        
                        NavigationLink {
                            
                            CreateProfilView()
                            
                        } label: {
                            
                            Text("S'inscrire")
                            
                        }
                    }
                }
            }
            
            
            
            
        }
        .sheet(isPresented: $showConditions) {
            
            ConditionsView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        
#if DEBUG
        
        .onAppear {
            
            initialiserAdministrateur()
        }
        
#endif
        
        //#if DEBUG
        //        .onAppear {
        //            resetAdministrateur()
        //        }
        //#endif
    }
    
    
    
    
    // MARK: - Composants graphiques
    
    private var passwordField: some View {
        
        ZStack {
            
            if isPasswordVisible {
                
                TextField(
                    "Mot de passe",
                    text: $viewModel.pPWD
                )
                
            } else {
                
                SecureField(
                    "Mot de passe",
                    text: $viewModel.pPWD
                )
                
            }
            
            Button {
                
                isPasswordVisible.toggle()
                
            } label: {
                Spacer()
                Image(
                    systemName: isPasswordVisible
                    ? "eye"
                    : "eye.slash"
                )
            }
        }
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled(true)
        .textContentType(.password)
        .cinemaFieldStyle()
        .padding()
    }
    
    // MARK: - Actions de la vue
    
    private func connexion() {
        
        let repository = ProfilRepository(
            modelContext: modelContext
        )
        
        // Authentification de l'utilisateur
        
        guard let profil = viewModel.rechercherProfil(
            repository: repository
        ) else {
            return
        }
        
        // Vérification de l'acceptation des CGU
        
        guard profil.dateAcceptationCGU != nil,
              profil.versionCGUAcceptee ==
                ConditionsViewModel.versionActuelle else {
            
            viewModel.messageErreur =
            "Vous devez accepter les conditions d’utilisation en vigueur."
            
            return
        }
        
        // Ouverture de la session utilisateur
        
        session.ouvrirSession(profil: profil)
    }
    
    // MARK: - Initialisation du compte administrateur
    
#if DEBUG
    
    @MainActor
    private func initialiserAdministrateur() {
        
        // Ne pas initialiser de compte dans la Preview
        
        guard ProcessInfo.processInfo
            .environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1" else {
            
            return
        }
        
        do {
            
            let repository = ProfilRepository(
                modelContext: modelContext
            )
            
            let resultat = try InitialisationAdministrateurService
                .initialiser(repository: repository)
            
            switch resultat {
                
            case .nonDemandee:
                
                break
                
            case .compteExistant:
                
                print("CLAP : compte administrateur déjà existant.")
                
            case .compteCree:
                
                print("CLAP : compte administrateur créé avec succès.")
            }
            
        } catch {
            
            print("CLAP : échec de l'initialisation administrateur.")
            print("Erreur : \(error)")
        }
    }
    
#endif
}

// MARK: - Preview

#Preview {
    
    ConnexionView()
        .environment(SessionViewModel())
        .modelContainer(
            for: Profil.self,
            inMemory: true
        )
}

