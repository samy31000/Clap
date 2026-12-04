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
        VStack(alignment: .leading, spacing: 16) {
            Text(cinema.nom)
                .foregroundStyle(.secondary)
            
            //forEach
            
            ForEach(seanceFilm()){ seance in
                
                HStack{
                    Text(seance.horaire)
                    Text(seance.debut.formatted(date: .abbreviated, time: .omitted))
                    VStack{
                        
                        Text(seance.version.rawValue)
                    }

                    
                }//fin
            }//finforach


            
            
        }
        .padding()
    }
}

#Preview {
    SeanceModalView(cinema: cratere)
}
