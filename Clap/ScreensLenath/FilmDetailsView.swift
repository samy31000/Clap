//
//  FilmDetailsView.swift
//  Clap
//
//  Created by LAO on 01/12/2026.
//

import SwiftUI

struct FilmDetailsView: View {
// Pour le changement d'état concernant le bouton Play de la bande annonce
 @State private var isActive = false
 // J'ai déclaré ici le id du film sélectionné ici
    let film: Film
   // let critiqueMedia: CritiqueMedia
//    (titre: "La Gradiva", genre: "Drame", duree: 95, synopsis: "Un groupe de lycéens français part en voyage scolaire à Naples pour découvrir les ruines de Pompéi et ses corps pétrifiés par le Vésuve. C'est là que le vertige les saisit brutalement. L'un après l'autre, ils se laissent submerger par le désir et la colère jusqu'à s'y abandonner complètement.", affiche: "", realisateur: "Marine Atlan", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/cd/cdf58704-152f-4d13-a096-acdc1b264ead.mp4", estArtEtEssai: true, estCoupDeCoeur: false)
//    
    var isHeart: Bool = false
    
    
    var body: some View {
        
        ZStack {
            Color(.fondEcran)
                .ignoresSafeArea()
            VStack(alignment: .leading) {
                
                //                HStack {
                //                 //   Spacer()
                //                    if isHeart {
                //
                //                    Image(systemName: "heart")
                //                        .clipShape(Circle())
                //                }
                //                    // téléchargement à gérer
                //                    Image(systemName: "square.and.arrow.down")
                //                    .clipShape(Circle())
                //                } // fin de HStack
                // Barre du haut avec les 2 images alignées à droite
                HStack {
            //        Spacer() // Pousse tout ce qui suit vers la droite
                    
                    // Image 1 (ex: SF Symbol)
                    Image(systemName: "heart")
                        .font(.title2)
                    
                    // Image 2 (ex: SF Symbol ou image de vos Assets)
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                }
       //    .padding(.horizontal, 160) // Marge par rapport au bord droit
     //           .padding(.top, 10)        // Marge par rapport au haut
                
             //   Spacer() // Pousse le HStack tout en haut de l'écran
                
                // Le reste de votre contenu ici...
            
            
            // MARK:  première partie haut
            HStack{
                
                // Première colenne
                VStack{
                    // Ici ZStack pour mettre aussi le bouton lecture de la bande annonce du film
                    
                    ZStack{
                        // Je ne suis pas sûr pour le lien lié à l'image, ou il faut une image de l'affiche du film sélectionné ?
                        // Image( "https://cinemedia.cine.digital/medias/1/f5/f5065bcd-5bb7-4e47-9783-333476d3983d.jpeg")
                        // Image à gérer pour avoir l'affichage
                        AsyncImage(url:
                                    URL(string: film.affiche)
                        ){ image in
                            image.resizable()
                        }
                        placeholder: {
                            ProgressView()
                        }
                        .frame(width: 125, height: 125)
                        
                        
                        //                            AsyncImage(url: URL(string: film.affiche))
                        //                            .frame(width: 180, height: 160)
                        
                        // Téléchagement vidéo à gérer
                        
                        Button(action: {
                            // Il faut coder le renvoi vers la bande annonce
                            isActive.toggle()
                            
                            
                        }) {
                            ZStack{
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.fondCommentaire)
                                    .frame(width: 70, height: 50)
                                HStack{
                                    Image(systemName: "play")
                                        .foregroundStyle(.white)
                                    Text("Play")
                                        .foregroundStyle(.white)
                                    
                                }
                                
                            }
                        }
                        // fin label
                        
                        if isActive {
                            if let url = URL(string: film.bandeAnnonce!) {
                                VideoPlayerView(trailerURL: url)
                            }
                        }
                        
                    }
                }  // fin de la  première colonne
                
                //Début de la deuxième colonne
                
                VStack{
                    Text(film.titre)
                        .foregroundStyle(.white)
                    // Durée dans Data en Int: à revoir (convertir)
                    
                    Text("Drame ° 14h35")
                    HStack{
                        Text("VOST")
                        //                     .clipShape(Capsule())
                            .foregroundStyle(.fondCommentaire)
                            .clipShape(Capsule())
                        Text("Art et Essai")
                            .clipShape(Capsule())
                            .foregroundStyle(.fondCommentaire)
                    }
                    HStack{
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundStyle(.fondAffiche)
                        Text("2 salles près de vous")
                            .foregroundStyle(.fondAffiche)
                        //         .frame(maxWidth: 100, alignment: .leading)
                            .multilineTextAlignment(.leading)
                        
                    }
                    .padding(.horizontal, 16)
                    
                    // Voir les salles, à revoir avec Samy pour NavigationLink
                    NavigationLink {
                        PageCinemasView(film: film)
                            .environment(LocalisationManager())
                    } label: {
                        Text("Voir les salles")
                    }
                    Text("Voir les salles")
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }  //  MARK:  Fin HStack de la première partie haut
            
            
            // MARK:  Deuxième partie Text
            
            
            Text("SYNOPSIS")
                .font(.title2)
            
            ZStack{
                Text(film.synopsis)
                    .frame(width: 300, height: 200)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            }
            //     Text(film.description)
            
            // MARK: Troisième partie
            
            
            //              Text("OÙ LE VOIR")
            //                   .font(.title2)
            //                ZStack{
            //
            //                    Rectangle()
            //                      .fill(Color.fondCommentaire)
            //                .frame(width: 320, height: 30)
            //                  .cornerRadius(10)
            //
            //
            //                    HStack {
            //                  Image(systemName: "ticket.perforated")
            //                        Text("Athénée")
            //                         .foregroundStyle(.white)
            //                        Text("0,8 Km")
            //                }
            //            }
            //                ZStack {
            //                    Rectangle()
            //                      .fill(Color.fondCommentaire)
            //                      .frame(width: 320, height: 30)
            //                      .cornerRadius(10)
            //                    HStack{
            //                        Image(systemName: "ticket.perforated")
            //                        Text("Le Sémaphore")
            //                            .foregroundStyle(.white)
            //                        Text("2,3 Km")
            //
            //                    }
            //                }
            //
            //
            AvisCritiqueMediaView(critiqueMedia: allCritiqueMedias[0])
            
        }
    }
     //    .ignoresSafeArea()
    }
}

//#Preview {
//    FilmDetailsView()
//}
#Preview {
    FilmDetailsView(film : Film(titre: "La Gradiva", genre: "Drame", duree: 95, synopsis: "Un groupe de lycéens français part en voyage scolaire à Naples pour découvrir les ruines de Pompéi et ses corps pétrifiés par le Vésuve. C'est là que le vertige les saisit brutalement. L'un après l'autre, ils se laissent submerger par le désir et la colère jusqu'à s'y abandonner complètement.", affiche: "", realisateur: "Marine Atlan", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/cd/cdf58704-152f-4d13-a096-acdc1b264ead.mp4", estArtEtEssai: true, estCoupDeCoeur: false))
}
