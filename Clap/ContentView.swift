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

    @State private var selection: Int = 0
    @State private var localisation = LocalisationManager()
    @State private var session = SessionViewModel() // AJOUTÉ : session partagée entre les onglets pour vérifier si l'utilisateur est connecté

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
            Tab("Profil", systemImage: "lock", value: 2) {
                NavigationStack { // AJOUTÉ : utilise directement la session partagée sans modifier le fichier EspaceProfilView d'Angela
                    if let profil = session.profilConnected {
                        ProfilView(profilConnected: profil)
                    } else {
                        ConnexionView()
                    }
                }
            }
        }//fin tabview
        .environment(localisation)
        .environment(session) // AJOUTÉ : rend la session accessible dans l'environnement de toute l'app
    }
}

#Preview {
    ContentView()
        .environment(FilmsViewModel())
        .modelContainer(for: Profil.self, inMemory: true)
}
