import SwiftUI

struct FiltrePositionView: View {
    @Binding var autourDeMaPosition: Bool
    @Binding var distance: Int
    var titre: String = "Autour de ma position"
    var distances: [Int] = [5, 10, 20, 50, 100]
    var onOuvrirCarte: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            // Bouton lieu : s'active puis ouvre la carte
            Button {
                autourDeMaPosition = true
                onOuvrirCarte?()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(autourDeMaPosition ? .yellow : .white.opacity(0.5))
                    Text(titre).foregroundStyle(.white).lineLimit(1)
                }
                .font(.subheadline.italic())
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(Capsule().fill(Color.fondRS.opacity(autourDeMaPosition ? 1 : 0.45)))
            }
            .buttonStyle(.plain)

            // Capsule choix de rayon
            CapsuleDistanceView(distance: $distance, distances: distances, autourDeMaPosition: autourDeMaPosition)
        }
    }
}

#Preview {
    struct ApercuFiltrePosition: View {
        @State private var autourDeMaPosition = true
        @State private var distance = 10

        var body: some View {
            FiltrePositionView(autourDeMaPosition: $autourDeMaPosition, distance: $distance)
                .padding()
                .background(Color(.fondEcran))
        }
    }

    return ApercuFiltrePosition()
}
