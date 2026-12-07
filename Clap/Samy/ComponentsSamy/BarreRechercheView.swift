//
//  CapsuleDistanceView.swift
//  Clap
//
//  Created by Apprenant 100 on 04/12/2026.
//

import SwiftUI

// Champ de recherche avec loupe et bouton pour effacer le texte
struct BarreRechercheView: View {
    @Binding var searchText: String
    var placeholder: String = ""
    @FocusState private var champActif: Bool

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")

            TextField(
                "",
                text: $searchText,
                prompt: Text(placeholder)
                    .foregroundStyle(.white.opacity(0.6))
            )
            .focused($champActif)

            // Bouton croix visible uniquement quand du texte est saisi
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
            }
        }
        .foregroundStyle(.white)
        .padding(12)
        .background(Color.fondRS.opacity(0.5))
        .clipShape(Capsule())
    }
}

#Preview {
    BarreRechercheView(searchText: .constant(""), placeholder: "Rechercher un cinéma")
        .padding()
        .background(Color("fondEcran"))
}
