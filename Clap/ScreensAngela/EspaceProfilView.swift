//
//  EspaceProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//

import SwiftUI
import SwiftData

struct EspaceProfilView: View {
    
    @State private var session: SessionViewModel?
    
    var body: some View {
        NavigationStack {
            
            if let profil = session?.profilConnected {

                ProfilView(
                    profilConnected: profil
                )

            } else {

                ConnexionView()
            }
        }  //fin navigation Stack
    }  //fin body
} // fin View

//#Preview {
//    EspaceProfilView()
//}
#Preview("Mode visiteur") {

    EspaceProfilView()
        .environment(SessionViewModel())
        .modelContainer(
            for: Profil.self,
            inMemory: true
        )
}

#Preview("Profil connecté") {

    let session = SessionViewModel()

    let profil = Profil(nom: "TEOTONIO", prenom: "Angela", email: "afpaangela@gmail.com", role: .utilisateur, ville: "Nîmes")
    

    session.ouvrirSession(profil: profil)

    return EspaceProfilView()
        .environment(session)
        .modelContainer(
            for: Profil.self,
            inMemory: true
        )
}
