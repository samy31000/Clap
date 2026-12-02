//
//  ProfilFieldZoneModifier.swift
//  Clap
//
//  Created by Angela TEOTONIO on 02/12/2026.
//

import SwiftUI

struct ProfilFielZonedModifier: ViewModifier {

    func body(content: Content) -> some View {

        content
            .font(.corpsFort)
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .frame(height: 54)
            .frame(maxWidth: .infinity)
            .background(Color.fondRubrique)
            .clipShape(
                RoundedRectangle(cornerRadius: .rayonM)
            )
            .overlay {

                RoundedRectangle(cornerRadius: .rayonM)
                    .strokeBorder(
                        Color.white.opacity(0.35),
                        lineWidth: 1
                    )
            }
    }
}

extension View {

    func cinemaFieldStyle() -> some View {

        modifier(ProfilFielZonedModifier())
    }
}
