//
//  InformationsCompteView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 10/12/2026.
//


import SwiftUI

struct InformationsCompteView: View {

    // MARK: - ViewModel

    let viewModel: ProfilViewModel

    // MARK: - Interface principale

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 16) {

                Text("Informations du compte")
                    .titreFieldStyle()

                informationsCompte
            }
            .padding()
        }
        .background(Color.fondEcran.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Informations du compte

    private var informationsCompte: some View {

        VStack(alignment: .leading, spacing: 16) {

            ligneInformation(
                titre: "ADRESSE EMAIL",
                valeur: viewModel.email,
                icone: "envelope"
            )

            Divider()

            ligneInformation(
                titre: "MEMBRE DEPUIS LE",
                valeur: viewModel.dateCreation.formatted(
                    date: .numeric,
                    time: .omitted
                ),
                icone: "calendar"
            )

            Divider()

            ligneInformation(
                titre: "AUTHENTIFICATION",
                valeur: viewModel.fournisseur == "local"
                    ? "Compte CLAP"
                    : viewModel.fournisseur,
                icone: "lock.shield"
            )
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Présentation d'une information

    private func ligneInformation(
        titre: String,
        valeur: String,
        icone: String
    ) -> some View {

        HStack(alignment: .top, spacing: 12) {

            Image(systemName: icone)
                .font(.title3)
                .foregroundStyle(Color.fondAffiche)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 6) {

                Text(titre)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))

                Text(valeur)
                    .font(.corpsFort)
                    .foregroundStyle(.white)
                    .textSelection(.enabled)
            }

            Spacer()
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
        biographie: "Passionné de cinéma indépendant."
    )

    NavigationStack {

        InformationsCompteView(
            viewModel: ProfilViewModel(profil: profil)
        )
    }
}

