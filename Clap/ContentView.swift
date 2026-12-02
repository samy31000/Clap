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

    var body: some View {
        TabView(selection: $selection) {
            Tab("Films", systemImage: "film",value: 0) {
                Text("Films")
//            enlever le text et MettrelabonneView()

            }
            


            Tab("Cinémas", systemImage: "popcorn",value: 1) {
                TheatersView()
            }


            Tab("Pro", systemImage: "lock", value: 2) {
                Text("Cinémas")
//            enlever le text et MettrelabonneView()

            }
            
            
        }//fin tabview
    }
}

#Preview {
    ContentView()
}
