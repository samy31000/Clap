//
//  ModificationPasswordView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//
//
//  ModificationPasswordView.swift
//  Clap
//

import SwiftUI

struct ModificationPasswordView: View {

    // MARK: - Environnement

    @Environment(\.dismiss) private var dismiss
    @Environment(SessionViewModel.self) private var session

    // MARK: - ViewModel

    @State private var viewModel: ModificationPasswordViewModel

    // MARK: - Visibilité des mots de passe

    @State private var afficherMotDePasseActuel = false
    @State private var afficherNouveauMotDePasse = false
    @State private var afficherConfirmation = false

    // MARK: - Initialisation

    init(profil: Profil) {

        _viewModel = State(
            initialValue: ModificationPasswordViewModel(
                profil: profil
            )
        )
    }

    // MARK: - Interface principale

    var body: some View {

        ZStack {

            Color.fondEcran.ignoresSafeArea()

            ScrollView {

                VStack(spacing: 20) {

                    titre
                    formulaire
                    criteresValidation
                    messageErreur
                    boutonsActions
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            "Mot de passe modifié",
            isPresented: Binding(
                get: { viewModel.modificationReussie },
                set: { _ in }
            )
        ) {

            Button("OK") {

                dismiss()
                session.deconnexionUser()
            }

        } message: {

            Text("""
            Votre mot de passe a été modifié.
            Veuillez vous reconnecter.
            """)
        }
        .onDisappear {

            viewModel.effacerChamps()
        }
    }

    // MARK: - Titre

    private var titre: some View {

        VStack(spacing: 16) {

            Image(systemName: "lock.shield")
                .font(.system(size: 50))
                .foregroundStyle(Color.fondAffiche)

            Text("Modifier mon mot de passe")
                .titreFieldStyle()
        }
    }

    // MARK: - Formulaire

    private var formulaire: some View {

        VStack(spacing: 16) {

            champMotDePasse(
                titre: "MOT DE PASSE ACTUEL",
                texte: $viewModel.motDePasseActuel,
                afficher: $afficherMotDePasseActuel,
                type: .password
            )

            champMotDePasse(
                titre: "NOUVEAU MOT DE PASSE",
                texte: $viewModel.nouveauMotDePasse,
                afficher: $afficherNouveauMotDePasse,
                type: .newPassword
            )

            champMotDePasse(
                titre: "CONFIRMATION DU MOT DE PASSE",
                texte: $viewModel.confirmationMotDePasse,
                afficher: $afficherConfirmation,
                type: .newPassword
            )
        }
    }

    // MARK: - Champ de saisie réutilisable

    private func champMotDePasse(
        titre: String,
        texte: Binding<String>,
        afficher: Binding<Bool>,
        type: UITextContentType
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(titre)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            HStack {

                Group {

                    if afficher.wrappedValue {

                        TextField("Mot de passe", text: texte)

                    } else {

                        SecureField("Mot de passe", text: texte)
                    }
                }
                .font(.corpsFort)
                .foregroundStyle(.white)
                .textContentType(.newPassword)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textCase(nil)
                .keyboardType(.asciiCapable)
            

                Button {

                    afficher.wrappedValue.toggle()

                } label: {

                    Image(
                        systemName: afficher.wrappedValue
                            ? "eye.slash"
                            : "eye"
                    )
                    .foregroundStyle(.white)
                }
                .accessibilityLabel(
                    afficher.wrappedValue
                        ? "Masquer le mot de passe"
                        : "Afficher le mot de passe"
                )
            }
        }
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Critères de validation

    private var criteresValidation: some View {

        VStack(alignment: .leading, spacing: 10) {

            critere(
                "14 caractères minimum",
                valide: viewModel.longueurValide
            )

            critere(
                "Les mots de passe correspondent",
                valide: viewModel.confirmationValide
            )

            critere(
                "Différent du mot de passe actuel",
                valide: !viewModel.nouveauMotDePasse.isEmpty &&
                        !viewModel.motDePasseActuel.isEmpty &&
                        viewModel.motDePasseDifferent
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func critere(
        _ texte: String,
        valide: Bool
    ) -> some View {

        Label(
            texte,
            systemImage: valide
                ? "checkmark.circle.fill"
                : "circle"
        )
        .font(.footnote)
        .foregroundStyle(
            valide ? Color.green : Color.white.opacity(0.7)
        )
    }

    // MARK: - Message d'erreur

    @ViewBuilder
    private var messageErreur: some View {

        if !viewModel.messageErreur.isEmpty {

            Label(
                viewModel.messageErreur,
                systemImage: "exclamationmark.triangle"
            )
            .font(.footnote)
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Actions

    private var boutonsActions: some View {

        VStack(spacing: 12) {

            Button {

                viewModel.modifierMotDePasse()

            } label: {

                Text("Enregistrer le mot de passe")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CinemaButtonStyle())
            .disabled(!viewModel.formulaireValide)
            .opacity(viewModel.formulaireValide ? 1 : 0.5)

            Button {

                viewModel.effacerChamps()
                dismiss()

            } label: {

                Text("Annuler")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CinemaButtonStyle())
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
        ville: "Nîmes"
    )

    NavigationStack {

        ModificationPasswordView(profil: profil)
    }
    .environment(
        SessionViewModel(profilConnected: profil)
    )
}
