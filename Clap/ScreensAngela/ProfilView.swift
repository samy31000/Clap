//
//  ProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 01/12/2026.
//

import SwiftUI

struct ProfilView: View {
    let profilConnected: Profil
    
    var body: some View {
        VStack {
            Text("Bonjour")
        }
    }
}

#Preview {
    ProfilView(profilConnected: Profil(nom: "Toto", prenom: "TATA", email: "toto@tata.com", role: .realisateur, ville: "Nimes"))
}
