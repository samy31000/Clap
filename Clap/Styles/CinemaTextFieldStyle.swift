//
//  CinemaTextFieldStyle.swift
//  Clap
//
//  Created by Angela TEOTONIO on 02/12/2026.
//

import SwiftUI

struct CinemaTextFieldStyle: TextFieldStyle {

    func _body(configuration: TextField<Self._Label>) -> some View {

        configuration
            .font(.corpsFort)
            .italic()
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.fondRubrique)
            .clipShape(Capsule())
            .padding()
    }
}
