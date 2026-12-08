//
//  ClapApp.swift
//  Clap
//
//  Created by Apprenant 100 on 01/12/2026.
//

import SwiftUI
import SwiftData

@main
struct ClapApp: App {
    @State private var filmsViewModel = FilmsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: Profil.self)
                .environment(filmsViewModel)
        }
    }
}
