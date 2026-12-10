//
//  ForgotPasswordView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//



import SwiftUI
import SwiftData

struct ForgotPasswordView: View {

    // MARK: - Environnement

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    // MARK: - ViewModel

    @State private var viewModel = ForgotPasswordViewModel()

    // MARK: - États de l'interface

    @State private var afficherConfirmation = false
    @State private var afficherMotDePasse = false

    // MARK: - Interface principale

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                enTete

                formulaire

                if !viewModel.messageErreur.isEmpty {

                    Text(viewModel.messageErreur)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                boutonReinitialisation

                informationsSecurite
            }
            .padding()
        }
        .background(Color.fondEcran.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            "Mot de passe réinitialisé",
            isPresented: $afficherConfirmation
        ) {

            Button("Retour à la connexion") {

                viewModel.effacerChamps()
                dismiss()
            }

        } message: {

            Text("""
            Votre nouveau mot de passe a été enregistré.
            Vous pouvez maintenant vous connecter.
            Votre code de récupération a été consommé.
            """)
        }
        .onDisappear {

            viewModel.effacerChamps()
        }
    }

    // MARK: - En-tête

    private var enTete: some View {

        VStack(spacing: 12) {

            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)

            Text("Mot de passe oublié")
                .titreFieldStyle()

            Text("""
            Utilisez votre code de récupération pour \
            définir un nouveau mot de passe.
            """)
            .font(.corpsFort)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
        }
    }

    // MARK: - Formulaire

    private var formulaire: some View {

        VStack(spacing: 16) {

            TextField(
                "Adresse email",
                text: $viewModel.email
            )
            .keyboardType(.emailAddress)
            .textContentType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .cinemaFieldStyle()

            SecureField(
                "Code de récupération",
                text: $viewModel.codeRecuperation
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .cinemaFieldStyle()
            .privacySensitive()

            champsMotDePasse

            Text("14 caractères minimum pour le mot de passe.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            Toggle(
                "Afficher les mots de passe",
                isOn: $afficherMotDePasse
            )
            .font(.caption)
            .foregroundStyle(.white)
            .tint(Color.fondAffiche)
        }
    }

    // MARK: - Champs du mot de passe


    private var champsMotDePasse: some View {

        VStack(spacing: 16) {

            champMotDePasse(
                titre: "Nouveau mot de passe",
                texte: $viewModel.nouveauMotDePasse
            )

            champMotDePasse(
                titre: "Confirmer le mot de passe",
                texte: $viewModel.confirmationMotDePasse
            )
        }
    }
    // MARK: - Champ sécurisé réutilisable

    private func champMotDePasse(
        titre: String,
        texte: Binding<String>
    ) -> some View {

        HStack(spacing: 12) {

            Group {

                if afficherMotDePasse {

                    TextField(titre, text: texte)

                } else {

                    SecureField(titre, text: texte)
                }
            }
            .textContentType(.newPassword)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .privacySensitive()

            Button {

                afficherMotDePasse.toggle()

            } label: {

                Image(
                    systemName: afficherMotDePasse
                        ? "eye.slash"
                        : "eye"
                )
                .foregroundStyle(.white.opacity(0.7))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                afficherMotDePasse
                    ? "Masquer les mots de passe"
                    : "Afficher les mots de passe"
            )
        }
        .cinemaFieldStyle()
    }
    // MARK: - Bouton de réinitialisation

    private var boutonReinitialisation: some View {

        Button {

            afficherMotDePasse = false

            let repository = ProfilRepository(
                modelContext: modelContext
            )

            afficherConfirmation =
                viewModel.reinitialiserMotDePasse(
                    repository: repository
                )

        } label: {

            Text("Réinitialiser mon mot de passe")
        }
        .buttonStyle(CinemaButtonStyle())
        .disabled(!viewModel.formulaireValide)
        .opacity(viewModel.formulaireValide ? 1 : 0.5)
    }

    // MARK: - Informations de sécurité

    private var informationsSecurite: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: "lock.shield")
                .font(.title2)
                .foregroundStyle(Color.fondAffiche)

            Text("""
            Votre code de récupération est à usage unique.

            Après 5 tentatives incorrectes, la récupération \
            est bloquée temporairement pendant 15 minutes.

            La récupération concerne uniquement les comptes \
            CLAP locaux disposant d'un code de récupération.
            """)
            .font(.caption)
            .foregroundStyle(.white.opacity(0.75))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        ForgotPasswordView()
    }
    .modelContainer(
        for: Profil.self,
        inMemory: true
    )
}
