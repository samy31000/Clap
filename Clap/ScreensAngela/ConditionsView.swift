//
//  ConditionsView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//

import SwiftUI

enum ModeConditions {
    case consultation
    case acceptation
}


struct ConditionsView: View {
    
    // MARK: - Environnement
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Propriétés
    
    @State private var viewModel = ConditionsViewModel()
    
    var mode: ModeConditions = .consultation
    
    //cette closure sera fournie par la vue appelante : elle retourne un Book pour savoir si l'opération a fonctionné et si on peut fermer le document
    var onAcceptation: () -> Bool = {false}
    
    // MARK: - Vue principale
    
    var body: some View {
        
        NavigationStack {
            
            ZStack {
                
                Color.fondEcran
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    contenuDocument
                    
                    if mode == .acceptation {
                        
                        zoneAcceptation
                    }
                }
            }
            .navigationTitle(mode == .consultation ? "Conditions d'utilisation" : "Acceptation des CGU")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .topBarTrailing) {
                    
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .task {
            viewModel.chargerDocument()
        }
        
    }  //fin du body
    
    // MARK: - Contenu du document
    
    @ViewBuilder
    private var contenuDocument: some View {
        
        if !viewModel.messageErreur.isEmpty {
            
            ContentUnavailableView(
                "Document indisponible",
                systemImage: "doc.badge.exclamationmark",
                description: Text(viewModel.messageErreur)
            )
            .foregroundStyle(.white)
            
        } else if viewModel.contenuDocument.isEmpty {
            
            ProgressView()
                .tint(.white)
            
        } else {
            
            MarkdownDocumentView(
                document: viewModel.contenuDocument
            )
        }
    }
    
    // MARK: - Zone d'acceptation
    
    private var zoneAcceptation: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            Divider()
            
            Toggle(
                "J’accepte les conditions générales d’utilisation.",
                isOn: $viewModel.acceptationCGU
            )
            
            Toggle(
                "J’ai pris connaissance de la politique de confidentialité.",
                isOn: $viewModel.lectureConfidentialite
            )
            Button {
                
                guard viewModel.peutValider else { return }
                
                if onAcceptation() {
                    
                    dismiss()
                }
                
            } label: {
                
                Text("Valider")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(CinemaButtonStyle())
            .disabled(!viewModel.peutValider)
            .opacity(viewModel.peutValider ? 1 : 0.5)
            
        }
        .font(.footnote)
        .foregroundStyle(.white)
        .padding()
    }
    
    
}

// MARK: - Preview


#Preview("Consultation") {
    
    ConditionsView(mode: .consultation)
    
}

#Preview("Acceptation") {
    
    ConditionsView(
        mode: .acceptation,
        onAcceptation: {

            print("Acceptation transmise à la vue appelante")

            return true
        }
    )
}
