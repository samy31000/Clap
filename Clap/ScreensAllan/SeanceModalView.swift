//
//  SeanceModalView.swift
//  Clap
//
//  Created by  Ixart on 04/12/2026.
//

import SwiftUI

struct SeanceModalView: View {
    let cinema : Cinema
    

    //je cherche dans le tableau toutes les seance de -> film et(&&) cinema
    func seanceFilm() -> [Seance]{
        seances.filter { seance in
            seance.cinema.id == cinema.id

        }
        
    }
    
    var body: some View {
        
        ZStack{

            Color.fondEcran
                .ignoresSafeArea(.all)
            VStack(spacing: 16) {
                Text(cinema.nom)
                    .font(.largeTitle)
                    .foregroundStyle(Color.fondTextItalique)
                    .padding()


                
                //forEach
                ScrollView{
                    VStack(spacing:16){
                        ForEach(seanceFilm()){ seance in
                            HStack{
                                
                                Text(
                                    seance.debut
                                        .formatted(
                                            date: .abbreviated,
                                            time: .omitted
                                        )
                                )
                                .foregroundStyle(Color.fondTextItalique)
                                
                                Text(seance.horaire)
                                    .foregroundStyle(Color.white)
                                
                                VStack{
                                    Text(seance.version.rawValue)
                                        .foregroundStyle(Color.fondTextItalique)
                                }
                                
                                
                                
                            }//fin hstack
                            Rectangle()
                                .frame(width: 150, height: 1)
                                .foregroundStyle(Color.fondRubrique)
                            
                            
                            
                            
                        }//finvstack
                        
                        
                    }//Fin scrollView
                    
                }//finforach
            }
            .padding()
        }//fin zstack
        
        
    }
}

#Preview {
    SeanceModalView(cinema: cratere)
}
