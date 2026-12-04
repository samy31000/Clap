//
//  Data.swift
//  Clap
//
//  Created by  Ixart on 01/12/2026.
//


import Foundation
import SwiftData



// en rapport au métier du profil
enum RoleProfil: String, CaseIterable, Identifiable, Codable {
    case realisateur = "Réalisateur"
    case producteur = "Producteur"
    case utilisateur = "Utilisateur"
    var id: String { rawValue }
}


// utilisable pour swiftdata
@Model
final class Profil {
    var nom: String
    var prenom: String
    var email: String
    var role: RoleProfil
    var ville: String
    var biographie: String
    var siteOuReseau: String?
    var photo: String = "avatar"
    var identifiantExterne: String?
    var dateCreation: Date
    
    var dateAcceptationCGU: Date?
    var versionCGUAcceptee: String? = nil
    var fournisseur: String
    

    
    
    init(nom: String, prenom: String, email: String, role: RoleProfil, ville: String,
         biographie: String = "", siteOuReseau: String? = nil, photo: String = "avatar",
         identifiantExterne: String? = nil, dateCreation: Date = Date(),
         dateAcceptationCGU: Date? = nil, versionCGUAcceptee: String? = nil,
         fournisseur: String = "local") {
        self.nom = nom
        self.prenom = prenom
        self.email = email
        self.role = role
        self.ville = ville
        self.biographie = biographie
        self.siteOuReseau = siteOuReseau
        self.photo = photo
        self.identifiantExterne = identifiantExterne
        self.dateCreation = dateCreation
        self.dateAcceptationCGU = dateAcceptationCGU
        self.versionCGUAcceptee = versionCGUAcceptee
        self.fournisseur = fournisseur

    }
}

struct Film: Identifiable, Hashable {
    let id = UUID()
    let titre: String
    let genre: String
    let duree: Int
    let synopsis: String
    let affiche: String // lien URL (AsyncImage(url: URL(string: film.affiche)) faut convertir string en url pour avoir accès à l'image 
    var dateSortie: Date? = nil
    let realisateur: String
    var bandeAnnonce: String? = nil
    var estArtEtEssai: Bool = true
    var estCoupDeCoeur: Bool = false

    //transforme minute en heures genre 1H23
    var dureeTexte: String { "\(duree / 60) h \(String(format: "%02d", duree % 60))" }
}

struct Cinema: Identifiable, Hashable {
    let id = UUID()
    let nom: String
    let adresse: String
    let ville: String
    let latitude: Double
    let longitude: Double
    let image: String
    var note: Double? = nil
    var nombreAvis: Int? = nil
    var tarifPlein: Double? = nil
    var tarifReduit: Double? = nil
    var siteWeb: String? = nil
}

enum VersionFilm: String, Hashable {
    case vf = "VF"
    case vost = "VOST"
}

struct Seance: Identifiable, Hashable {
    let id = UUID()
    let film: Film  
    let cinema: Cinema
    let debut: Date
    let version: VersionFilm
    var horaire: String { debut.formatted(date: .omitted, time: .shortened) }// pour l'heure
}




private func date(_ s: String) -> Date {
    let f = DateFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.timeZone = TimeZone(identifier: "Europe/Paris")
    f.dateFormat = "yyyy-MM-dd'T'HH:mm"
    return f.date(from: s) ?? .now
}


//


// MARK: - Films
let gabin = Film(
    titre: "Gabin", genre: "Documentaire", duree: 102,
    synopsis: "Dans le nord de la France, Gabin, le petit dernier de la famille Jourdel, est destiné à reprendre la boucherie de son père. Tiraillé entre loyauté familiale et envies d'échappées, il a d'autres rêves : dresser une vache de concours, devenir éleveur canin, sauver la ferme de sa mère de la faillite. GABIN nous plonge dans la vie de ce jeune garçon, de ses 8 à ses 18 ans.",
    affiche: "https://cinemedia.cine.digital/medias/1/f5/f5065bcd-5bb7-4e47-9783-333476d3983d.jpeg",
    realisateur: "Maxence Voiseux", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/ca/caf36c2c-4c34-4153-a845-cad0a68d1d21.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false)

let gradiva = Film(
    titre: "La Gradiva", genre: "Drame", duree: 95,
    synopsis: "Un groupe de lycéens français part en voyage scolaire à Naples pour découvrir les ruines de Pompéi et ses corps pétrifiés par le Vésuve. C'est là que le vertige les saisit brutalement. L'un après l'autre, ils se laissent submerger par le désir et la colère jusqu'à s'y abandonner complètement.",
    affiche: "https://cinemedia.cine.digital/medias/1/be/be6dc464-0c81-4a1d-be12-4c4cec310d50.jpeg",
    realisateur: "Marine Atlan", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/cd/cdf58704-152f-4d13-a096-acdc1b264ead.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false)

let braves = Film(
    titre: "Les Braves", genre: "Drame historique", duree: 128,
    synopsis: "1916. Première guerre mondiale. Front belge. Pierre vient de rejoindre les troupes, impatient de faire ses preuves. Derrière les lignes, dans l'équipe de ravitaillement en vivres et en matériel, Francis organise des spectacles pour maintenir le moral des soldats. Alors que les combats font rage, chacun tente d'échapper à la brutalité de la guerre, ne serait-ce qu'un instant.",
    affiche: "https://cinemedia.cine.digital/medias/1/76/763634db-680c-450e-8477-8e0d6e5e8de4.jpeg",
    realisateur: "Lukas Dhont", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/b8/b8c3f103-8d1e-4469-bf95-5975679181de.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false)

let femme = Film(
    titre: "Une femme aujourd'hui", genre: "Comédie", duree: 123,
    synopsis: "Juliette, 30 ans, semble avoir tout pour elle : un poste prestigieux dans la finance, une belle maison, une vie rythmée par les voyages et les amours de passage. Lorsqu'elle est agressée par un collègue, son monde s'effondre. Juliette s'engage alors sur un nouveau chemin pour redonner un sens à sa vie.",
    affiche: "https://cinemedia.cine.digital/medias/1/64/647d2bd2-1148-4df5-91c6-13bb73a32864.jpeg",
    realisateur: "Robert Guédiguian", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/bc/bc31456c-d046-48e5-beb6-4b313f08533d.mp4",
    estArtEtEssai: true, estCoupDeCoeur: true)

let maman = Film(
    titre: "Il faut brûler maman", genre: "Comédie dramatique", duree: 81,
    synopsis: "Dans une famille de croque-morts, deux sœurs et un frère se retrouvent pour les funérailles de leur mère. Le personnel étant en grève, ils doivent accomplir le protocole funéraire par eux-mêmes. Comment s'accorder pour brûler Maman ?",
    affiche: "https://cinemedia.cine.digital/medias/1/c9/c9f97f77-c5d9-485d-86af-41a43019263f.jpeg",
    realisateur: "Albert DUPONTEL", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/15/15c6da1c-2332-40dc-bd1e-94c29f14cd25.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false)

let moulin = Film(
   titre: "Moulin", genre: "Drame", duree: 134,
   synopsis: "Jean Moulin est parachuté en France occupée pour unifier les réseaux de la Résistance, sous l'égide du général de Gaulle. Malgré ses efforts pour rester dans l'ombre, Moulin est trahi puis livré à la Gestapo à Lyon, dirigée par l'impitoyable Klaus Barbie. Torturé sans relâche, il ne cède jamais. Sa détermination silencieuse contribuera à galvaniser les forces de la Résistance et à faire naître un nouvel esprit de combat et de liberté en France…",
   affiche: "https://images.monnaie-services.com/movie_poster/600/FRLXIDH/YUNFORSL.jpg",
   realisateur: "Lászlo Nemes", bandeAnnonce: "https://trailers.imscine.com/ld/bbbc1d2ef825d647d9cbe28e0a88be50a260bcddf416f0e46a04beee18297acfc77a8dc76199abd5e3e64e.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false)

let marieClaire = Film(
   titre: "L'Affaire Marie-Claire", genre: "Biopic", duree: 103,
   synopsis: "Novembre 1972. Au tribunal de Bobigny, un procès hors norme secoue la France entière. Marie-Claire Chevalier, 16 ans, est accusée d'avoir avorté illégalement. À la barre, sa mère et toutes les femmes qui l'ont aidée. Leur avocate, Gisèle Halimi, fait un pari fou, insensé : elle leur demande de ne pas plaider coupable. Gisèle va faire ce qui n'a jamais été fait auparavant, elle va accuser et attaquer la loi, au risque de tout perdre. Au nom de toutes.",
   affiche: "https://cinemedia.cine.digital/medias/1/63/63f0c1a4-3f31-4ea0-b140-861ad84ca1bf.jpeg",
   realisateur: "Lauriane Escaffre et Yvo Muller", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/69/69c30eb5-95af-45f2-8b44-d7ff6b756d56.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false)

let soldat = Film(
   titre: "Un bon petit soldat", genre: "Drame", duree: 103,
   synopsis: "Nouvellement embauchée dans le département des Ressources Humaines d'une grande compagnie d'assurances, Carla Moretti doit travailler à réconcilier le bien-être des salariés avec les objectifs de performance de l'entreprise. Jusqu'à ce qu'elle découvre un cas de management toxique dans un des services dont elle a la responsabilité. Entre compromis et compromissions, la ligne de crête sur laquelle elle évolue devient de plus en plus étroite...",
   affiche: "https://cinemedia.cine.digital/medias/1/25/25bcc25a-12fe-4f48-82fe-e1309e6d282c.jpeg",
   realisateur: "Stéphane Brizé", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/12/1292b5e5-da7a-44ff-8bdd-ffd8e0a7e401.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false)

let toi = Film(
   titre: "Ce qui nous mène à toi", genre: "Drame", duree: 96,
   synopsis: "Charlie et Hicham, la trentaine, s'aiment follement mais ne parviennent pas à avoir d'enfant : leur couple est confronté à l'infécondité. Ils entament alors un parcours d'Aide Médicale à la Procréation. Pendant trois ans, entre espoirs et déceptions, ils vont mettre leur amour et leurs corps à l'épreuve, vivre une odyssée qui va les bouleverser…",
   affiche: "https://cinemedia.cine.digital/medias/1/5f/5fe61d37-b0cb-4c28-bb06-828f3cc00223.jpeg",
   realisateur: "Khalil Cherti", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/36/36d846cc-66bf-4f4f-b98e-0f191eefb3cc.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false)

let paper = Film(
   titre: "Paper Tiger", genre: "Drame", duree: 115,
   synopsis: "New York, Queens, 1986. Deux frères que tout oppose s'unissent pour une affaire douteuse liée à la mafia russe. Mais ce qui devait être une opportunité devient un cauchemar, mettant en péril leur famille, leur intégrité, et leur lien fraternel.",
   affiche: "https://cinemedia.cine.digital/medias/1/49/499dddde-78d9-49a3-8321-0e525987ad7b.jpeg",
   realisateur: "James Gray", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/63/63d7a5fa-f094-4f76-8e2b-7f403265b142.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false)

// Tableau des films 10 ForEach(films) { film in ........ }
let films: [Film] = [
    gabin, gradiva, braves, femme, maman,
    moulin, marieClaire, soldat, toi, paper
]


// MARK: - Cinémas


let manutention = Cinema(
    nom: "Utopia Avignon - Manutention", adresse: "4 Rue des Esc. Sainte-Anne", ville: "Avignon",
    latitude: 43.951642, longitude: 4.809105, image: "cinemaManutention",
    note: 4.6, nombreAvis: 1509, tarifPlein: 7.5, tarifReduit: 5.0,
    siteWeb: "https://www.cinemas-utopia.org/avignon/")

let republique = Cinema(
    nom: "Utopia Avignon - République", adresse: "5 Rue Figuière", ville: "Avignon",
    latitude: 43.947189, longitude: 4.806829, image: "cinemaRepublique",
    note: 4.6, nombreAvis: 183, tarifPlein: 7.5, tarifReduit: 5.0,
    siteWeb: "https://www.cinemas-utopia.org/avignon/")

let tournefeuille = Cinema(
    nom: "Utopia Tournefeuille", adresse: "Impasse du Château", ville: "Tournefeuille",
    latitude: 43.581452, longitude: 1.345947, image: "cinematourneFeuille",
    note: 4.6, nombreAvis: 2813,
    tarifPlein: 8.0, tarifReduit: 5.0,
    siteWeb: "https://www.cinemas-utopia.org")

let borderouge = Cinema(
    nom: "Utopia Borderouge", adresse: "59 Avenue Maurice Bourgès-Maunoury", ville: "Toulouse",
    latitude: 43.634012, longitude: 1.451637, image: "cinemaBorderouge",
    note: 4.6, nombreAvis: 765,
    tarifPlein: 8.0, tarifReduit: 5.0,
    siteWeb: "https://www.cinemas-utopia.org")

let semaphore = Cinema(
    nom: "Le Sémaphore", adresse: "25, rue Porte-de-France", ville: "Nîmes",
    latitude: 43.83473, longitude: 4.356651, image: "cinemaSemaphore",
    note: 4.7, nombreAvis: 1362, tarifPlein: 8.0, tarifReduit: 5.5,
    siteWeb: "https://www.cinema-semaphore.fr")

let cratere = Cinema(
    nom: "Le Cratère", adresse: "95 Grande Rue Saint Michel", ville: "Toulouse",
    latitude: 43.592406, longitude: 1.438723, image: "cinemaCratere",
    note: 4.5, nombreAvis: 288,
    tarifPlein: 7.0, tarifReduit: 4.0,
    siteWeb: "https://www.cinemalecratere.fr")

let abc = Cinema(
    nom: "ABC", adresse: "13 rue Saint Bernard", ville: "Toulouse",
    latitude: 43.608985, longitude: 1.443998, image: "cinemaAbc",
    note: 4.6, nombreAvis: 1041,
    tarifPlein: 8.0, tarifReduit: 4.5,
    siteWeb: "https://abc-toulouse.fr")

let diagonal = Cinema(
    nom: "Diagonal-Capitole", adresse: "5, rue de Verdun", ville: "Montpellier",
    latitude: 43.606863, longitude: 3.880948, image: "cinemadagonal",
    note: 4.5, nombreAvis: 1675, tarifPlein: 8.0, tarifReduit: 5.0,
    siteWeb: "http://www.cinediagonal.com")

let utopiaMontpellier = Cinema(
    nom: "Utopia Montpellier", adresse: "5 Avenue du Dr Pezet", ville: "Montpellier",
    latitude: 43.628229, longitude: 3.868362, image: "cinemautopiaMontpellier",
    note: 4.7, nombreAvis: 832, tarifPlein: 7.0, tarifReduit: 4.5,
    siteWeb: "https://www.cinemas-utopia.org")



// Tableau des cinémas : ForEach(cinemas) { cinema in ... }
let cinemas: [Cinema] = [
    manutention, tournefeuille, borderouge, republique,
    semaphore, cratere, abc, diagonal, utopiaMontpellier
]


// MARK: - Séances(55)
let seances: [Seance] = [
    // Manutention
    Seance(film: braves, cinema: manutention, debut: date("2026-11-19T11:45"), version: .vost),
    Seance(film: femme, cinema: manutention, debut: date("2026-11-20T12:00"), version: .vost),
    Seance(film: femme, cinema: manutention, debut: date("2026-11-21T12:00"), version: .vost),
    Seance(film: femme, cinema: manutention, debut: date("2026-11-23T14:10"), version: .vost),
    Seance(film: gabin, cinema: manutention, debut: date("2026-11-19T14:00"), version: .vost),
    Seance(film: gabin, cinema: manutention, debut: date("2026-11-20T20:45"), version: .vost),
    Seance(film: gabin, cinema: manutention, debut: date("2026-11-21T16:20"), version: .vost),
    Seance(film: gabin, cinema: manutention, debut: date("2026-11-22T14:15"), version: .vost),
    Seance(film: gradiva, cinema: manutention, debut: date("2026-11-20T18:00"), version: .vost),
    Seance(film: gradiva, cinema: manutention, debut: date("2026-11-24T19:20"), version: .vost),
    Seance(film: maman, cinema: manutention, debut: date("2026-11-19T13:50"), version: .vost),
    Seance(film: maman, cinema: manutention, debut: date("2026-11-19T18:15"), version: .vost),
    Seance(film: maman, cinema: manutention, debut: date("2026-11-20T12:00"), version: .vost),
    Seance(film: moulin, cinema: manutention, debut: date("2026-12-04T16:00"), version: .vost),
    Seance(film: marieClaire, cinema: manutention, debut: date("2026-12-04T18:30"), version: .vf),
    Seance(film: soldat, cinema: manutention, debut: date("2026-12-05T14:00"), version: .vf),
    Seance(film: toi, cinema: manutention, debut: date("2026-12-05T20:45"), version: .vost),
    Seance(film: paper, cinema: manutention, debut: date("2026-12-06T17:15"), version: .vost),

    // République
    Seance(film: braves, cinema: republique, debut: date("2026-11-20T14:50"), version: .vost),
    Seance(film: femme, cinema: republique, debut: date("2026-11-19T17:00"), version: .vost),
    Seance(film: gradiva, cinema: republique, debut: date("2026-11-23T16:30"), version: .vost),
    Seance(film: gradiva, cinema: republique, debut: date("2026-11-28T12:15"), version: .vost),
    Seance(film: maman, cinema: republique, debut: date("2026-12-06T15:40"), version: .vost),

    // Sémaphore
    Seance(film: gabin, cinema: semaphore, debut: date("2026-12-04T18:30"), version: .vf),
    Seance(film: braves, cinema: semaphore, debut: date("2026-12-04T18:30"), version: .vost),
    Seance(film: gradiva, cinema: semaphore, debut: date("2026-12-04T18:30"), version: .vost),
    Seance(film: soldat, cinema: semaphore, debut: date("2026-12-04T20:45"), version: .vost),
    Seance(film: toi, cinema: semaphore, debut: date("2026-12-04T20:45"), version: .vost),
    Seance(film: maman, cinema: semaphore, debut: date("2026-12-04T21:00"), version: .vf),

    // Tournefeuille
    Seance(film: braves, cinema: tournefeuille, debut: date("2026-11-19T13:30"), version: .vf),
    Seance(film: gabin, cinema: tournefeuille, debut: date("2026-12-04T18:00"), version: .vf),
    Seance(film: gradiva, cinema: tournefeuille, debut: date("2026-12-04T20:30"), version: .vost),
    Seance(film: moulin, cinema: tournefeuille, debut: date("2026-12-05T17:00"), version: .vf),
    Seance(film: femme, cinema: tournefeuille, debut: date("2026-12-05T20:00"), version: .vf),

    // Borderouge
    Seance(film: braves, cinema: borderouge, debut: date("2026-11-19T14:40"), version: .vf),
    Seance(film: maman, cinema: borderouge, debut: date("2026-12-04T19:00"), version: .vf),
    Seance(film: soldat, cinema: borderouge, debut: date("2026-12-04T21:00"), version: .vf),
    Seance(film: toi, cinema: borderouge, debut: date("2026-12-05T16:30"), version: .vost),
    Seance(film: paper, cinema: borderouge, debut: date("2026-12-05T20:45"), version: .vost),

    // Cratère
    Seance(film: moulin, cinema: cratere, debut: date("2026-12-04T18:15"), version: .vost),
    Seance(film: marieClaire, cinema: cratere, debut: date("2026-12-04T20:30"), version: .vf),
    Seance(film: paper, cinema: cratere, debut: date("2026-12-05T19:00"), version: .vost),
    Seance(film: gabin, cinema: cratere, debut: date("2026-12-05T21:00"), version: .vf),

    // ABC
    Seance(film: femme, cinema: abc, debut: date("2026-12-04T17:45"), version: .vost),
    Seance(film: toi, cinema: abc, debut: date("2026-12-04T20:15"), version: .vost),
    Seance(film: soldat, cinema: abc, debut: date("2026-12-05T18:30"), version: .vf),
    Seance(film: braves, cinema: abc, debut: date("2026-12-05T21:00"), version: .vost),

    // Diagonal
    Seance(film: gradiva, cinema: diagonal, debut: date("2026-12-04T16:45"), version: .vost),
    Seance(film: maman, cinema: diagonal, debut: date("2026-12-04T19:30"), version: .vf),
    Seance(film: marieClaire, cinema: diagonal, debut: date("2026-12-05T18:00"), version: .vf),
    Seance(film: paper, cinema: diagonal, debut: date("2026-12-05T20:45"), version: .vost),

    // Utopia Montpellier
    Seance(film: gabin, cinema: utopiaMontpellier, debut: date("2026-12-04T17:30"), version: .vost),
    Seance(film: braves, cinema: utopiaMontpellier, debut: date("2026-12-04T20:00"), version: .vf),
    Seance(film: toi, cinema: utopiaMontpellier, debut: date("2026-12-05T18:45"), version: .vost),
    Seance(film: moulin, cinema: utopiaMontpellier, debut: date("2026-12-05T21:00"), version: .vf),
]
