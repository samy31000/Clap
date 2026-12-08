//
//  CapsuleDistanceView.swift
//  Clap
//
//  Created by Apprenant 100 on 04/12/2026.
//

import SwiftUI

struct CinemaCardView: View {
    let cinema: Cinema
    let distanceKm: Double
    var estFavori: Bool = false
    var onToggleFavori: (() -> Void)? = nil
    @State private var afficherSeances = false

    var body: some View {
        VStack(alignment: .leading, spacing: .espace2) {
            // Bloc principal cliquable : ouvre la page détaillée du cinéma
            NavigationLink { ProgramTheaterView(cinema: cinema) } label: {
                HStack(alignment: .top, spacing: .espace2) {
                    chargerImageCinema()

                    // Infos du cinéma (tag, nom et adresse)
                    VStack(alignment: .leading, spacing: .espace1) {
                        Text("CINÉMA").font(.etiquette).foregroundStyle(.white.opacity(0.65))
                        HStack(spacing: .espace1) {
                            Text(cinema.nom).font(.corpsFort).foregroundStyle(.white).lineLimit(2)
                            if let onToggleFavori {
                                Button(action: onToggleFavori) {
                                    Image(systemName: estFavori ? "heart.fill" : "heart")
                                        .font(.subheadline).foregroundStyle(estFavori ? .red : .white.opacity(0.75))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        Label(cinema.adresse, systemImage: "mappin.and.ellipse")
                            .font(.sousTitreItalique).foregroundStyle(.white.opacity(0.75)).lineLimit(2)
                    }

                    Spacer(minLength: .espace2)

                    // Distance formatée avec une virgule à la place du point
                    Text(String(format: "%.1f km", distanceKm).replacingOccurrences(of: ".", with: ","))
                        .font(.sousTitreItalique).foregroundStyle(.white.opacity(0.8))
                }
            }.buttonStyle(.plain)

            Divider().overlay(.white.opacity(0.15))

            // "Seances aujourd'hui" + bouton jaune qui ouvre les horaires
            HStack {
                Text("Séances aujourd'hui").font(.sousTitreItalique).foregroundStyle(.white.opacity(0.75))
                Spacer()
                Button { afficherSeances = true } label: {
                    HStack(spacing: .espace2) {
                        Text("Voir").font(.subheadline.bold())
                        Image(systemName: "arrow.right").font(.caption.bold())
                    }
                    .foregroundStyle(Color(.fondText)).padding(.horizontal, .espace4).padding(.vertical, .espace2)
                    .background(.yellow).clipShape(Capsule())
                }.buttonStyle(.plain)
            }
        }
        .padding(.espace4).background(Color.fondRS.opacity(0.45)).clipShape(RoundedRectangle(cornerRadius: .rayonM))
        .sheet(isPresented: $afficherSeances) { SeanceModalView(cinema: cinema) }
    }

    // Affiche la photo du cinéma si elle existe, sinon met une icône film par défaut
    @ViewBuilder private func chargerImageCinema() -> some View {
        Group {
            if !cinema.image.isEmpty, let img = UIImage(named: cinema.image) {
                Image(uiImage: img).resizable().scaledToFill()
            } else {
                Image(systemName: "film").font(.title3).foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(width: 64, height: 64).background(Color(.fondEcran).opacity(0.65)).clipShape(RoundedRectangle(cornerRadius: .rayonS))
    }
}

#Preview {
    NavigationStack { CinemaCardView(cinema: cinemas[0], distanceKm: 0.8).padding().background(Color(.fondEcran)) }
}
