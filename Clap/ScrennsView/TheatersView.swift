//
//  TheatersView.swift
//  Clap
//
//  Created by  Ixart on 01/12/2026.
//




//question 1: Pour demain demander la couleur de la carte qui ne corespond pas a ce quon na mis dans les assest couleur fond carte #094C7C sur figma reelle(avec pipette) et celle qui est choisi dans les assest nest pas la meme
// 2-->remplacer le sf symbole par une vrai image que jai faudra donné les image des cinema a lenath

//--> revoir la couleur du texte





import SwiftUI

struct TheatersView: View {
    var body: some View {
        
        NavigationStack{
            ScrollView{
                VStack(alignment:.leading,spacing: 14){
                    
                    // Titre
                    Text("Cinémas Art et Essai")
                        .font(
                            .system(size: 32, weight: .regular, design: .serif)
                        )
                        .foregroundStyle(.black)
                    
                    Text("En France")
                        .font(.title3.italic())
                        .foregroundStyle(.black.opacity(0.7))
                    
                    // Filtres
                    HStack(spacing: 10) {

                        // Bloc 1 : icône + texte dans le même fond
                        HStack(spacing: 8) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(.yellow)
                            Text("Autour de ma position")
                                .foregroundStyle(.white)
                        }
                        .font(.subheadline.italic())
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(Capsule().fill(Color(red: 9/255,green:76/255,blue: 124/255)))

                        // Bloc 2 : le bouton « 10 km »
                        Text("10 km ⌄")
                            .font(.subheadline.italic())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .overlay(Capsule().stroke(.white.opacity(0.6)))
                    }//fin hstack
                    
                    Text("CINÉMAS À PROXIMITÉ")
                        .font(.caption.bold())
                        .foregroundStyle(.black.opacity(0.7))
                        .padding(.top, 6)

                    
                    // list for each juste en bas
                    
                    
                    
                    
            

                    
                    
                }//fin vstack

                
                
                
            }//fin scrollview
            
                        
            
            
            
            
            
        }//fin navigationstack

   
        
    }//finbody
    
}//fin thearther view

struct CarteCinema: View {
    let cinema: Cinema
    let carte: Color
    let or: Color
    
   


    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 14) {
                
                //Affiche du film que je dois remplacer par une image d'un cinema
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 9/255, green: 76/255, blue: 124/255))
                    .frame(width: 86, height: 86)
                    .overlay(Image(systemName: "film")
                        .font(.title)
                        .foregroundStyle(.white.opacity(0.7)))
                
                
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack{
                        Text("CINÉMA")
                            .font(.caption.bold())
                            .foregroundStyle(.black.opacity(0.7))
                        Spacer()
                        Text("0.8km")
                            .font(.caption.bold())
                            .italic()
                    }//fin hsatck
                    
                    
                    Text(cinema.nom)
                        .font(.title3.bold())
                        .foregroundStyle(.black)
                    Label(cinema.adresse, systemImage: "mappin")
                        .italic()
                        .foregroundStyle(.black.opacity(0.7))
                }//fin vstack
                
                
            }//fin hstack
            Divider()
                .frame(width: 360, height: 20)
                .foregroundStyle(.gray)
            
            HStack {
                Text("Séances aujourd'hui")
                    .italic()
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                
                Button {
                    //a mettre une action
                } label: {
                    HStack{
                        Text("Voir →")
                            .bold()
                            .foregroundStyle(.black)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 6)
                            .background(Color.yellow)
                            .cornerRadius(20)
                    }//finhstack
                }
            }//fin hstack
            
            
            
            
        }//fin vstack
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(carte))
        
    }//fin body
}//fin struct



#Preview {
    TheatersView()
}

#Preview {
    CarteCinema(cinema: manutention, carte: Color.blue, or: Color.yellow)
}
