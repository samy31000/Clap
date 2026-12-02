//
//  FilmDetailsView.swift
//  Clap
//
//  Created by LAO on 01/12/2026.
//

import SwiftUI

struct FilmDetailsView: View {
 //   let film: Film
 //   let film = Film
    var body: some View {
        
        ZStack {
            Color(.fondEcran)
            VStack(alignment: .leading) {
                HStack{
                  
                    Image(systemName: "heart")
                      .clipShape(Circle())
                    
                    Image(systemName: "square.and.arrow.down")
                    .clipShape(Circle())
                }
                
                HStack{
                    VStack{
                        ZStack{
              //              Image("La Gravida")
           //                     .frame(weight: 50, height: 30)
                        }
                    }
                }
                
                Text("SYNOPSIS")
                    .font(.title)
                //     Text(film.description)
                Text("OÙ LE VOIR")
                    .font(.title)
                ZStack{
                    
                    Rectangle()
                      .fill(Color.blue)
                      .frame(width: 320, height: 30)
                      .cornerRadius(10)

                    
                    HStack {
                    Image(systemName: "ticket.perforated")
                        Text("Athénée")
                        Text("0,8 Km")
                }
            }
                ZStack {
                    Rectangle()
                      .fill(Color.blue)
                      .frame(width: 320, height: 30)
                      .cornerRadius(10)
                    HStack{
                        Image(systemName: "ticket.perforated")
                        Text("Le Sémaphore")
                        Text("2,3 Km")
                        
                    }
                }
        }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    FilmDetailsView()
}
