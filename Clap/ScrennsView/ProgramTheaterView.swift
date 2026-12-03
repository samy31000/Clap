//
//  ProgramTheaterView.swift
//  Clap
//
//  Created by  Ixart on 03/12/2026.
//

import SwiftUI

struct ProgramTheaterView: View {
    
    let cinema : Cinema
    
    var body: some View {
        ZStack {
            Color("fondEcran").ignoresSafeArea()

            VStack(spacing: 20) {

                // bannière avec la pointe
                VStack(alignment: .leading) {
                    Text("CINÉMA")
                        .font(.caption.bold())
                        .foregroundStyle(.yellow)
                    Text(cinema.nom)
                        .font(.system(size: 32, weight: .regular, design: .serif))
                        .foregroundStyle(.white)
                }
                .padding()
                .padding(.trailing, 30)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Banniereflech().fill(Color.fondCase))

                // infos du cinéma
                CardProgramtheaterView(cinema: cinema)
            }
            .padding(.horizontal)
        }
    }//fin body
}//fin strcut

struct Banniereflech: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))                              // haut gauche
        path.addLine(to: CGPoint(x: rect.maxX - 40, y: 0))              // haut droite
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))           // pointe
        path.addLine(to: CGPoint(x: rect.maxX - 40, y: rect.maxY))      // bas droite
        path.addLine(to: CGPoint(x: 0, y: rect.maxY))                   // bas gauche
        path.closeSubpath()
        return path
    }
}

#Preview {
    ProgramTheaterView(cinema: semaphore)
}
