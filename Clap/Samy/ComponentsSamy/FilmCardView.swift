//
//  FilmCardView.swift
//  Clap
//
//  Created by Apprenant 100 on 02/12/2026.
//

import SwiftUI

struct FilmCardView: View {
    let film: Film
    let sallesTexte: String?

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            AsyncImage(url: URL(string: film.affiche))
            
            Text(film.titre)
                .font(.corpsFort)
                .foregroundStyle(.white)
                .lineLimit(1)

            Text("\(film.genre) · \(film.dureeTexte)")
                .font(.sousTitreItalique)
                .foregroundStyle(Color(.fondTextItalique))
                .lineLimit(1)

            if let sallesTexte {
                HStack(spacing: .espace1) {
                    Image(systemName: "mappin.and.ellipse")
                    Text(sallesTexte)
                }
                .font(.legende)
                .foregroundStyle(Color(.fondAffiche))
                .lineLimit(1)
            }
        }
    }
}
