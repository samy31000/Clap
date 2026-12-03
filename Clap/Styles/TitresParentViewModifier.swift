//
//  TitresParentViewModifier.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//

import SwiftUI

struct TitresParentViewModifier: ViewModifier {
    
    func body(content: Content) -> some View {

        content
            .font(
                .system(
                    size: 34,
                    weight: .regular,
                    design: .serif
                )
            )
            .foregroundStyle(.white)
            .padding()
    }
}

extension View {

    func titreFieldStyle() -> some View {

        modifier(TitresParentViewModifier())
    }
}
