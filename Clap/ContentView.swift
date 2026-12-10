//
//  ContentView.swift
//  Clap
//
//  Created by Apprenant 100 on 01/12/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext) private var context
    //ATE : Ajout de l'environnement FilmsViewModel pour gérer les favoris
    @Environment(FilmsViewModel.self) private var filmsViewModel
    
    @State private var selection: Int = 0
    @State private var localisation = LocalisationManager()
    @State private var session = SessionViewModel()

    var body: some View {
        TabView(selection: $selection) {
            Tab("Films", systemImage: "film",value: 0) {
                PageFilmsView()
            }
            Tab("Cinémas", systemImage: "popcorn",value: 1) {
                NavigationStack{
                    TheatersView()
                }

            }
            //ATE : Modification pour que le cadenas soit déverrouillé quand on est connecté
            Tab(
                "Profil",
                systemImage: session.isConnected ? "lock.open" : "lock",
                value: 2
            ) {
                
//            Tab("Profil", systemImage: "lock", value: 2) {
                NavigationStack {
                    if let profil = session.profilConnected {
                        ProfilView(profilConnected: profil)
                    } else {
                        ConnexionView()
                    }
                }
            }
        }//fin tabview
        .environment(localisation)
        .environment(session)
        //ATE: Ajout pour gérer les interactions sur les vues :
        // MARK: - Synchronisation des interactions utilisateur

        .onChange(
            of: session.profilConnected?.email,
            initial: true
        ) { _, _ in

            filmsViewModel.chargerInteractions(
                session: session
            )
        }
    }
}

#Preview {
    ContentView()
        .environment(FilmsViewModel())
        .modelContainer(for: Profil.self, inMemory: true)
}
