import SwiftUI
import PhotosUI

struct NouveauFilmView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(FilmsViewModel.self) private var viewModel
    @Environment(SessionViewModel.self) private var session
    
    // MARK: - Mode de sélection de l'affiche

    private enum ModeAffiche: String, CaseIterable, Identifiable {

        case url = "Lien URL"

        case phototheque = "Photothèque"

        var id: String { rawValue }
    }
    

    // Champs du formulaire
    @State private var titre = ""
    @State private var dateSortie = Date.now
    @State private var genre = ""
    @State private var duree = ""
    @State private var realisateur = ""
    @State private var synopsis = ""
    @State private var bandeAnnonce = ""
    
    // Gestion des erreurs
    @State private var messageErreurPublication: String? = nil

    // Sélection de l'affiche
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?
    
    // ATE : ajout pour vérifier que l'image effectivement chargée correspond bien à la sélection :
    @State private var photoItemCharge: PhotosPickerItem?
    @State private var urlAfficheValidee: URL?
    
    
    // Gestion de l'affiche en mode URL :
    @State private var modeAffiche: ModeAffiche = .url
    @State private var afficheURL: String = ""
    
    
    // Genres récupérés depuis les films existants
    private var genres: [String] {
        Array(Set(viewModel.tousLesFilms.map(\.genre))).sorted()
    }
    
    // MARK: - Validation de l'URL de l'affiche

    private var urlAffiche: URL? {

        let adresse = afficheURL.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard let url = URL(string: adresse),
              url.scheme?.lowercased() == "https",
              let host = url.host,
              !host.isEmpty else {

            return nil
        }

        return url
    }

    // Titre et réalisateur obligatoires
    private var valide: Bool {
        !titre.trimmingCharacters(in: .whitespaces).isEmpty &&
        !realisateur.trimmingCharacters(in: .whitespaces).isEmpty
        
        //ATE : Ajout code :
        &&

            !genre.isEmpty &&

            afficheValide
        //ATE : fin ajout code
    }

    var body: some View {
        ZStack {
            Color.fondEcran.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Nouveau film").font(.system(size: 32, weight: .bold, design: .serif)).foregroundStyle(.white)
                    Text("Renseignez les informations de votre film").font(.subheadline).italic().foregroundStyle(.white.opacity(0.65))

                    // ajout code pour gérer le mode de l'affiche :
                    choixModeAffiche
                    // fin ajout
                    
                    // Affiche à gauche + titre et date à droite
                    HStack(alignment: .top, spacing: 12) {
                       
                        //modification code pour  gérer l'affichage :
                        
//                        affichePicker
                        
                        selectionAffiche
                        
                        // fin modification code
                        
                        VStack(spacing: 12) {
                            champ("TITRE DU FILM *", "Ex : Mon premier film", $titre)
                            bloc("DATE DE SORTIE *") {
                                DatePicker("", selection: $dateSortie, displayedComponents: .date)
                                    .labelsHidden().colorScheme(.dark)
                            }
                        }
                    }
                    
                    // début ajout code
                    // Saisie de l'URL selon le mode sélectionné

                    if modeAffiche == .url {

                        champAfficheURL
                    }
                    // fin ajout code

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
//code ajouté pour gérer les messages d'erreur
                    if let message = messageErreurPublication {

                        Text(message)
                            .font(.corpsFort)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    // fin ajout code
                    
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
        // ATE : Début modification pour sécuriser le chargement de la photothèque :
        // Charge l'image choisie dans la photothèque
//        .task(id: photoItem) { photoData = try? await photoItem?.loadTransferable(type: Data.self) }
        
        .task(id: photoItem) {

            photoData = nil
            photoItemCharge = nil

            guard let selection = photoItem else {
                return
            }

            do {

                let donnees = try await selection
                    .loadTransferable(type: Data.self)

                guard !Task.isCancelled,
                      photoItem == selection else {
                    return
                }

                guard let donnees,
                      UIImage(data: donnees) != nil else {

                    messageErreurPublication = "Image non valide."
                    return
                }

                photoData = donnees
                photoItemCharge = selection
                messageErreurPublication = nil

            } catch {

                guard !Task.isCancelled,
                      photoItem == selection else {
                    return
                }

                messageErreurPublication =
                    "Impossible de charger l'affiche."
            }
        }
        .onChange(of: afficheURL) {

            urlAfficheValidee = nil
        }
        // ATE : fin modifications
        
    }
    
    // MARK: - Choix du mode de sélection

    private var choixModeAffiche: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("AFFICHE DU FILM *")
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.75))

            Picker("Mode de sélection", selection: $modeAffiche) {

                ForEach(ModeAffiche.allCases) { mode in

                    Text(mode.rawValue)
                        .tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .colorScheme(.dark)
        }
    }
    // MARK: - Saisie de l'URL de l'affiche

    private var champAfficheURL: some View {

        champ(
            "URL DE L'AFFICHE *",
            "https://...",
            $afficheURL
        )
        .keyboardType(.URL)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled(true)
    }
    // MARK: - Aperçu de l'affiche distante

    private var apercuAfficheURL: some View {

        Group {

            if let url = urlAffiche {

                AsyncImage(url: url) { phase in

                    switch phase {

                    case .empty:

                        ProgressView()
                            .tint(.white)

                    case .success(let image):

                        image
                            .resizable()
                            .scaledToFill()
                            .onAppear {

                                if urlAffiche == url {
                                    urlAfficheValidee = url
                                }
                            }

                    case .failure:

                        placeholderAffiche(
                            icone: "exclamationmark.triangle",
                            message: "Image indisponible"
                        )
                        .onAppear {

                            if urlAffiche == url {
                                urlAfficheValidee = nil
                            }
                        }

                    @unknown default:

                        placeholderAffiche(
                            icone: "photo",
                            message: "Affiche"
                        )
                    }
                }

            } else {

                placeholderAffiche(
                    icone: "photo",
                    message: afficheURL.isEmpty
                        ? "Affiche URL"
                        : "URL invalide"
                )
            }
        }
        .frame(width: 110, height: 156)
        .background(Color.black.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(

            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    .white.opacity(0.35),
                    style: StrokeStyle(
                        lineWidth: 1.2,
                        dash: [5]
                    )
                )
        )
    }
    // MARK: - Sélection de l'affiche
    
    @ViewBuilder
    private var selectionAffiche: some View {

        switch modeAffiche {

        case .url:

            apercuAfficheURL

        case .phototheque:

            affichePicker
        }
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
//    private func publier() {
//        let nouveauFilm = Film(
//            titre: titre.trimmingCharacters(in: .whitespaces),
//            genre: genre.isEmpty ? (genres.first ?? "Drame") : genre,
//            duree: Int(duree.filter(\.isNumber)) ?? 90,
//            synopsis: synopsis,
//            affiche: "",
//            dateSortie: dateSortie,
//            realisateur: realisateur.trimmingCharacters(in: .whitespaces),
//            bandeAnnonce: bandeAnnonce.isEmpty ? nil : bandeAnnonce
//        )
//
//        viewModel.ajouterFilm(nouveauFilm)
//        dismiss()
//    }
    

    // MARK: - Publication persistante du film

    @MainActor
    private func publier() {

        messageErreurPublication = nil

        guard valide else {

            messageErreurPublication =
                "Veuillez renseigner les champs obligatoires."

            return
        }

        let titreNormalise = titre.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let realisateurNormalise = realisateur.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // 1. Vérification des doublons dans le catalogue

        let existeDeja = viewModel.tousLesFilms.contains {

            $0.titre.lowercased() == titreNormalise.lowercased() &&

            $0.realisateur.lowercased() ==
                realisateurNormalise.lowercased()
        }

        guard !existeDeja else {

            messageErreurPublication =
                "Ce film existe déjà dans le catalogue."

            return
        }

        var afficheLocaleEnregistree: String?

        do {

            // 2. Vérification des publications persistantes

            let repository = try PublicationFilmContainer
                .shared.creerRepository()

            let publications = try repository
                .recupererPublications()

            guard !publications.contains(where: {

                $0.titre.lowercased() ==
                    titreNormalise.lowercased() &&

                $0.realisateur.lowercased() ==
                    realisateurNormalise.lowercased()

            }) else {

                messageErreurPublication =
                    "Ce film a déjà été publié."

                return
            }

            // 3. Préparation de l'affiche

            let referenceAffiche: String

            switch modeAffiche {

            case .url:

                referenceAffiche = try AfficheFilmService
                    .validerURL(afficheURL)

            case .phototheque:

                guard let photoData else {

                    messageErreurPublication =
                        "Veuillez sélectionner une affiche."

                    return
                }

                referenceAffiche = try AfficheFilmService
                    .enregistrerAffiche(donnees: photoData)

                afficheLocaleEnregistree = referenceAffiche
            }

            // 4. Création du film

            let nouveauFilm = Film(

                titre: titreNormalise,

                genre: genre,

                duree: Int(duree.filter(\.isNumber)) ?? 90,

                synopsis: synopsis,

                affiche: referenceAffiche,

                dateSortie: dateSortie,

                realisateur: realisateurNormalise,

                bandeAnnonce: bandeAnnonce.isEmpty
                    ? nil
                    : bandeAnnonce
            )

            // 5. Enregistrement persistant

            try PublicationFilmService.publier(
                film: nouveauFilm,
                session: session
            )

            // 6. Actualisation du catalogue en mémoire

            viewModel.ajouterFilm(nouveauFilm)

            // 7. Retour au profil

            dismiss()

        } catch {

            // Compensation en cas d'échec de publication

            if let afficheLocaleEnregistree {

                do {

                    try AfficheFilmService.supprimerAffiche(
                        reference: afficheLocaleEnregistree
                    )

                } catch {

                    print(
                        "CLAP : impossible de supprimer l'affiche orpheline."
                    )
                }
            }

            switch error {

            case PublicationFilmService.ErreurPublication
                .utilisateurNonConnecte:

                messageErreurPublication =
                    "Vous devez être connecté pour publier un film."

            case PublicationFilmService.ErreurPublication
                .habilitationInsuffisante:

                messageErreurPublication =
                    "Vous ne disposez pas des habilitations nécessaires."

            default:

                messageErreurPublication =
                    "Impossible d'enregistrer le film."

                print("CLAP : erreur de publication : \(error)")
            }
        }
    }
    
    // MARK: - Affiche de remplacement

    private func placeholderAffiche(
        icone: String,
        message: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icone)
                .font(.system(size: 26))

            Text(message)
                .font(.caption)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white.opacity(0.7))
        .padding(8)
    }
    // MARK: - Validation de l'affiche

    private var afficheValide: Bool {

        switch modeAffiche {

        case .url:

            return urlAffiche != nil &&
                   urlAffiche == urlAfficheValidee

        case .phototheque:

            guard let photoData,
                  let photoItem else {
                return false
            }

            return photoItemCharge == photoItem &&
                   UIImage(data: photoData) != nil
        }
    }
}
//
//#Preview {
//    NouveauFilmView()
//        .environment(FilmsViewModel())
//}
#Preview {

    NavigationStack {

        NouveauFilmView()
    }
    .environment(FilmsViewModel())
    .environment(SessionViewModel())
}
