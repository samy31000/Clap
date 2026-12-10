//
//  FilmDetailsView.swift
//  Clap
//
//  Created by LAO on 01/12/2026.
//

import SwiftUI

struct FilmDetailsView: View {
    @Environment(LocalisationManager.self) private var localisation
    @Environment(FilmsViewModel.self) private var filmsViewModel
    @Environment(SessionViewModel.self) private var session

// Pour le changement d'état concernant le bouton Play de la bande annonce
 @State private var isActive = false
 // J'ai déclaré ici le id du film sélectionné ici
    let film: Film
   // let critiqueMedia: CritiqueMedia
    let nombreSalles = 2
//    (titre: "La Gradiva", genre: "Drame", duree: 95, synopsis: "Un groupe de lycéens français part en voyage scolaire à Naples pour découvrir les ruines de Pompéi et ses corps pétrifiés par le Vésuve. C'est là que le vertige les saisit brutalement. L'un après l'autre, ils se laissent submerger par le désir et la colère jusqu'à s'y abandonner complètement.", affiche: "", realisateur: "Marine Atlan", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/cd/cdf58704-152f-4d13-a096-acdc1b264ead.mp4", estArtEtEssai: true, estCoupDeCoeur: false)
//
    var isHeart: Bool = false

    private var afficheCoupDeCoeur: Bool {
        film.estCoupDeCoeur || filmsViewModel.estCoupDeCoeur(film)
    }

    private var avisDuFilm: CritiqueMedia {
        CritiqueMedia(
            film: film.titre,
            critique: film.critique,
            media: film.critiqueMedia
        )
    }
    
    
    var body: some View {
        
        ZStack {
            Color(.fondEcran)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: .espace6) {
                    
                    // Barre du haut avec badge Coup de cœur à gauche et like + cœur à droite
                    HStack(spacing: .espace4) {
                        if afficheCoupDeCoeur {
                            Label("Coup de cœur", systemImage: "heart.fill")
                                .font(.etiquette)
                                .foregroundStyle(Color(.fondText))
                                .padding(.horizontal, .espace2)
                                .padding(.vertical, .espace1)
                                .background(Color(.fondAffiche), in: Capsule())
                        }

                        Spacer()
                        
                        //ATE : début modif

//                        if session.isConnected {
//                            Button {
//                                filmsViewModel.basculerLike(pour: film, estConnecte: session.isConnected)
//                            } label: {
//                                HStack(spacing: .espace1) {
//                                    Image(systemName: filmsViewModel.estLikeParUtilisateur(film) ? "hand.thumbsup.fill" : "hand.thumbsup")
//                                    Text("\(filmsViewModel.nombreLikes(pour: film))")
//                                }
//                                .font(.sousTitreFort)
//                                .foregroundStyle(filmsViewModel.estLikeParUtilisateur(film) ? .yellow : .white)
//                            }
//                            .buttonStyle(.plain)
//                        }
                        Button {

                            filmsViewModel.basculerLike(
                                pour: film,
                                session: session
                            )

                        } label: {

                            HStack(spacing: .espace1) {

                                Image(
                                    systemName:
                                        session.isConnected &&
                                        filmsViewModel.estLikeParUtilisateur(film)
                                        ? "hand.thumbsup.fill"
                                        : "hand.thumbsup"
                                )

                                Text("\(filmsViewModel.nombreLikes(pour: film))")
                            }
                            .font(.sousTitreFort)
                            .foregroundStyle(
                                session.isConnected &&
                                filmsViewModel.estLikeParUtilisateur(film)
                                ? .fondAffiche
                                : .white
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!session.isConnected)
                        
                        //ATE : fin modif
                        
                        //ATE: Début modification pour gérer les favoris :
                        // Image 1 (ex: SF Symbol)
//                        Image(systemName: "heart")
//                            .font(.title2)
//                            .foregroundStyle(.white)
                        
                        // Gestion des favoris du compte connecté

                        if session.isConnected {

                            Button {

                                filmsViewModel.toggleFavoriFilm(
                                    film.id,
                                    session: session
                                )

                            } label: {

                                Image(
                                    systemName:
                                        filmsViewModel.filmsFavorisIDs.contains(film.id)
                                        ? "heart.fill"
                                        : "heart"
                                )
                                .font(.title2)
                                .foregroundStyle(
                                    filmsViewModel.filmsFavorisIDs.contains(film.id)
                                    ? .red
                                    : .white
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(
                                filmsViewModel.filmsFavorisIDs.contains(film.id)
                                ? "Retirer des favoris"
                                : "Ajouter aux favoris"
                            )
                        }
                        //ATE: Fin modification
                    }
                    
                    // MARK:  première partie haut
                    HStack(alignment: .top, spacing: .espace4) {
                        
                        // Première colenne
                        VStack {
                            // Ici ZStack pour mettre aussi le bouton lecture de la bande annonce du film
                            
                            ZStack {
                                AsyncImage(url: URL(string: film.affiche)) { image in
                                    image.resizable().scaledToFill()
                                }
                                placeholder: {
                                    Color(.fondAffiche).overlay { ProgressView() }
                                }
                                .frame(width: 150, height: 220)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: .rayonM))
                                
                                Button(action: {
                                    // Il faut coder le renvoi vers la bande annonce
                                    isActive.toggle()
                                }) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: .rayonS)
                                            .fill(Color(.fondCommentaire))
                                            .frame(width: 84, height: 40)
                                        HStack(spacing: .espace1) {
                                            Image(systemName: "play.fill")
                                                .foregroundStyle(.white)
                                            Text("Play")
                                                .font(.sousTitreFort)
                                                .foregroundStyle(.white)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }  // fin de la  première colonne
                        
                        //Début de la deuxième colonne
                        VStack(alignment: .leading, spacing: .espace2) {
                            Text(film.titre)
                                .font(.titrePage)
                                .foregroundStyle(.white)
                            
                            Text("\(film.genre) · \(film.dureeTexte)")
                                .font(.sousTitreItalique)
                                .foregroundStyle(Color(.fondTextItalique))

                            HStack(spacing: .espace2) {
                                Text("VOST")
                                    .font(.etiquette)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, .espace2)
                                    .padding(.vertical, .espace1)
                                    .background(Color(.fondCommentaire), in: Capsule())

                                Text("Art et Essai")
                                    .font(.etiquette)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, .espace2)
                                    .padding(.vertical, .espace1)
                                    .background(Color(.fondCommentaire), in: Capsule())
                            }
                            
                            if let texteSalles = filmsViewModel.sallesTexte(
                                pour: film,
                                autourDeMaPosition: localisation.autourDeMaPosition,
                                distanceKm: localisation.distance,
                                localisation: localisation
                            ) {
                                HStack(spacing: .espace1) {
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundStyle(Color(.fondAffiche))
                                    
                                    Text(texteSalles)
                                        .font(.legende)
                                        .foregroundStyle(Color(.fondAffiche))
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            
                            NavigationLink {
                                PageCinemasView(film: film)
                            } label: {
                                Text("Voir les salles")
                                    .font(.corpsFort)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, .espace2)
                                    .background(Color(.fondCommentaire), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .padding(.top, .espace1)
                        }
                    }  //  MARK:  Fin HStack de la première partie haut
                    
                    // MARK:  Deuxième partie Text
                    VStack(alignment: .leading, spacing: .espace2) {
                        Text("SYNOPSIS")
                            .font(.etiquette)
                            .foregroundStyle(Color(.fondAffiche))
                        
                        ZStack {
                            Text(film.synopsis)
                                .font(.sousTitreItalique)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.espace4)
                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: .rayonM))
                    }
                    
                    AvisCritiqueMediaDeuxView(critiqueMedia: avisDuFilm)
                    
                }
                .padding(.horizontal, .espace4)
                .padding(.top, .espace2)
            }
        }
        .sheet(isPresented: $isActive) {
            if let bandeAnnonce = film.bandeAnnonce, let url = URL(string: bandeAnnonce) {
                VideoPlayerView(trailerURL: url)
            }
        }
    }
     
}

#Preview {
    FilmDetailsView(film : Film(titre: "La Gradiva", genre: "Drame", duree: 95, synopsis: "Un groupe de lycéens français part en voyage scolaire à Naples pour découvrir les ruines de Pompéi et ses corps pétrifiés par le Vésuve. C'est là que le vertige les saisit brutalement. L'un après l'autre, ils se laissent submerger par le désir et la colère jusqu'à s'y abandonner complètement.", affiche: "", realisateur: "Marine Atlan", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/cd/cdf58704-152f-4d13-a096-acdc1b264ead.mp4", estArtEtEssai: true, estCoupDeCoeur: false))
        .environment(LocalisationManager())
        .environment(FilmsViewModel())
        .environment(SessionViewModel())
}
