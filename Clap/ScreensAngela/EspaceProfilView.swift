//
//  EspaceProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//
import SwiftUI
import SwiftData

struct EspaceProfilView: View {

    // MARK: - Gestion de la session

    @State private var session: SessionViewModel

    // MARK: - Initialisation

    init(profilConnected: Profil? = nil) {

        _session = State(
            initialValue: SessionViewModel(
                profilConnected: profilConnected
            )
        )
    }

    // MARK: - Vue principale

    var body: some View {

        NavigationStack {

            if let profil = session.profilConnected {

                ProfilView(
                    profilConnected: profil
                )

            } else {

                ConnexionView()
            }
        }
        .environment(session)
    }
}

// MARK: - Previews

#Preview("Mode visiteur") {

    EspaceProfilView()
        .modelContainer(
            for: Profil.self,
            inMemory: true
        )
}

#Preview("Profil connecté") {

    let profil = Profil(
        nom: "AVATAR",
        prenom: "Avatar",
        email: "afpaangela@gmail.com",
        role: .utilisateur,
        ville: "Nîmes"
    )

    EspaceProfilView(
        profilConnected: profil
    )
    .modelContainer(
        for: Profil.self,
        inMemory: true
    )
}
