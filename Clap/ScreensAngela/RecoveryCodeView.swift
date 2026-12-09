//
//  RecoveryCodeView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//



import SwiftUI

struct RecoveryCodeView: View {

    // MARK: - Environnement

    @Environment(\.dismiss) private var dismiss

    @Environment(SessionViewModel.self) private var session

    // MARK: - États

    @State private var viewModel = RecoveryCodeViewModel()

    @State private var afficherMotDePasse = false

    @State private var afficherConfirmation = false

    // MARK: - Vue principale

    var body: some View {

        ZStack {

            Color(.fondEcran)
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 24) {

                    titre

                    if let code = viewModel.codeRecuperation {

                        resultatGeneration(code: code)

                    } else {

                        presentation

                        formulaire

                        avertissement

                        messageErreur

                        boutonsActions
                    }
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(
            viewModel.generationReussie
        )
        .onDisappear {

            viewModel.effacerChamps()

            afficherMotDePasse = false
        }
        .confirmationDialog(
            "Générer un code de récupération ?",
            isPresented: $afficherConfirmation,
            titleVisibility: .visible
        ) {

            Button("Générer le code") {

                viewModel.genererCode(session: session)

                afficherMotDePasse = false
            }

            Button("Annuler", role: .cancel) {}

        } message: {

            Text("""
            Si vous possédez déjà un code de récupération, \
            celui-ci sera remplacé.
            """)
        }
    }

    // MARK: - Titre

    private var titre: some View {

        Text("Code de récupération")
            .titreFieldStyle()
            .multilineTextAlignment(.center)
    }

    // MARK: - Présentation

    private var presentation: some View {

        VStack(spacing: 16) {

            Image(systemName: "key.round")
                .font(.system(size: 50))
                .foregroundStyle(Color(.fondAffiche))

            Text("""
            Générez un code de récupération pour accéder \
            à votre compte en cas d'oubli de votre mot de passe.
            """)
            .font(.corpsFort)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
        }
    }

    // MARK: - Formulaire

    private var formulaire: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("Mot de passe actuel")
                .font(.corpsFort)
                .foregroundStyle(.white)

            HStack {

                Group {

                    if afficherMotDePasse {

                        TextField(
                            "Mot de passe actuel",
                            text: $viewModel.motDePasseActuel
                        )

                    } else {

                        SecureField(
                            "Mot de passe actuel",
                            text: $viewModel.motDePasseActuel
                        )
                    }
                }
                .font(.corpsFort)
                .foregroundStyle(.white)
                .textContentType(.password)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .textCase(nil)
                .keyboardType(.asciiCapable)

                Button {

                    afficherMotDePasse.toggle()

                } label: {

                    Image(
                        systemName: afficherMotDePasse
                        ? "eye.slash"
                        : "eye"
                    )
                    .foregroundStyle(.white)
                }
                .accessibilityLabel(
                    afficherMotDePasse
                    ? "Masquer le mot de passe"
                    : "Afficher le mot de passe"
                )
            }
            .padding()
            .background(
                Color(.fondCase),
                in: Capsule()
            )
        }
    }

    // MARK: - Avertissement

    private var avertissement: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("""
            La génération d'un nouveau code de récupération \
            invalide automatiquement le précédent.
            """)
            .font(.corpsFort)
            .foregroundStyle(.white)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.fondCase),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Message d'erreur

    @ViewBuilder
    private var messageErreur: some View {

        if let message = viewModel.messageErreur {

            Text(message)
                .font(.corpsFort)
                .foregroundStyle(.red)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Boutons du formulaire

    private var boutonsActions: some View {

        VStack(spacing: 16) {

            Button {

                afficherConfirmation = true

            } label: {

                Text("Générer mon code")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CinemaButtonStyle())
            .disabled(!viewModel.formulaireValide)
            .opacity(viewModel.formulaireValide ? 1 : 0.5)

            Button("Annuler") {

                dismiss()
            }
            .font(.corpsFort)
            .foregroundStyle(.white)
        }
    }

    // MARK: - Résultat de la génération

    private func resultatGeneration(
        code: String
    ) -> some View {

        VStack(spacing: 24) {

            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 50))
                .foregroundStyle(.green)

            Text("Votre code a été généré")
                .font(.corpsFort)
                .foregroundStyle(.green)

            Text(codeFormate(code))
                .font(
                    .system(
                        size: 18,
                        weight: .semibold,
                        design: .monospaced
                    )
                )
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    Color(.fondCase),
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .privacySensitive()

            HStack(alignment: .top, spacing: 12) {

                Image(
                    systemName: "exclamationmark.triangle.fill"
                )
                .foregroundStyle(.orange)

                Text("""
                Conservez ce code en lieu sûr.

                Il ne sera plus consultable après la fermeture \
                de cette page et ne pourra être utilisé \
                qu'une seule fois.
                """)
                .font(.corpsFort)
                .foregroundStyle(.white)
            }
            .padding()
            .background(
                Color(.fondCase),
                in: RoundedRectangle(cornerRadius: 16)
            )

            Button {

                viewModel.effacerChamps()

                dismiss()

            } label: {

                Text("J'ai conservé mon code")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CinemaButtonStyle())
        }
    }

    // MARK: - Formatage visuel du code

    private func codeFormate(
        _ code: String
    ) -> String {

        let groupes = code.split(separator: "-")

        guard groupes.count == 8 else {

            return code
        }

        return groupes.prefix(4).joined(separator: "-")
            + "\n"
            + groupes.suffix(4).joined(separator: "-")
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        RecoveryCodeView()
    }
    .environment(SessionViewModel())
}
