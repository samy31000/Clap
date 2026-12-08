//
//  ProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import SwiftUI
import SwiftData

struct ProfilView: View {

    // MARK: - Environnement

    @Environment(SessionViewModel.self) private var session
    @Environment(\.modelContext) private var modelContext

    // MARK: - ViewModel

    @State private var viewModel: ProfilViewModel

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
                    roleEtVille
                    adresseEmail
                    biographie
                    siteOuReseau
                    informationsCompte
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
    }

    // MARK: - Titre

    private var titre: some View {

        Text("Mon profil")
            .font(.largeTitle.bold())
            .foregroundStyle(.white)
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

            ZStack {

                Circle()
                    .fill(Color.fondCase)

                if let image = PhotoProfilService.chargerPhoto(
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
                    .strokeBorder(.orange, lineWidth: 2)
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

    // MARK: - Adresse email

    private var adresseEmail: some View {

        ChampProfilView(
            titre: "EMAIL",
            placeholder: "",
            texte: .constant(viewModel.email),
            modifiable: false
        )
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

    // MARK: - Informations du compte

    private var informationsCompte: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("INFORMATIONS DU COMPTE")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            Text(
                "Membre depuis le \(viewModel.dateCreation.formatted(date: .numeric, time: .omitted))"
            )

            Text(
                "Authentification : \(viewModel.fournisseur == "local" ? "Compte CLAP" : viewModel.fournisseur)"
            )
        }
        .font(.corpsFort)
        .foregroundStyle(.white)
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

                    _ = viewModel.enregistrerModifications(
                        repository: repository
                    )

                } label: {

                    Text("Enregistrer les modifications")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())
                .disabled(!viewModel.formulaireValide)
                .opacity(viewModel.formulaireValide ? 1 : 0.5)

                Button {

                    viewModel.annulerModification()

                } label: {

                    Text("Annuler")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())

            } else {

                Button {

                    viewModel.activerModification()

                } label: {

                    Text("Modifier mon profil")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())

                Button {

                    session.deconnexionUser()

                } label: {

                    Label(
                        "Se déconnecter",
                        systemImage: "rectangle.portrait.and.arrow.right"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(CinemaButtonStyle())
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
    .modelContainer(for: Profil.self, inMemory: true)
}
