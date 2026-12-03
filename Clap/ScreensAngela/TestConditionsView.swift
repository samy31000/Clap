//
//  TestConditionsView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//
import SwiftUI

struct TestConditionsView: View {

    // MARK: - Propriétés

    @State private var viewModel = ConditionsViewModel()

    // MARK: - Vue principale

    var body: some View {

        ZStack {

            Color.fondEcran
                .ignoresSafeArea()

            if !viewModel.messageErreur.isEmpty {

                Text(viewModel.messageErreur)
                    .foregroundStyle(.red)

            } else if viewModel.contenuDocument.isEmpty {

                ProgressView()
                    .tint(.white)

            } else {

                MarkdownDocumentView(
                    document: viewModel.contenuDocument
                )
            }
        }
        .task {
            viewModel.chargerDocument()
        }
    }
}

#Preview {
    TestConditionsView()
}
