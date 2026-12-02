//
//  TheatersView.swift
//  Clap
//
//  Created by  Ixart on 01/12/2026.
//



//->voir si les images sont bien là





import SwiftUI

struct TheatersView: View {
    
    // la distance choisie 10 km au départ
    @State private var distance = 10
    //tableau de distance pour le picker
    let distances = [5, 10, 20, 50, 100]

    var body: some View {
        
        NavigationStack{
            ZStack{
                Color("fondEcran")//<-assest
                    .ignoresSafeArea(.all)
                
                
                ScrollView{
                    VStack(alignment:.leading,spacing: 14){
                        
                        // Titre
                        Text("Cinémas Art et Essai")
                            .font(
                                .system(
                                    size: 32,
                                    weight: .regular,
                                    design: .serif
                                )
                            )
                            .foregroundStyle(.white)
                        
                        Text("En France")
                            .font(.title3.italic())
                            .foregroundStyle(.fondTextItalique.opacity(0.7))
                        
                        // Filtres
                        HStack(spacing: 10) {

                            // Bloc 1 : icône + texte dans le même fond
                            HStack(spacing: 8) {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundStyle(.yellow)
                                Text("Autour de ma position")
                                    .foregroundStyle(.white)
                            }
                            .font(.subheadline.italic())
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(Color.fondRS)
                            )

                            // Bloc 2 : le bouton « 10 km »
                            Menu {
                                Picker("Distance", selection: $distance) {
                                    ForEach(distances, id: \.self) { km in
                                        Text("\(km) km")
                                    }
                                }
                            } label: {
                                Text("\(distance) km ⌄")
                                    .font(.subheadline.italic())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 14).padding(.vertical, 10)
                                    .overlay(Capsule().stroke(.white.opacity(0.6)))
                            }
                            
                            
                            
                            
                        }//fin hstack
                        
                        Text("CINÉMAS À PROXIMITÉ")
                            .font(.caption.bold())
                            .foregroundStyle(.fondTextItalique.opacity(0.7))
                            .padding(.top, 6)

                        
                        // list avec foreach
                        
                        ForEach(cinemas) { cinema in
                            CarteCinemaUIView(
                                cinema: cinema,
                                carte: Color.fondRS,
                                or: Color.yellow
                            )
                        }
                        
                
                    }//fin vstack
                }//fin scrollview
                .padding()

            }//fin zstack
        }//fin navigationstack
        
        //a verifier le button 
        .toolbar{
            ToolbarItem(placement: .topBarTrailing){
                Button {
                    //mettre une action
                } label: {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.white)
                }

            }//fin toolbaritem
        }//fin toolbar

   
        
    }//finbody
    
}//fin thearther view




#Preview {
    TheatersView()
}
