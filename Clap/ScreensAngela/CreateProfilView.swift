//
//  CreateProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//
import SwiftUI
import SwiftData
import PhotosUI

struct CreateProfilView: View {

    // MARK: - Environnement

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // MARK: - ViewModel

    @State private var viewModel = CreationProfilViewModel()

    // MARK: - États de la vue

    @State private var showConditions: Bool = false

    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmationVisible: Bool = false

    @State private var photoSelectionnee: PhotosPickerItem?
    @State private var photoData: Data?
    
    @State private var profilCree: Bool = false

    // MARK: - Interface principale

    var body: some View {

        ZStack {

            Color.fondEcran
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 16) {

                    titre
                    identite
                    roleEtVille
                    authentification
                    biographie
                    siteOuReseau
                    if !viewModel.messageErreur.isEmpty {

                        Text(viewModel.messageErreur)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    boutonEnregistrer

                    Text("* Champs obligatoires")
                        .font(.footnote)
                        .italic()
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(
            isPresented: $showConditions,
            onDismiss: {

                if profilCree {

                    dismiss()
                }
            }
        ) {

            ConditionsView(
                mode: .acceptation,
                onAcceptation: {

                    let repository = ProfilRepository(
                        modelContext: modelContext
                    )

                    profilCree = viewModel.creerProfil(
                        repository: repository,
                        photoData: photoData
                    )

                    return profilCree
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    } // fin body

    // MARK: - Titre

    private var titre: some View {

        Text("Créer le profil")
            .font(.largeTitle.bold())
            .foregroundStyle(.white)
    }

    // MARK: - Identité et photo

    private var identite: some View {

        HStack(alignment: .center, spacing: 16) {

            selectionPhoto

            VStack(spacing: 12) {

                champSaisie(
                    titre: "NOM *",
                    placeholder: "Votre nom",
                    texte: $viewModel.nom
                )

                champSaisie(
                    titre: "PRÉNOM *",
                    placeholder: "Votre prénom",
                    texte: $viewModel.prenom
                )
            }
        }
    }
    
    // MARK: - Sélection de la photo

    private var selectionPhoto: some View {

        PhotosPicker(
            selection: $photoSelectionnee,
            matching: .images
        ) {

            ZStack(alignment: .bottomTrailing) {

                ZStack {

                    Circle()
                        .fill(Color.fondCase)

                    if let photoData,
                       let image = UIImage(data: photoData) {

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

                Image(systemName: "camera.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(Color.blue)
                    .clipShape(Circle())
            }
        }
        .accessibilityLabel("Sélectionner une photo de profil")
        .task(id: photoSelectionnee) {

            guard let photoSelectionnee else { return }

            do {

                let donnees = try await photoSelectionnee
                    .loadTransferable(type: Data.self)

                guard !Task.isCancelled else { return }

                photoData = donnees

            } catch {

                print("Erreur de chargement de la photo.")
            }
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
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.fondCase)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            champSaisie(
                titre: "VILLE *",
                placeholder: "Votre ville",
                texte: $viewModel.ville
            )
        }
    }

    // MARK: - Authentification

    private var authentification: some View {

        VStack(spacing: 12) {

            champSaisie(
                titre: "EMAIL *",
                placeholder: "Votre adresse email",
                texte: $viewModel.email
            )
            .keyboardType(.emailAddress)
            .textContentType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            champMotDePasse(
                titre: "MOT DE PASSE *",
                placeholder: "14 caractères minimum",
                texte: $viewModel.motDePasse,
                visible: $isPasswordVisible
            )

            champMotDePasse(
                titre: "CONFIRMATION DU MOT DE PASSE *",
                placeholder: "Confirmez votre mot de passe",
                texte: $viewModel.confirmationMotDePasse,
                visible: $isConfirmationVisible
            )

            if !viewModel.motDePasse.isEmpty {

                indicateursMotDePasse
            }
        }
    }
    
    // MARK: - Composant mot de passe

    private func champMotDePasse(
        titre: String,
        placeholder: String,
        texte: Binding<String>,
        visible: Binding<Bool>
    ) -> some View {

        VStack(alignment: .leading, spacing: 5) {

            Text(titre)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            HStack {

                Group {

                    if visible.wrappedValue {

                        TextField(placeholder, text: texte)

                    } else {

                        SecureField(placeholder, text: texte)
                    }
                }
                .font(.corpsFort)
                .foregroundStyle(.white)
                .textContentType(.newPassword)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                Button {

                    visible.wrappedValue.toggle()

                } label: {

                    Image(
                        systemName: visible.wrappedValue
                            ? "eye.slash"
                            : "eye"
                    )
                    .foregroundStyle(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    visible.wrappedValue
                        ? "Masquer le mot de passe"
                        : "Afficher le mot de passe"
                )
            }
        }
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Indicateurs de conformité

    private var indicateursMotDePasse: some View {

        VStack(alignment: .leading, spacing: 6) {

            Label(
                "14 caractères minimum",
                systemImage: viewModel.motDePasseValide
                    ? "checkmark.circle.fill"
                    : "xmark.circle"
            )
            .foregroundStyle(
                viewModel.motDePasseValide
                    ? Color.green
                    : Color.white.opacity(0.6)
            )

            Label(
                "Mots de passe identiques",
                systemImage: viewModel.motsDePasseIdentiques
                    ? "checkmark.circle.fill"
                    : "xmark.circle"
            )
            .foregroundStyle(
                viewModel.motsDePasseIdentiques
                    ? Color.green
                    : Color.white.opacity(0.6)
            )
        }
        .font(.caption)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Biographie

    private var biographie: some View {

        VStack(alignment: .leading, spacing: 5) {

            Text("BIOGRAPHIE")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            ZStack(alignment: .topLeading) {

                if viewModel.biographie.isEmpty {

                    Text("Présentez votre parcours...")
                        .foregroundStyle(.white.opacity(0.4))
                        .padding(.top, 8)
                        .padding(.leading, 5)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $viewModel.biographie)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(.white)
                    .frame(height: 110)
            }

            Text(
                "\(viewModel.nombreCaracteresBiographie) / \(CreationProfilViewModel.limiteBiographie)"
            )
            .font(.caption)
            .italic()
            .foregroundStyle(.white.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.corpsFort)
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Site ou réseau social


    private var siteOuReseau: some View {

        champSaisie(
            titre: "SITE OU RÉSEAU SOCIAL",
            placeholder: "Lien Instagram, site...",
            texte: $viewModel.siteOuReseau
        )
        .keyboardType(.URL)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
    }

    // MARK: - Enregistrement

    private var boutonEnregistrer: some View {

        Button {

            let repository = ProfilRepository(
                modelContext: modelContext
            )

            if viewModel.verifierDisponibiliteEmail(
                repository: repository
            ) {

                showConditions = true
            }

        } label: {

            Text("Enregistrer")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(CinemaButtonStyle())
        .disabled(!viewModel.formulaireValide)
        .opacity(viewModel.formulaireValide ? 1 : 0.5)
    }
    
    // MARK: - Composant de saisie réutilisable

    private func champSaisie(
        titre: String,
        placeholder: String,
        texte: Binding<String>
    ) -> some View {

        VStack(alignment: .leading, spacing: 5) {

            Text(titre)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            TextField(placeholder, text: texte)
                .cinemaFieldStyle()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
}
//
//#Preview {
//    CreateProfilView()
//}
#Preview {

    NavigationStack {

        CreateProfilView()
    }
    .modelContainer(
        for: Profil.self,
        inMemory: true
    )
}
