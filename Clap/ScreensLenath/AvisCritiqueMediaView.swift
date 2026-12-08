////
////  AvisProUtilisateurView.swift
////  Clap
////
////  Created by LAO on 07/12/2026.
////
import SwiftUI

struct AvisCritiqueMediaView: View {
    let critiqueMedia: CritiqueMedia
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("AVIS")
                .font(.title2)
                .foregroundStyle(.fondCommentaire)
                .bold()
                    //.padding()
            // Carte Critique avec ScrollView interne calibré sur ~3 lignes
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "hands.clap")
                    .foregroundStyle(.white)
                    .padding(.top, 2) // Aligne l'icône avec la première ligne
                
                ScrollView(.vertical, showsIndicators: true) {
                    Text("Critique : \(critiqueMedia.critique)")
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(12)
            .frame(width: 320, height: 90) // Hauteur calibrée pour afficher ~3 lignes
            .background(Color.fondCommentaire)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            
            // Carte Cinéma
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "movieclapper")                    .foregroundStyle(.white)
                    .padding(.top, 2) // Aligne l'icône avec la première ligne
                
                ScrollView(.vertical, showsIndicators: true) {
                    Text("Média : \(critiqueMedia.media)")
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(12)
            .frame(width: 320, height: 90) // Hauteur calibrée pour afficher ~3 lignes
            .background(Color.fondCommentaire)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

//#Preview {
 //   AvisCritiqueMediaView(critiqueMedia: <#CritiqueMedia#>[0])
//}
    //    Image(systemName: "movieclapper")
//  Image(systemName: "person")
//   Image(systemName: "hands.clap")

#Preview {
    AvisCritiqueMediaView(critiqueMedia: allCritiqueMedias[0])
}
