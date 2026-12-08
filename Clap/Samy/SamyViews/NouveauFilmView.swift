import SwiftUI
import PhotosUI

struct NouveauFilmView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(FilmsViewModel.self) private var viewModel

    // Champs du formulaire
    @State private var titre = ""
    @State private var dateSortie = Date.now
    @State private var genre = ""
    @State private var duree = ""
    @State private var realisateur = ""
    @State private var synopsis = ""
    @State private var bandeAnnonce = ""

    // Sélection de l'affiche
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    // Genres récupérés depuis les films existants
    private var genres: [String] {
        Array(Set(viewModel.tousLesFilms.map(\.genre))).sorted()
    }

    // Titre et réalisateur obligatoires
    private var valide: Bool {
        !titre.trimmingCharacters(in: .whitespaces).isEmpty &&
        !realisateur.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ZStack {
            Color.fondEcran.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Nouveau film").font(.system(size: 32, weight: .bold, design: .serif)).foregroundStyle(.white)
                    Text("Renseignez les informations de votre film").font(.subheadline).italic().foregroundStyle(.white.opacity(0.65))

                    // Affiche à gauche + titre et date à droite
                    HStack(alignment: .top, spacing: 12) {
                        affichePicker
                        VStack(spacing: 12) {
                            champ("TITRE DU FILM *", "Ex : Mon premier film", $titre)
                            bloc("DATE DE SORTIE *") {
                                DatePicker("", selection: $dateSortie, displayedComponents: .date)
                                    .labelsHidden().colorScheme(.dark)
                            }
                        }
                    }

                    // Genre + durée
                    HStack(spacing: 12) {
                        bloc("GENRE *") {
                            Picker("Genre", selection: $genre) {
                                Text("Choisir").tag("")
                                ForEach(genres, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.menu).tint(.white.opacity(0.7))
                        }
                        champ("DURÉE", "120 min", $duree)
                            .keyboardType(.numberPad)
                    }

                    champ("RÉALISATEUR *", "Nom et prénom", $realisateur)

                    // Synopsis limité à 500 caractères
                    bloc("SYNOPSIS") {
                        TextEditor(text: Binding(
                            get: { synopsis },
                            set: { synopsis = String($0.prefix(500)) }
                        ))
                        .scrollContentBackground(.hidden).foregroundStyle(.white).frame(height: 85)

                        Text("\(synopsis.count) / 500").font(.caption2).italic()
                            .foregroundStyle(.white.opacity(0.5)).frame(maxWidth: .infinity, alignment: .trailing)
                    }

                    champ("BANDE-ANNONCE", "Lien vers le fichier .mp4", $bandeAnnonce)
                        .keyboardType(.URL).textInputAutocapitalization(.never)

                    Button("Publier le film") { publier() }
                        .frame(maxWidth: .infinity).buttonStyle(CinemaButtonStyle())
                        .disabled(!valide).opacity(valide ? 1 : 0.5)
                        .padding(.top, 4)

                    Text("* Champs obligatoires").font(.caption).italic()
                        .foregroundStyle(.white.opacity(0.6)).frame(maxWidth: .infinity)
                }
                .padding()
            }
        }
        // Charge l'image choisie dans la photothèque
        .task(id: photoItem) { photoData = try? await photoItem?.loadTransferable(type: Data.self) }
    }

    private var affichePicker: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            Group {
                if let photoData, let image = UIImage(data: photoData) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    VStack(spacing: 6) {
                        Image(systemName: "plus").font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white).padding(8).background(Color.blue).clipShape(Circle())
                        Text("Affiche *").font(.caption.bold()).foregroundStyle(.white)
                        Text("JPG ou PNG").font(.caption2).italic().foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
            .frame(width: 110, height: 156).background(Color.black.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.35), style: StrokeStyle(lineWidth: 1.2, dash: [5])))
        }
    }

    // Carte générique pour garder le même style partout
    private func bloc<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption2.bold()).foregroundStyle(.white.opacity(0.75))
            content()
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.2)).clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.25), lineWidth: 1))
    }

    private func champ(_ label: String, _ placeholder: String, _ texte: Binding<String>) -> some View {
        bloc(label) {
            TextField("", text: texte, prompt: Text(placeholder).foregroundStyle(.white.opacity(0.45)))
                .font(.subheadline).italic().foregroundStyle(.white)
        }
    }

    // Ajoute le film au viewModel partagé puis ferme la vue
    private func publier() {
        let nouveauFilm = Film(
            titre: titre.trimmingCharacters(in: .whitespaces),
            genre: genre.isEmpty ? (genres.first ?? "Drame") : genre,
            duree: Int(duree.filter(\.isNumber)) ?? 90,
            synopsis: synopsis,
            affiche: "",
            dateSortie: dateSortie,
            realisateur: realisateur.trimmingCharacters(in: .whitespaces),
            bandeAnnonce: bandeAnnonce.isEmpty ? nil : bandeAnnonce
        )

        viewModel.ajouterFilm(nouveauFilm)
        dismiss()
    }
}

#Preview {
    NouveauFilmView()
        .environment(FilmsViewModel())
}
