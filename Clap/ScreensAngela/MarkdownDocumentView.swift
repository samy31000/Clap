//
//  MarkdownDocumentView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 03/12/2026.
//
import SwiftUI

enum MarkdownBlock {

    case ligne(String)
    case tableau([[String]])
}

struct MarkdownDocumentView: View {

    // MARK: - Propriétés

    let document: String

    private var lignes: [String] {
        document.components(separatedBy: .newlines)
    }

    private var blocs: [MarkdownBlock] {

        var resultat: [MarkdownBlock] = []
        var lignesTableau: [String] = []

        for ligne in lignes {

            let texte = ligne.trimmingCharacters(in: .whitespaces)

            if texte.hasPrefix("|") && texte.hasSuffix("|") {

                lignesTableau.append(texte)

            } else {

                if !lignesTableau.isEmpty {

                    resultat.append(
                        .tableau(extraireTableau(lignesTableau))
                    )

                    lignesTableau.removeAll()
                }

                resultat.append(.ligne(ligne))
            }
        }

        if !lignesTableau.isEmpty {

            resultat.append(
                .tableau(extraireTableau(lignesTableau))
            )
        }

        return resultat
    }

    // MARK: - Vue principale

    var body: some View {

        ScrollView {

            LazyVStack(alignment: .leading, spacing: 8) {
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .accessibilityLabel("Logo CLAP")

                ForEach(blocs.indices, id: \.self) { index in

                    switch blocs[index] {

                    case .ligne(let texte):

                        afficherLigne(texte)

                    case .tableau(let cellules):

                        afficherTableau(cellules)
                    }
                }
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding()
        }
        .background(Color.fondEcran)
        .foregroundStyle(.white)
    }

    // MARK: - Interprétation des lignes

    @ViewBuilder
    private func afficherLigne(_ ligne: String) -> some View {

        if ligne.hasPrefix("# ") {

            texteMarkdown(String(ligne.dropFirst(2)))
                .font(.title.bold())
                .foregroundStyle(.fondAffiche)
                .accessibilityAddTraits(.isHeader)

        } else if ligne.hasPrefix("## ") {

            texteMarkdown(String(ligne.dropFirst(3)))
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)

        } else if ligne.hasPrefix("- ") {

            HStack(alignment: .top, spacing: 10) {

                Text("•")

                texteMarkdown(String(ligne.dropFirst(2)))
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
            .font(.body)
            .padding(.leading, 12)

        } else if ligne == "---" {

            Divider()
                .overlay(Color.white.opacity(0.4))
                .padding(.vertical, 8)
            
        } else if ligne.isEmpty {

            Spacer()
                .frame(height: 8)

        } else {

            texteMarkdown(ligne)
                .font(.body)
        }
    }
    // MARK: - Interprétation du texte enrichi

    private func texteMarkdown(_ texte: String) -> Text {

        if let contenu = try? AttributedString(
            markdown: texte,
            options: .init(
                interpretedSyntax:
                    .inlineOnlyPreservingWhitespace
            )
        ) {

            return Text(contenu)

        } else {

            return Text(texte)
        }
    }
    
    // MARK: - Interprétation des tableaux

    private func extraireCellules(_ ligne: String) -> [String] {

        ligne
            .components(separatedBy: "|")
            .dropFirst()
            .dropLast()
            .map {
                $0.trimmingCharacters(in: .whitespaces)
            }
    }
    
    private func estSeparateurTableau(_ ligne: String) -> Bool {

        let cellules = extraireCellules(ligne)

        return !cellules.isEmpty &&
            cellules.allSatisfy { cellule in

                !cellule.isEmpty &&
                cellule.contains("-") &&
                cellule.allSatisfy { caractere in

                    caractere == "-" || caractere == ":"
                }
            }
    }
    
    private func extraireTableau(_ lignesTableau: [String]) -> [[String]] {

        lignesTableau
            .filter { !estSeparateurTableau($0) }
            .map { extraireCellules($0) }
    }

    // MARK: - Affichage des tableaux

    private func afficherTableau(_ tableau: [[String]]) -> some View {

        Grid(
            alignment: .leading,
            horizontalSpacing: 12,
            verticalSpacing: 12
        ) {

            ForEach(tableau.indices, id: \.self) { index in

                GridRow(alignment: .top) {

                    ForEach(tableau[index].indices, id: \.self) { colonne in

                        texteMarkdown(tableau[index][colonne])
                            .font(index == 0 ? .subheadline.bold() : .subheadline)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                    }
                }

                if index != tableau.count - 1 {

                    Divider()
                        .gridCellUnsizedAxes(.horizontal)
                }
            }
        }
        .padding(12)
        .background(Color.fondCase)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
}
#Preview {

    MarkdownDocumentView(
        document: """
        # CLAP
        ## Article 11
        Finalités des traitements
        | Finalité | Base légale |
        | -------- | ----------- |
        | Création du compte | Contrat |
        | Sécurité | Intérêt légitime |
        ## Article 12
        """
    )
}
