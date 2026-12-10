//
//  CapsuleDistanceView.swift
//  Clap
//
//  Created by Apprenant 100 on 04/12/2026.
//

import SwiftUI

struct FilmCardView: View {
    @Environment(FilmsViewModel.self) private var viewModel // AJOUTÉ : accès au view model pour les likes et le seuil à 100
    @Environment(SessionViewModel.self) private var session // AJOUTÉ : vérifie si l'utilisateur est connecté pour autoriser le like

    let film: Film
    let sallesTexte: String?
    var estFavori: Bool = false
    var onToggleFavori: (() -> Void)? = nil

    // Affiche le badge si le film atteint 100 likes (ou s'il est déjà marqué coup de cœur de base)
    private var afficheCoupDeCoeur: Bool {
        film.estCoupDeCoeur || viewModel.estCoupDeCoeur(film)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            affiche

            // MODIFIÉ : titre du film et bouton like alignés sur la même ligne pour économiser de la place
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(film.titre).font(.corpsFort).foregroundStyle(.white).lineLimit(1)

                Spacer(minLength: 4) // AJOUTÉ : pousse le pouce et le compteur tout à droite de la ligne du titre

                // AJOUTÉ : bouton like visible et actif uniquement quand l'utilisateur est connecté
                
                //ATE: Début Modification
//                if session.isConnected {
//                    Button {
//                        viewModel.basculerLike(pour: film, session: session) // incrémente ou retire le like
//                    } label: {
//                        HStack(spacing: 3) {
//                            Image(systemName: viewModel.estLikeParUtilisateur(film) ? "hand.thumbsup.fill" : "hand.thumbsup")
//                            Text("\(viewModel.nombreLikes(pour: film))")
//                        }
//                        .font(.caption.bold())
//                        .foregroundStyle(viewModel.estLikeParUtilisateur(film) ? .yellow : .white.opacity(0.85))
//                    }
//                    .buttonStyle(.plain)
//                }
                // Affichage public des likes
                // Interaction réservée aux utilisateurs connectés

                Button {

                    viewModel.basculerLike(
                        pour: film,
                        session: session
                    )

                } label: {

                    HStack(spacing: 3) {

                        Image(
                            systemName:
                                session.isConnected &&
                                viewModel.estLikeParUtilisateur(film)
                                ? "hand.thumbsup.fill"
                                : "hand.thumbsup"
                        )

                        Text("\(viewModel.nombreLikes(pour: film))")
                    }
                    .font(.caption.bold())
                    .foregroundStyle(
                        session.isConnected &&
                        viewModel.estLikeParUtilisateur(film)
                        ? .fondAffiche
                        : .white.opacity(0.85)
                    )
                }
                .buttonStyle(.plain)
                .disabled(!session.isConnected)
                
                
//ATE : Fin modification
                
            }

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
                AfficheFilmView(reference: film.affiche)
//                { phase in
//                    if let image = phase.image {
//                        image.resizable().scaledToFill()
//                    } else {
//                        Color(.fondAffiche).overlay { ProgressView() }
//                    }
//                }
            }
            .clipped().clipShape(RoundedRectangle(cornerRadius: .rayonM))
            .overlay(alignment: .topLeading) {
                if afficheCoupDeCoeur { // MODIFIÉ : déclenché aussi dès 100 likes via viewModel.estCoupDeCoeur(film)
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
    .environment(FilmsViewModel()) // AJOUTÉ : requis pour la preview avec @Environment(FilmsViewModel.self)
    .environment(SessionViewModel()) // AJOUTÉ : requis pour la preview avec @Environment(SessionViewModel.self)
    .frame(width: 180).padding().background(Color(.fondEcran))
}
