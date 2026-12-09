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
            Tab("Profil", systemImage: "lock", value: 2) {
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
    }
}

#Preview {
    ContentView()
        .environment(FilmsViewModel())
        .modelContainer(for: Profil.self, inMemory: true)
}
