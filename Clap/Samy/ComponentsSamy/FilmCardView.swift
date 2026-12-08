//
//  CapsuleDistanceView.swift
//  Clap
//
//  Created by Apprenant 100 on 04/12/2026.
//

import SwiftUI

struct FilmCardView: View {
    let film: Film
    let sallesTexte: String?
    var estFavori: Bool = false
    var onToggleFavori: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            affiche

            // Infos principales du film
            Text(film.titre).font(.corpsFort).foregroundStyle(.white).lineLimit(1)
            Text("\(film.genre) · \(film.dureeTexte)")
                .font(.sousTitreItalique).foregroundStyle(Color(.fondTextItalique)).lineLimit(1)

            // Nombre de salles (si renseigné)
            if let sallesTexte {
                Label(sallesTexte, systemImage: "mappin.and.ellipse")
                    .font(.legende).foregroundStyle(Color(.fondAffiche)).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Cadre de l'affiche (240px haut), loader pendant le téléchargement et badge coup de cœur
    private var affiche: some View {
        Color.clear.frame(maxWidth: .infinity).frame(height: 240)
            .overlay {
                AsyncImage(url: URL(string: film.affiche)) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        Color(.fondAffiche).overlay { ProgressView() }
                    }
                }
            }
            .clipped().clipShape(RoundedRectangle(cornerRadius: .rayonM))
            .overlay(alignment: .topLeading) {
                if film.estCoupDeCoeur {
                    Label("Coup de cœur", systemImage: "heart.fill")
                        .font(.etiquette).foregroundStyle(Color(.fondText))
                        .padding(.horizontal, .espace2).padding(.vertical, .espace1)
                        .background(Color(.fondAffiche), in: Capsule()).padding(.espace2)
                }
            }
            .overlay(alignment: .topTrailing) {
                if let onToggleFavori {
                    Button(action: onToggleFavori) {
                        Image(systemName: estFavori ? "heart.fill" : "heart")
                            .font(.subheadline.bold()).foregroundStyle(estFavori ? .red : .white)
                            .padding(8).background(.black.opacity(0.45), in: Circle())
                    }
                    .buttonStyle(.plain).padding(.espace2)
                }
            }
    }
}

#Preview {
    FilmCardView(
        film: Film(
            titre: "Un bon petit soldat", genre: "Drame", duree: 103, synopsis: "",
            affiche: "https://cinemedia.cine.digital/medias/1/25/25bcc25a-12fe-4f48-82fe-e1309e6d282c.jpeg",
            realisateur: "Stéphane Brizé",
            bandeAnnonce: "https://cinemedia.cine.digital/medias/1/12/1292b5e5-da7a-44ff-8bdd-ffd8e0a7e401.mp4",
            estArtEtEssai: true, estCoupDeCoeur: true
        ),
        sallesTexte: "2 salles près de vous"
    )
    .frame(width: 180).padding().background(Color(.fondEcran))
}
