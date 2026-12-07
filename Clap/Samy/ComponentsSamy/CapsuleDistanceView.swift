//
//  CapsuleDistanceView.swift
//  Clap
//
//  Created by Apprenant 100 on 04/12/2026.
//

import SwiftUI

// Bouton en capsule pour choisir le rayon de recherche en kilomètres
struct CapsuleDistanceView: View {
    @Binding var distance: Int
    var distances: [Int] = [5, 10, 20, 50, 100]
    var autourDeMaPosition: Bool = true

    var body: some View {
        Menu {
            ForEach(distances, id: \.self) { km in
                Button {
                    distance = km
                } label: {
                    if distance == km {
                        // Symbole validé pour le km déjà selectionné
                        Label("\(km) km", systemImage: "checkmark")
                    } else {
                        Text("\(km) km")
                    }
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text("\(distance) km")
                    .font(.subheadline.italic())
                Image(systemName: "chevron.down")
                    .font(.caption2.bold())
            }
            .foregroundStyle(.white.opacity(autourDeMaPosition ? 1 : 0.5))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background {
                Capsule()
                    .fill(Color.fondRS.opacity(autourDeMaPosition ? 0.45 : 0.2))
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(autourDeMaPosition ? 0.5 : 0.25), lineWidth: 1)
                    }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CapsuleDistanceView(distance: .constant(10))
        .padding()
        .background(Color("fondEcran"))
}
