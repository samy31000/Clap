//
//  CinemaCardView.swift
//  Clap
//
//  Created by Apprenant 100 on 04/12/2026.
//

import SwiftUI

struct CinemaCardView: View {
    let cinema: Cinema
    let distanceKm: Double
    @State private var afficherSeances = false

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            
            NavigationLink {
                ProgramTheaterView(cinema: cinema)
            } label: {
                HStack(alignment: .top, spacing: .espace2) {
                    imageCinema

                    VStack(alignment: .leading, spacing: .espace1) {
                        Text("CINÉMA")
                            .font(.etiquette)
                            .foregroundStyle(.white.opacity(0.65))

                        Text(cinema.nom)
                            .font(.corpsFort)
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        Label(cinema.adresse, systemImage: "mappin.and.ellipse")
                            .font(.sousTitreItalique)
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(2)
                    }

                    Spacer(minLength: .espace2)

                    Text(String(format: "%.1f km", distanceKm).replacingOccurrences(of: ".", with: ","))
                        .font(.sousTitreItalique)
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .buttonStyle(.plain)

            Divider()
                .overlay(.white.opacity(0.15))

            HStack {
                Text("Séances aujourd'hui")
                    .font(.sousTitreItalique)
                    .foregroundStyle(.white.opacity(0.75))

                Spacer()

                // Ouvre les séances du cinéma
                Button {
                    afficherSeances = true
                } label: {
                    HStack(spacing: .espace2) {
                        Text("Voir")
                            .font(.subheadline.bold())
                        Image(systemName: "arrow.right")
                            .font(.caption.bold())
                    }
                    .foregroundStyle(Color(.fondText))
                    .padding(.horizontal, .espace4)
                    .padding(.vertical, .espace2)
                    .background(.yellow)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.espace4)
        .background(Color.fondRS.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: .rayonM))
        // Ajout : modale des séances d'Allan
        .sheet(isPresented: $afficherSeances) {
            SeanceModalView(cinema: cinema)
        }
    }

    private var imageCinema: some View {
        ZStack {
            RoundedRectangle(cornerRadius: .rayonS)
                .fill(Color(.fondEcran).opacity(0.65))

            if !cinema.image.isEmpty, UIImage(named: cinema.image) != nil {
                Image(cinema.image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "film")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(width: 64, height: 64)
        .clipShape(RoundedRectangle(cornerRadius: .rayonS))
    }
}

#Preview {
    NavigationStack {
        CinemaCardView(cinema: cinemas[0], distanceKm: 0.8)
            .padding()
            .background(Color(.fondEcran))
    }
}
