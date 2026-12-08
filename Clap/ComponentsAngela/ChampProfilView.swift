//
//  ChampProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 08/12/2026.
//

import SwiftUI

struct ChampProfilView: View {

    // MARK: - Propriétés

    let titre: String
    let placeholder: String

    @Binding var texte: String

    var modifiable: Bool = true

    // MARK: - Interface

    var body: some View {

        VStack(alignment: .leading, spacing: 5) {

            Text(titre)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            TextField(placeholder, text: $texte)
                .cinemaFieldStyle()
                .disabled(!modifiable)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Previews

#Preview("Champ modifiable") {

    ChampProfilView(
        titre: "NOM *",
        placeholder: "Votre nom",
        texte: .constant("Avatar")
    )
    .padding()
    .background(Color.fondEcran)
}

#Preview("Champ en consultation") {

    ChampProfilView(
        titre: "NOM",
        placeholder: "Votre nom",
        texte: .constant("Avatar"),
        modifiable: false
    )
    .padding()
    .background(Color.fondEcran)
}
