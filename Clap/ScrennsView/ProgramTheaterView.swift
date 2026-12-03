//
//  ProgramTheaterView.swift
//  Clap
//
//  Created by  Ixart on 03/12/2026.
//

import SwiftUI

struct ProgramTheaterView: View {
    var body: some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.fondCase)

                VStack(alignment: .leading) {
                    Text("cinéma")
                    Text("Le semaphore")
                }
                .padding(.leading, 15)
                .frame(maxWidth: .infinity, alignment: .leading)

                

            }//fin zstack
            .frame(width: 350, height: 120)
            
            //infos du cinema
            // a mettre ici l'apelle de la vue cardtheaterView
            
            
            
            
            
            
            
            
            
            
            
            
            
            
            
            
        }//fin vstack
       
        
        
            
            
        
        
        
        
        
    }//fin body
}//fin strcut

#Preview {
    ProgramTheaterView()
}
