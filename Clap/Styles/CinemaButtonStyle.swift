//
//  CinemaButtonStyle.swift
//  Clap
//
//  Created by Angela TEOTONIO on 02/12/2026.
//

import SwiftUI

struct CinemaButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {

        configuration.label
            .font(.corpsFort)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.fondCommentaire))
            .clipShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .padding()
    }
}
