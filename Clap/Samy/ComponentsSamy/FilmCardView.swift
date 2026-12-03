import SwiftUI

struct FilmCardView: View {
    let film: Film
    let sallesTexte: String?

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            afficheView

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
    }

    private var afficheView: some View {
        AsyncImage(url: URL(string: film.affiche)) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            Color(.fondAffiche)
                .overlay { ProgressView() }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(2/3, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: .rayonM))
    }
}

#Preview {
    FilmCardView(
        film: Film(
            titre: "Un bon petit soldat",
            genre: "Drame",
            duree: 103,
            synopsis: "Nouvellement embauchée dans le département des Ressources Humaines...",
            affiche: "https://cinemedia.cine.digital/medias/1/25/25bcc25a-12fe-4f48-82fe-e1309e6d282c.jpeg",
            realisateur: "Stéphane Brizé",
            bandeAnnonce: "https://cinemedia.cine.digital/medias/1/12/1292b5e5-da7a-44ff-8bdd-ffd8e0a7e401.mp4",
            estArtEtEssai: true,
            estCoupDeCoeur: true
        ),
        sallesTexte: "2 salles près de vous"
    )
    .frame(width: 180)
    .padding()
    .background(Color(.fondEcran))
}
