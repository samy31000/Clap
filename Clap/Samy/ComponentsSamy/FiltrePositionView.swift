import SwiftUI

// Bouton de lieu ("Autour de ma position" ou nom de ville) + sélecteur de distance en km
struct FiltrePositionView: View {
    @Binding var autourDeMaPosition: Bool
    @Binding var distance: Int
    var titre: String = "Autour de ma position"
    var distances: [Int] = [5, 10, 20, 50, 100]
    var onOuvrirCarte: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            Button {
                autourDeMaPosition = true
                onOuvrirCarte?()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(autourDeMaPosition ? .yellow : .white.opacity(0.5))
                    Text(titre)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }
                .font(.subheadline.italic())
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background {
                    Capsule()
                        .fill(Color.fondRS.opacity(autourDeMaPosition ? 1 : 0.45))
                }
            }
            .buttonStyle(.plain)

            CapsuleDistanceView(
                distance: $distance,
                distances: distances,
                autourDeMaPosition: autourDeMaPosition
            )
        }
    }
}
