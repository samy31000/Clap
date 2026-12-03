//
//  CardProgramtheaterView.swift
//  Clap
//
//  Created by  Ixart on 03/12/2026.
//

import SwiftUI

struct CardProgramtheaterView: View {
    let cinema : Cinema
    
    
    var body: some View {
        
        //infos du cinema
        ZStack {
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.fondCase)
                .frame(width: 400, height: 300)

            
            
            
            VStack{
                
                
                //MARK: -section ADRESSSSSS
                HStack{
                    Image(systemName: "mappin")
                        .foregroundStyle(.white)
                        .frame(width: 35, height: 35)
                        .background(Circle().fill(Color.fondRS))
                    
                    VStack(alignment: .leading){
                        Text("ADRESSE")
                            .font(.body.italic())
                            .foregroundStyle(.fondTextItalique)


                        Text(cinema.adresse)
                            .font(.body.italic())
                            .foregroundStyle(.white)
                    }//FIN VSATCK

                    
                    
                    Spacer()
                    
                    Button {
                        //mettre action
                    } label: {
                        
                        Text("Itinéraire")
                            .foregroundStyle(Color.fondAffiche)
                    }


                }//FIN HSTACK ADRESSE
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                
                //Petit Divider
                Rectangle()
                    .frame(width: 280, height: 1)
                    .foregroundStyle(Color.fondTextItalique)
                
                //MARK: -section AVIS
                HStack() {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.fondAffiche)
                        .frame(width: 35, height: 35)
                        .background(Circle().fill(Color.fondRS))
                    
                    VStack(alignment: .leading){
                        
                        Text("AVIS")
                            .font(.body.italic())
                            .foregroundStyle(.fondTextItalique)

                        
                        
                        //specifier un  chirffre apres la virgule
                        Text("\(cinema.note ?? 0, specifier: "%.1f") sur 5")
                            .font(.body.italic())
                            .foregroundStyle(.white)

                        
                        
                    }//inVstack
                    Spacer()
                    
                    
                    //deballer avec if let faire la conversion text->url
                    if let lien = cinema.siteWeb, let url = URL(string: lien){
                        Link(destination: url) {
                            Text("Lire")
                                .foregroundStyle(Color.fondAffiche)
                        
                        
                        
                        }
                    }
                    
                    
                    
                    
                }//FIN HSATCK AVIS
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                
                
                
                Rectangle()
                    .frame(width: 280, height: 1)
                    .foregroundStyle(Color.fondTextItalique)
                
                //MARK: -section PRIX
                
                HStack() {
                    Image(systemName: "ticket")
                        .foregroundStyle(.white)
                        .frame(width: 35, height: 35)
                        .background(Circle().fill(Color.fondRS))
                    
                    VStack(alignment: .leading){
                        Text("PRIX")
                            .font(.body.italic())
                            .foregroundStyle(.fondTextItalique)
                        
                        HStack{
                            Text("Plein tarif \(cinema.tarifPlein  ?? 0,specifier:"%.1f")€ -")
                                .foregroundStyle(.white)
                            Text("Reduit \(cinema.tarifReduit ?? 0,specifier:"%.1f")€")
                                .foregroundStyle(.white)
                        }//finn hsatck
                    }//inVstack
                    
                    Spacer()
                    
                    
                    
                    
                }//fin hsatck prix
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                
            }//fin vstack
        }//fin zstack
        .frame(maxWidth: .infinity)


    }
}

#Preview {
    CardProgramtheaterView(cinema: semaphore)
}
