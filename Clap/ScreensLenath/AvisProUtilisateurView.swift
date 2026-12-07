//
//  AvisProUtilisateurView.swift
//  Clap
//
//  Created by LAO on 07/12/2026.
//

import SwiftUI

struct AvisProUtilisateurView: View {
    var body: some View {
        
        Text("AVIS ")
            .font(.title2)
        ZStack{
            
            Rectangle()
                .fill(Color.fondCommentaire)
                .frame(width: 320, height: 30)
                .cornerRadius(10)
            
            
            HStack {
                Image(systemName: "ticket.perforated")
                Text("Athénée")
                    .foregroundStyle(.white)
                Text("0,8 Km")
            }
        }
        ZStack {
            Rectangle()
                .fill(Color.fondCommentaire)
                .frame(width: 320, height: 30)
                .cornerRadius(10)
            HStack{
                Image(systemName: "ticket.perforated")
                Text("Le Sémaphore")
                    .foregroundStyle(.white)
                Text("2,3 Km")
                
            }
        }
        
    }
   
}

#Preview {
    AvisProUtilisateurView()
}
