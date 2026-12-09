//
//  AvisCritiqueMediaDeuxView.swift
//  Clap
//
//  Created by LAO on 09/12/2026.
//

import SwiftUI
// Version amélioré de AvisCritiqueMediaView par Gemini. Mais ça ne marche pas comme je le voulais. Les critiques et médias ne correspondent pas à leur film propose. Lr ptoblème de l'avoir coder en 'dur'
struct AvisCritiqueMediaDeuxView: View {
    let critiqueMedia: CritiqueMedia
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AVIS")
                .font(.title2)
                .foregroundStyle(.fondCommentaire)
                .bold()
            
            // S'affiche uniquement s'il y a une critique renseignée
            if !critiqueMedia.critique.isEmpty {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "hands.clap")
                        .foregroundStyle(.white)
                        .padding(.top, 2)
                    
                    ScrollView(.vertical, showsIndicators: true) {
                        Text("Critique : \(critiqueMedia.critique)")
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(12)
                .frame(width: 320, height: 90)
                .background(Color.fondCommentaire)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            // S'affiche uniquement s'il y a un avis média renseigné
            if !critiqueMedia.media.isEmpty {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "movieclapper")
                        .foregroundStyle(.white)
                        .padding(.top, 2)
                    
                    ScrollView(.vertical, showsIndicators: true) {
                        Text("Média : \(critiqueMedia.media)")
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(12)
                .frame(width: 320, height: 90)
                .background(Color.fondCommentaire)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}

#Preview {
    AvisCritiqueMediaDeuxView(critiqueMedia: allCritiqueMedias[0])
}
