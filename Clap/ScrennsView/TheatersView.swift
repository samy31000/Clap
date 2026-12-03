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

    //pour la barr de recherche
    @State private var searchText = ""
    
    //true-> affiche la barr false-> rien du tout
    @State private var rechercheVisible = false
    
    //pour le keyboard
    @FocusState private var champActif: Bool
    
    //tableau de distance pour le picker
    let distances = [5, 10, 20, 50, 100]
    
    //tableau de filtre
    var cinemasFiltres: [Cinema] {
        //si searchText et vide alors renvoi le tableau cinema
        if searchText.isEmpty {
            return cinemas
        } else {
            //sinon filtre cinemas donc le tableau par le nom (ou||) adresss sans tenir compte des majuscules et accents
            return cinemas.filter { cinema in
                cinema.nom.localizedCaseInsensitiveContains(searchText) ||
                cinema.adresse.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    
    
    

    var body: some View {
        
        NavigationStack{
            ZStack{
                Color("fondEcran")//<-assest
                    .ignoresSafeArea(.all)
                
                
                ScrollView{
                    VStack(alignment:.leading,spacing: 14){
                        
                        //en liens avec le button de recherche- si rechercheVisible et actif alors on voit ce qui a dedans la hstack...
                        if rechercheVisible {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                TextField("", text: $searchText,prompt: Text("Rechercher un cinéma")
                                    .foregroundStyle(.white.opacity(0.6)))
                                .focused($champActif)
                                          
                                
                                // ! inverse de is empty -quand le text nest pas vide alors le  button + searchText = ""
                                if !searchText.isEmpty {
                                    Button {
                                        searchText = ""
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                    }
                                }//fin du if searchText
                            }//fin du hsatck
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Color.fondRS.opacity(0.5))
                            .clipShape(Capsule())
                        }//fin rechercheVisible
                        
                        
                        HStack {
                            Text("Cinémas Art et Essai")
                                .font(
                                    .system(
                                        size: 32,
                                        weight: .regular,
                                        design: .serif
                                    )
                                )
                                .foregroundStyle(.white)

                            Spacer()

                            Button {
                                //liens avec la var bool
                                rechercheVisible.toggle()
                                
                                //! nest pas ->si la barr nest pas visible alors je vide searchText
                                if !rechercheVisible {
                                    searchText = ""
                                }

                            } label: {
                                Image(systemName: "magnifyingglass")
                                    .foregroundStyle(.white)
                                    .font(.system(size: 25))
                            }
                        }
                        
                        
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

                        
                        // list avec foreach avec la var du filtre
                        
                        
                        ForEach(cinemasFiltres) { cinema in
                            NavigationLink {
                                //mettre la nouvelle vue de la personnne qui s'en occupera juste en bas
                                
                                //cinemadetailsView()
                            } label: {
                                CarteCinemaUIView(cinema: cinema, carte: Color.fondRS, or: Color.yellow)
                            }

                            
                            
                        }//fin foreach
                        
                
                    }//fin vstack
                }//fin scrollview
                .padding(.horizontal)
                .scrollIndicators(.hidden)//enleve la barr de la scollview

            }//fin zstack
        


            
            
            
        }//fin navigationstack
        
        

   
        
    }//finbody
    
}//fin thearther view




#Preview {
    TheatersView()
}
