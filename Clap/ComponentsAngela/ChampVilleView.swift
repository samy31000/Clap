//
//  ChampVilleView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import SwiftUI

struct ChampVilleView: View {

    // MARK: - Propriétés

    @Binding var ville: String
    @Binding var communeSelectionnee: Commune?

    var modifiable: Bool = true

    @State private var suggestions: [Commune] = []
    @State private var messageErreur: String = ""

    // MARK: - Interface

    var body: some View {

        VStack(alignment: .leading, spacing: 5) {

            Text("VILLE *")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            champRecherche

            if modifiable && !suggestions.isEmpty {
                listeSuggestions
            }

            if !messageErreur.isEmpty {

                Text(messageErreur)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Champ de recherche

    private var champRecherche: some View {

        HStack {

            TextField("Votre ville", text: $ville)
                .cinemaFieldStyle()
                .disabled(!modifiable)
                .onChange(of: ville) {
                    rechercherCommunes()
                }

            if communeSelectionnee != nil {

                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)

            } else if modifiable {

                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    // MARK: - Suggestions

    private var listeSuggestions: some View {

        VStack(alignment: .leading, spacing: 8) {

            ForEach(suggestions) { commune in

                Button {

                    selectionnerCommune(commune)

                } label: {

                    VStack(alignment: .leading, spacing: 4) {

                        Text(commune.nom)
                            .font(.corpsFort)
                            .foregroundStyle(.white)

                        Text(commune.codesPostauxAffiches)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))

                        Text("Département : \(commune.codeDepartement)")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                }
                .buttonStyle(.plain)

                Divider()
            }
        }
    }

    // MARK: - Recherche

    private func rechercherCommunes() {

        guard modifiable else { return }

        if let communeSelectionnee,
           communeSelectionnee.nom == ville {

            suggestions = []
            return
        }

        communeSelectionnee = nil
        messageErreur = ""

        do {

            suggestions = try CommuneService.rechercherCommunes(
                saisie: ville,
                limite: 5
            )

            if ville.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
                && suggestions.isEmpty {

                messageErreur = "Aucune commune trouvée."
            }

        } catch {

            suggestions = []
            messageErreur = "Référentiel indisponible."
        }
    }

    // MARK: - Sélection

    private func selectionnerCommune(_ commune: Commune) {

        communeSelectionnee = commune
        ville = commune.nom

        suggestions = []
        messageErreur = ""
    }
}

// MARK: - Preview

#Preview {

    @Previewable @State var ville: String = ""
    @Previewable @State var commune: Commune? = nil

    ChampVilleView(
        ville: $ville,
        communeSelectionnee: $commune
    )
    .padding()
    .background(Color.fondEcran)
}
