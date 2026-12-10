//
//  CarteCinemaUIView.swift
//  Clap
//
//  Created by  Ixart on 02/12/2026.
//

import SwiftUI

struct CarteCinemaUIView: View {
    let cinema: Cinema
    let carte: Color
    let or: Color
    
    //pour la distance
    var distanceKm: Double? = nil
    //ATE: ajout de la gestion des favoris :
    // MARK: - Gestion des favoris

    var estFavori: Bool = false
    var onToggleFavori: (() -> Void)? = nil
    //ATE: fin  ajout
    
    //pourlamodal
    @State private var laModal = false

   


    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 14) {
                
                //Affiche du film que je dois remplacer par une image d'un cinema
                
                
                Image(cinema.image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                
                
//                RoundedRectangle(cornerRadius: 12)
//                    .fill(Color(red: 9/255, green: 76/255, blue: 124/255))
//                    .frame(width: 86, height: 86)
//                    .overlay(Image(systemName: "film")
//                        .font(.title)
//                        .foregroundStyle(.white.opacity(0.7)))
                
                
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack{
                        Text("CINÉMA")
                            .font(.caption.bold())
                            .foregroundStyle(.fondTextItalique.opacity(0.7))
                        Spacer()
                        
                        if let distanceKm {
                            Text("\(distanceKm.formatted(.number.precision(.fractionLength(1)))) km")
                                .foregroundStyle(.fondTextItalique.opacity(0.7))
                                .foregroundStyle(.white)
                                .italic()
                                .bold()
                        }
                        
                            
                        
                    }//fin hsatck
                    
                    //ATE: Début modification pour la gestion des favoris
//                    Text(cinema.nom)
//                        .font(.title3.bold())
//                        .foregroundStyle(.white)
                    // Nom du cinéma et gestion du favori

                    HStack(spacing: .espace2) {

                        Text(cinema.nom)
                            .font(.title3.bold())
                            .foregroundStyle(.white)

                        Spacer(minLength: 0)

                        if let onToggleFavori {

                            Button(action: onToggleFavori) {

                                Image(
                                    systemName: estFavori
                                        ? "heart.fill"
                                        : "heart"
                                )
                                .font(.title3)
                                .foregroundStyle(
                                    estFavori ? Color.red : Color.white
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(
                                estFavori
                                    ? "Retirer des favoris"
                                    : "Ajouter aux favoris"
                            )
                        }
                    }
                    
                    
                    //ATE: fin modification
                    Label(cinema.adresse, systemImage: "mappin")
                        .italic()
                        .foregroundStyle(.fondTextItalique.opacity(0.7))
                }//fin vstack
                
                
            }//fin hstack
            Rectangle()
                .fill(Color.fondTextItalique.opacity(0.5))
                .frame(width: 330, height: 1)                             
            
            HStack {
                Text("Séances aujourd'hui")
                    .italic()
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                
                Button {

                    laModal = true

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
                }//finlabel
                .buttonStyle(.plain)
                .sheet(isPresented: $laModal){
                    SeanceModalView(cinema: cinema)
                }
                .presentationDetents([.medium])
                
            }//fin hstack
            
            
            
            
        }//fin vstack
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(carte))
        
    }//fin body
}

#Preview {
    CarteCinemaUIView(cinema: manutention, carte: Color.fondRS, or: Color.yellow)
}
