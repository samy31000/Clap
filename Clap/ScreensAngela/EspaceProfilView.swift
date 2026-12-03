//
//  EspaceProfilView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//

import SwiftUI

struct EspaceProfilView: View {
    var body: some View {
        NavigationStack {
            NavigationLink {
                ConnexionView()
            } label: {
                Text("Profil")
            }

             
        }
    }
}

#Preview {
    EspaceProfilView()
}
