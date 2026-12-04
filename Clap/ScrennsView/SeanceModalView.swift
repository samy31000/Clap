//
//  SeanceModalView.swift
//  Clap
//
//  Created by  Ixart on 04/12/2026.
//

import SwiftUI

struct SeanceModalView: View {
    let cinema : Cinema
    let film : Film
    
    //finir le filtre
//    func seanceFilm :[Seance]{
//        seances.filter
//        
//    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(film.titre)
                .font(.title2.bold())
            Text(cinema.nom)
                .foregroundStyle(.secondary)

                        //mettre un ForEach pour iterer sur les seances d'un cinema
            
            
        }
        .padding()
    }
}

#Preview {
    SeanceModalView(cinema: cratere, film: braves)
}
