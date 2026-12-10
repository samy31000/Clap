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
    
    @Environment(LocalisationManager.self) private var localisation
    
    //ATE: Début modification : ajout de l'environnement pour gérer les favoris:
    // MARK: - Gestion des favoris

    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(SessionViewModel.self) private var session
    
    //ATE: fin ajout
    
    @State private var cartePleinEcran = false

    @State private var villas = ""
    


    

    
    //tableau de distance pour le picker
    let distances = [5, 10, 20, 50, 100]
    
    //tableau de filtre
    var cinemasFiltres: [Cinema] {
        var liste = cinemas

        //filtre par la recherche texte
        if !searchText.isEmpty {
            liste = liste.filter { cinema in
                cinema.nom.localizedCaseInsensitiveContains(searchText) ||
                cinema.adresse.localizedCaseInsensitiveContains(searchText)
            }
        }

        //si "Autour de ma position" est actif : garde ceux dans le rayon, du plus proche au plus loin
        if localisation.autourDeMaPosition {
            liste = liste
                .filter { localisation.distanceKm(vers: $0) <= Double(localisation.distance) }
                .sorted { localisation.distanceKm(vers: $0) < localisation.distanceKm(vers: $1) }
        }

        return liste
    }
    
    
    
    

    var body: some View {
        @Bindable var loc = localisation
        
            ZStack{
                Color("fondEcran")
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
                                    .buttonStyle(.plain)

                                }//fin du if searchText
                            }//fin du hsatck
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Color.fondRS.opacity(0.5))
                            .clipShape(Capsule())
                        }//fin rechercheVisible
                        
                        
                        HStack {
                            Image("logo")
                                .resizable()
                                .frame(width: 50, height: 50)
                            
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
                            .buttonStyle(.plain)

                        }
                        
                        
                        
                        
                        //MARK: - Filtres
                        FiltrePositionView(
                            autourDeMaPosition: $loc.autourDeMaPosition,
                            distance: $loc.distance,
                            titre: loc.autourDeMaPosition ? loc.nomLieuActif : "Autour de ma position",
                            onOuvrirCarte: {
                                loc.demanderPositionActuelle()
                                cartePleinEcran = true
                            }
                        )
                        
                       
                        
                        
                        
                        Text("CINÉMAS À PROXIMITÉ")
                            .font(.caption.bold())
                            .foregroundStyle(.fondTextItalique.opacity(0.7))
                            .padding(.top, 6)

                        
                        // list avec foreach avec la var du filtre
                        //ATE: Début modification pour gérer la session et les favoris :
//                        ForEach(cinemasFiltres) { cinema in
//                            NavigationLink {
//
//                                ProgramTheaterView(cinema: cinema)
//                                
//                            } label: {
//                                CarteCinemaUIView(cinema: cinema, carte: Color.fondRS, or: Color.yellow,distanceKm: loc.autourDeMaPosition ? loc
//                                    .distanceKm(vers: cinema) : nil)
//                            }
//                            
//                        }//fin foreach
                        
                        ForEach(cinemasFiltres) { cinema in

                            NavigationLink {

                                ProgramTheaterView(cinema: cinema)

                            } label: {

                                CarteCinemaUIView(
                                    cinema: cinema,
                                    carte: Color.fondRS,
                                    or: Color.fondAffiche,

                                    distanceKm: loc.autourDeMaPosition
                                        ? loc.distanceKm(vers: cinema)
                                        : nil,

                                    estFavori: session.isConnected &&
                                        viewModel.cinemasFavorisIDs.contains(cinema.id),

                                    onToggleFavori: session.isConnected ? {

                                        viewModel.toggleFavoriCinema(
                                            cinema.id,
                                            session: session
                                        )

                                    } : nil
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        
                        //ATE: Fin modification
                        
                
                    }//fin vstack
                }//fin scrollview
                .padding(.horizontal)
                .scrollIndicators(.hidden)//enleve la barr de la scollview

            }//fin zstack
            .sheet(isPresented: $cartePleinEcran) {
                CarteCinemasView(
                    localisation: loc,
                    cinemas: cinemas,
                    ville: $villas,
                    autourDeMaPosition: $loc.autourDeMaPosition,
                    distanceKm: loc.distance,
                    closeMap: {
                        cartePleinEcran = false
                    }
                )
            }
            


            
            
            
        
        

   
        
    }//finbody
    
}//fin thearther view


//ATE: Modification de la Preview
//
//#Preview {
//    NavigationStack {
//        TheatersView()
//    }
//    .environment(LocalisationManager())
//}
#Preview {

    NavigationStack {

        TheatersView()
    }
    .environment(LocalisationManager())
    .environment(FilmsViewModel())
    .environment(SessionViewModel())
}

