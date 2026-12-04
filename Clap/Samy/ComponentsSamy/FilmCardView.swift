import SwiftUI

// Carte d'un film dans la grille : affiche, badge coup de cœur, infos et salles
struct FilmCardView: View {
    let film: Film
    let sallesTexte: String?

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            affiche

            Text(film.titre)
                .font(.corpsFort)
                .foregroundStyle(.white)
                .lineLimit(1)

            Text("\(film.genre) · \(film.dureeTexte)")
                .font(.sousTitreItalique)
                .foregroundStyle(Color(.fondTextItalique))
                .lineLimit(1)

            if let sallesTexte {
                Label(sallesTexte, systemImage: "mappin.and.ellipse")
                    .font(.legende)
                    .foregroundStyle(Color(.fondAffiche))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Affiche du film avec loader pendant le chargement et badge "Coup de cœur"
    private var affiche: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 240)
            .overlay {
                AsyncImage(url: URL(string: film.affiche)) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        Color(.fondAffiche)
                            .overlay { ProgressView() }
                    }
                }
            }
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: .rayonM))
            .overlay(alignment: .topLeading) {
                if film.estCoupDeCoeur {
                    Label("Coup de cœur", systemImage: "heart.fill")
                        .font(.etiquette)
                        .foregroundStyle(Color(.fondText))
                        .padding(.horizontal, .espace2)
                        .padding(.vertical, .espace1)
                        .background(Color(.fondAffiche), in: Capsule())
                        .padding(.espace2)
                }
            }
    }
}

#Preview {
    FilmCardView(
        film: Film(
            titre: "Un bon petit soldat", genre: "Drame", duree: 103,
            synopsis: "",
            affiche: "https://cinemedia.cine.digital/medias/1/25/25bcc25a-12fe-4f48-82fe-e1309e6d282c.jpeg",
            realisateur: "Stéphane Brizé",
            bandeAnnonce: "https://cinemedia.cine.digital/medias/1/12/1292b5e5-da7a-44ff-8bdd-ffd8e0a7e401.mp4",
            estArtEtEssai: true, estCoupDeCoeur: true
        ),
        sallesTexte: "2 salles près de vous"
    )
    .frame(width: 180)
    .padding()
    .background(Color(.fondEcran))
}
