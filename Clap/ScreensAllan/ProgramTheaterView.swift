//
//  ProgramTheaterView.swift
//  Clap
//
//  Created by  Ixart on 03/12/2026.
//

import SwiftUI

struct ProgramTheaterView: View {
    //recoit cinema
    let cinema : Cinema

    //ATE: Début modification: suppression du bouton pour en faire une gestion du favori:
    //pour le coeur button
//    @State private var ischecking = false
    // MARK: - Gestion des favoris

    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(SessionViewModel.self) private var session

    private var estFavori: Bool {
        session.isConnected &&
            viewModel.cinemasFavorisIDs.contains(cinema.id)
    }
    
    //ATE: fin modification
    
    let colonnes = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    //dans le tableau seances il cherche film et cinéma et retunr une seance optionelle nil si rien
    func seanceDuFilm(film : Film) -> Seance? {
        seances.first{ seance in
            seance.film==film && seance.cinema.id==cinema.id
            
        }
    }
    
    var body: some View {
        ZStack {
            Color("fondEcran").ignoresSafeArea()

            ScrollView{
                VStack(spacing: 20) {

                    // bannière avec la pointe
                    VStack(alignment: .leading) {
                        Text("CINÉMA")
                            .font(.caption.bold())
                            .foregroundStyle(.yellow)
                        Text(cinema.nom)
                            .font(
                                .system(
                                    size: 32,
                                    weight: .regular,
                                    design: .serif
                                )
                            )
                            .foregroundStyle(.white)
                    }
                    .padding()
                    .padding(.trailing, 30)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Banniereflech().fill(Color.fondCase))
                    //clipShape=fenêtre transparente qui coupe une shape deja remplie
                    .clipShape(
                        .rect(topLeadingRadius: 12, bottomLeadingRadius: 12)
                    )

                    
                    // MARK: -SECTION CARD
                    CardProgramtheaterView(cinema: cinema)
                    
                    
                    
                    HStack{
                        Text("À L'AFFICHE CETTE SEMAINE")
                            .foregroundStyle(Color.fondTextItalique)
                        
                        
                        
                        Spacer()
                        //faire la conversion car dans data c'est un string?
                        if let web = cinema.siteWeb, let url = URL(string: web ){
                            
                            Link("Continuer sur le site",destination: url)
                                .foregroundStyle(Color.fondAffiche)
                        }
                        
                        
                        
                    }//Fin
                    
                    // MARK: -SECTION FilmCardView
                    LazyVGrid(columns: colonnes, spacing: 16) {
                        
                        ForEach(films) { film in
                            
                            if let seance = seanceDuFilm(film: film) {
                                
                                NavigationLink {
                                    FilmDetailsView(film: film)
                                    
                                } label: {
                                    FilmCinemaCardView(
                                        film: film,
                                        sallesTexte: "\(seance.version.rawValue) - \(seance.horaire)"
                                    )
                                }
                            }
                        }
                    }
                    

                }//fin vstack
                .padding(.horizontal)

                
                
                
            }//fin scrollview
            
            
        }//fin zstack
        //ATE: Début de remplacement de la toolbar pour gérer les favoris
        
//        .toolbar(){
//            ToolbarItem{
//                //MARK: -1ER BUTTON
//                Button {
//                    ischecking.toggle()
//                } label: {
//                    //comme if else mais en ternaire
//                    Image(systemName: ischecking ?  "heart.fill" : "heart")
//                }
//            }//fin de item1
//        }//fin toolbar
        
        // MARK: - Bouton favori du cinéma

        .toolbar {

            if session.isConnected {

                ToolbarItem(placement: .topBarTrailing) {

                    Button {

                        viewModel.toggleFavoriCinema(
                            cinema.id,
                            session: session
                        )

                    } label: {

                        Image(
                            systemName: estFavori
                                ? "heart.fill"
                                : "heart"
                        )
                        .foregroundStyle(
                            estFavori ? Color.red : Color.black
                        )
                    }
                    .accessibilityLabel(
                        estFavori
                            ? "Retirer des favoris"
                            : "Ajouter aux favoris"
                    )
                }
            }
        }
        //ATE: fin modification de la Toolbar
        
        
        
        
    }//fin body
}//fin strcut

struct Banniereflech: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path
            .move(
                to: CGPoint(x: 0, y: 0)
            )                              // haut gauche
        path
            .addLine(
                to: CGPoint(x: rect.maxX - 40, y: 0)
            )              // haut droite
        path
            .addLine(
                to: CGPoint(x: rect.maxX, y: rect.midY)
            )           // pointe
        path
            .addLine(
                to: CGPoint(x: rect.maxX - 40, y: rect.maxY)
            )      // bas droite
        path
            .addLine(
                to: CGPoint(x: 0, y: rect.maxY)
            )                   // bas gauche
        path.closeSubpath()
        return path
    }
}

//ATE: Modification de la Preview :
//#Preview {
//    NavigationStack{
//        ProgramTheaterView(cinema: manutention)
//        
//    }
//}
#Preview {

    NavigationStack {

        ProgramTheaterView(cinema: manutention)
    }
    .environment(FilmsViewModel())
    .environment(SessionViewModel())
    .environment(LocalisationManager())
}

