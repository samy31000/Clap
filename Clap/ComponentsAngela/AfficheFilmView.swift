//
//  AfficheFilmView.swift
//  Clap
//
//  Created by Angela TEOTONIO on 09/12/2026.
//


import SwiftUI

struct AfficheFilmView: View {

    // MARK: - Propriétés

    let reference: String

    var contentMode: ContentMode = .fill

    // MARK: - Interface principale

    var body: some View {

        Group {

            if let adresse = try? AfficheFilmService
                .validerURL(reference),

               let url = URL(string: adresse) {

                afficheDistante(url: url)

            } else if let image = AfficheFilmService
                .chargerAffiche(reference: reference) {

                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)

            } else {

                afficheIndisponible
            }
        }
        .clipped()
    }

    // MARK: - Affiche distante

    private func afficheDistante(url: URL) -> some View {

        AsyncImage(url: url) { phase in

            switch phase {

            case .empty:

                ProgressView()
                    .tint(.white)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                    .background(Color.fondCase)

            case .success(let image):

                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)

            case .failure:

                afficheIndisponible

            @unknown default:

                afficheIndisponible
            }
        }
    }

    // MARK: - Affiche indisponible

    private var afficheIndisponible: some View {

        VStack(spacing: 8) {

            Image(systemName: "film")
                .font(.system(size: 30))

            Text("Affiche indisponible")
                .font(.caption)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white.opacity(0.7))
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(Color.fondCase)
    }
}
#Preview {

    HStack(spacing: 16) {

        AfficheFilmView(
            reference: "https://cinemedia.cine.digital/medias/1/f5/f5065bcd-5bb7-4e47-9783-333476d3983d.jpeg"
        )
        .frame(width: 110, height: 156)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))

        AfficheFilmView(
            reference: ""
        )
        .frame(width: 110, height: 156)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .padding()
    .background(Color.fondEcran)
}
