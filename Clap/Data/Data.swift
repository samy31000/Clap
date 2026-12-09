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
    // pour sa vuelenath
    var critique: String = ""
    var critiqueMedia: String = ""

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
    estArtEtEssai: true, estCoupDeCoeur: false,
    critique: "En suivant pendant dix ans ce fils d'une éleveuse de vaches et d’un boucher du Pas-de-Calais, Maxence Voiseux signe une merveille de récit d’initiation et un sublime documentaire. Suivre la trajectoire de Gabin, ce garçon si touchant, tiraillé entre son attachement à sa famille et à son environnement et l’envie de s’en émanciper, il parvient à capter la vie comme rarement et à nous plonger dans ce monde agricole et rural à bout de souffle sans que ce soit pourtant réellement son sujet et sans perdre en universalité.",
    critiqueMedia: "Le flux du temps trouve sa forme grâce à des sursauts affectifs violents qui assurent une densité aux personnages. (...) Par quelques plans picturaux impressionnants, le cinéaste insuffle un souffle épique au paysage de l’Artois. La mélancolie finale naît alors d’une impossible réconciliation entre un individu qui s’empare de son avenir et un territoire qui s’enfonce dans le passé.")

let gradiva = Film(
    titre: "La Gradiva", genre: "Drame", duree: 95,
    synopsis: "Un groupe de lycéens français part en voyage scolaire à Naples pour découvrir les ruines de Pompéi et ses corps pétrifiés par le Vésuve. C'est là que le vertige les saisit brutalement. L'un après l'autre, ils se laissent submerger par le désir et la colère jusqu'à s'y abandonner complètement.",
    affiche: "https://cinemedia.cine.digital/medias/1/be/be6dc464-0c81-4a1d-be12-4c4cec310d50.jpeg",
    realisateur: "Marine Atlan", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/cd/cdf58704-152f-4d13-a096-acdc1b264ead.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false,
    critique: "Y'a comme une étincelle de liberté qui embrase toute cette histoire de jeunesse. Les doutes et les questions pour une virée italienne lumineuse. Finalement la jeunesse reste belle mais son avenir semble tragique...",
    critiqueMedia: "Magnifique premier long-métrage de la réalisatrice Marine Atlan, cette comédie dramatique suit une classe de terminale en combinant réalisme quasi documentaire et romanesque.")

let braves = Film(
    titre: "Les Braves", genre: "Drame historique", duree: 128,
    synopsis: "1916. Première guerre mondiale. Front belge. Pierre vient de rejoindre les troupes, impatient de faire ses preuves. Derrière les lignes, dans l'équipe de ravitaillement en vivres et en matériel, Francis organise des spectacles pour maintenir le moral des soldats. Alors que les combats font rage, chacun tente d'échapper à la brutalité de la guerre, ne serait-ce qu'un instant.",
    affiche: "https://cinemedia.cine.digital/medias/1/76/763634db-680c-450e-8477-8e0d6e5e8de4.jpeg",
    realisateur: "Lukas Dhont", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/b8/b8c3f103-8d1e-4469-bf95-5975679181de.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false,
    critique: "On est à la fois sur le front des tranchées et en arrière des lignes, pas franchement hors d'atteintes mais pas non plus en permission, ces jeunes soldats ne sont pas non plus des combattants dans le sens premier puisque leur mission est avant tout de ramener après le massacre les corps des copains défunts. Les acteurs sont très jeunes, font à peine viril, on perçoit aussitôt une certaine fragilité, une innocence encore palpable alors qu'on devine le carnage tout près.",
    critiqueMedia: "Lukas Dhont filme cette romance avec sa délicatesse habituelle, exploitant pleinement les potentialités dramatiques du contexte guerrier tout en captant l’élan, la joie et l’ivresse des performances. Surtout, il parvient à formuler un geste rare : montrer la guerre comme un levier d’émancipation paradoxal où, entre deux visions d’horreur, ces jeunes hommes entrevoient la possibilité d’une autre manière de vivre ensemble.")

let femme = Film(
    titre: "Une femme aujourd'hui", genre: "Comédie", duree: 123,
    synopsis: "Juliette, 30 ans, semble avoir tout pour elle : un poste prestigieux dans la finance, une belle maison, une vie rythmée par les voyages et les amours de passage. Lorsqu'elle est agressée par un collègue, son monde s'effondre. Juliette s'engage alors sur un nouveau chemin pour redonner un sens à sa vie.",
    affiche: "https://cinemedia.cine.digital/medias/1/64/647d2bd2-1148-4df5-91c6-13bb73a32864.jpeg",
    realisateur: "Robert Guédiguian", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/bc/bc31456c-d046-48e5-beb6-4b313f08533d.mp4",
    estArtEtEssai: true, estCoupDeCoeur: true,
    critique: "Nous avons beaucoup apprécié cette touchante dramatique maîtrisée à la perfection pour nous émouvoir et nous faire prendre conscience de la difficulté de la reconstruction (grâce à l'aidance) entre autres thématiques abordées. Juliette, portée par des sentiments qui la dépassent, exprime bien toute sa difficulté relationnelle et l’importance de ses racines. Comédie menée tambours battants, on compatit au mal-être de cette captivante Marilou Aussilloux (Juliette) aidée par des protagonistes protecteurs comme JP Darroussin, sublime !",
    critiqueMedia: "Robert Guédiguian dresse le portrait émouvant d’une trentenaire travaillant dans la finance dont la vie bascule après une agression, et convoque sa troupe habituelle de comédiens pour mieux dénoncer les illusions du libéralisme.")

let maman = Film(
    titre: "Il faut brûler maman", genre: "Comédie dramatique", duree: 81,
    synopsis: "Dans une famille de croque-morts, deux sœurs et un frère se retrouvent pour les funérailles de leur mère. Le personnel étant en grève, ils doivent accomplir le protocole funéraire par eux-mêmes. Comment s'accorder pour brûler Maman ?",
    affiche: "https://cinemedia.cine.digital/medias/1/c9/c9f97f77-c5d9-485d-86af-41a43019263f.jpeg",
    realisateur: "Albert DUPONTEL", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/15/15c6da1c-2332-40dc-bd1e-94c29f14cd25.mp4",
    estArtEtEssai: true, estCoupDeCoeur: false,
    critique: "Encore un très bel Opus d’Albert Dupontel, réalisé avec beaucoup de finesse, des dialogues écrits comme de la dentelle, mais avec un humour féroce et corrosif.Pourtant le thème était très délicat, la mort d’un être proche, et la réunion des trois enfants de cette mère de famille, et dans ce lieu très insolite, presque un huis-clos, celui d’un commerce de Pompes Funèbres, qui était le Business familial",
    critiqueMedia: "Avec « Il faut brûler maman », [Albert Dupontel] signe une comédie drôlement acide, qui est aussi, paradoxalement, son film le plus optimiste.")

let moulin = Film(
   titre: "Moulin", genre: "Drame", duree: 134,
   synopsis: "Jean Moulin est parachuté en France occupée pour unifier les réseaux de la Résistance, sous l'égide du général de Gaulle. Malgré ses efforts pour rester dans l'ombre, Moulin est trahi puis livré à la Gestapo à Lyon, dirigée par l'impitoyable Klaus Barbie. Torturé sans relâche, il ne cède jamais. Sa détermination silencieuse contribuera à galvaniser les forces de la Résistance et à faire naître un nouvel esprit de combat et de liberté en France…",
   affiche: "https://images.monnaie-services.com/movie_poster/600/FRLXIDH/YUNFORSL.jpg",
   realisateur: "Lászlo Nemes", bandeAnnonce: "https://trailers.imscine.com/ld/bbbc1d2ef825d647d9cbe28e0a88be50a260bcddf416f0e46a04beee18297acfc77a8dc76199abd5e3e64e.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false,
   critique: "C’est, à mes yeux, le meilleur film sur la Résistance depuis L’Armée des ombres. Enfin un gros film Français qui non seulement est captivant bien qu'il y ait peu de surprises et qu'on apprenne peu de choses sur le personnage du résistant, mais là n'est pas l'approche du réalisateur Hongrois. Il filme son 'thriller' quasi comme un film noir ou un film d'horreur. Et c'est là tout l'interet de ce film loin des codes du cinéma Français habituel.",
   critiqueMedia: "De la confrontation entre le résistant et le monstre, le film raconte la manipulation, la séduction, le mensonge et, évidemment, la cruauté portée à son paroxysme. Sans affect, presque sans jugement : comme un abécédaire clinique de l’abject, de la destruction du corps, méthodique.")

let marieClaire = Film(
   titre: "L'Affaire Marie-Claire", genre: "Biopic", duree: 103,
   synopsis: "Novembre 1972. Au tribunal de Bobigny, un procès hors norme secoue la France entière. Marie-Claire Chevalier, 16 ans, est accusée d'avoir avorté illégalement. À la barre, sa mère et toutes les femmes qui l'ont aidée. Leur avocate, Gisèle Halimi, fait un pari fou, insensé : elle leur demande de ne pas plaider coupable. Gisèle va faire ce qui n'a jamais été fait auparavant, elle va accuser et attaquer la loi, au risque de tout perdre. Au nom de toutes.",
   affiche: "https://cinemedia.cine.digital/medias/1/63/63f0c1a4-3f31-4ea0-b140-861ad84ca1bf.jpeg",
   realisateur: "Lauriane Escaffre et Yvo Muller", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/69/69c30eb5-95af-45f2-8b44-d7ff6b756d56.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false,
   critique: "La mise en scène est classique mais efficace, et l’ambiance des années 70 particulièrement bien reconstituée. Le scénario est bien mené, presque comme un thriller, réussissant à maintenir une tension constante alors même que l’on connaît déjà l’histoire et son dénouement. L’interprétation est de qualité. Charlotte Gainsbourg trouve sans doute là un très beau rôle, même si je l’ai parfois trouvée un peu trop tendre pour le personnage. Mais celle qui m’a le plus impressionné, c’est Cécile de France, formidable en mère prête à tout pour défendre sa fille. Grégory Gadebois, Sarah Suco, Florence Loiret-Caille ou encore Marianne Basler, dans le rôle de Simone de Beauvoir, sont tous impeccables.",
   critiqueMedia: "Charlotte Gainsbourg et Cécile de France font revivre ce procès historique dans « L’ Affaire Marie-Claire », premier long-métrage de Lauriane Escaffre et Yvo Muller.")

let soldat = Film(
   titre: "Un bon petit soldat", genre: "Drame", duree: 103,
   synopsis: "Nouvellement embauchée dans le département des Ressources Humaines d'une grande compagnie d'assurances, Carla Moretti doit travailler à réconcilier le bien-être des salariés avec les objectifs de performance de l'entreprise. Jusqu'à ce qu'elle découvre un cas de management toxique dans un des services dont elle a la responsabilité. Entre compromis et compromissions, la ligne de crête sur laquelle elle évolue devient de plus en plus étroite...",
   affiche: "https://cinemedia.cine.digital/medias/1/25/25bcc25a-12fe-4f48-82fe-e1309e6d282c.jpeg",
   realisateur: "Stéphane Brizé", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/12/1292b5e5-da7a-44ff-8bdd-ffd8e0a7e401.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false,
   critique: "Un film sur l’entreprise, ses hypocrisies managériales, le souci de son image sur son marché (les assurances) pour avoir des clients sensibles à une certaine éthique sociale (tout le monde quoi normalement) et aussi capter les meilleurs candidats sortant des grandes écoles qui perpétueront le système. Si vous grattez le verni, ce n’est pas aussi joli que le « politiquement correct » le laisse paraitre.",
   critiqueMedia: "La force du film est de nous faire regarder en face, dans des scènes à l’écriture dense et malicieuse, drôles parfois, glaçantes souvent, la manipulation de ces puissants qui font semblant d’être humains pour mieux dévorer leurs semblables.")

let toi = Film(
   titre: "Ce qui nous mène à toi", genre: "Drame", duree: 96,
   synopsis: "Charlie et Hicham, la trentaine, s'aiment follement mais ne parviennent pas à avoir d'enfant : leur couple est confronté à l'infécondité. Ils entament alors un parcours d'Aide Médicale à la Procréation. Pendant trois ans, entre espoirs et déceptions, ils vont mettre leur amour et leurs corps à l'épreuve, vivre une odyssée qui va les bouleverser…",
   affiche: "https://cinemedia.cine.digital/medias/1/5f/5fe61d37-b0cb-4c28-bb06-828f3cc00223.jpeg",
   realisateur: "Khalil Cherti", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/36/36d846cc-66bf-4f4f-b98e-0f191eefb3cc.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false,
   critique: "La réussite du film repose sur ce bel équilibre qui donne une belle énergie et une grande sincérité à ce récit très documenté sur ce que traversent de nombreux couples en France.",
   critiqueMedia: "Doublement récompensé au Festival du film francophone d'Angoulême, *Ce qui nous mène à toi*, premier long métrage de Khalil Cherti, sort au cinéma ce mercredi. Nina Meurisse et Sofian Khammes vont assurément vous attendrir et vous émouvoir.")

let paper = Film(
   titre: "Paper Tiger", genre: "Drame", duree: 115,
   synopsis: "New York, Queens, 1986. Deux frères que tout oppose s'unissent pour une affaire douteuse liée à la mafia russe. Mais ce qui devait être une opportunité devient un cauchemar, mettant en péril leur famille, leur intégrité, et leur lien fraternel.",
   affiche: "https://cinemedia.cine.digital/medias/1/49/499dddde-78d9-49a3-8321-0e525987ad7b.jpeg",
   realisateur: "James Gray", bandeAnnonce: "https://cinemedia.cine.digital/medias/1/63/63d7a5fa-f094-4f76-8e2b-7f403265b142.mp4",
   estArtEtEssai: true, estCoupDeCoeur: false,
   critique: "James Gray fait partie de ces cinéastes chéris par les partisans de la politique des auteurs : ses films ressassent des obsessions et déclinent des motifs au risque d’une répétition qu’il assume parfaitement. Même lorsqu’il s’enfonce dans la jungle ou s’échappe dans les confins du cosmos, son cinéma n’échappe pas au motif de la famille, sa structure fondatrice et ses mécanismes tragiques. Paper Tiger échappe d’autant moins à la règle qu’il semble revenir aux premières amours de sa filmographie, cette trilogie initiale (Little Odessa – The Yards – La nuit nous appartient), en confrontant à nouveau les liens fraternels aux dangers du monde du crime.",
   critiqueMedia: "On revient avec Paper Tiger à l’inspiration de certains des meilleurs films de James Gray, ceux qui évoquent les bas-fonds de New York, sa pègre de gros et de petits gangsters et trafiquants et ses flics vérolés. L’originalité ici, est de nous montrer la confrontation entre un frère archétype du travailleur, honnête, bon père de famille qui met le doigt par inadvertance dans un sombre trafic de méchants Russes et son frère, ex-flic aux activités un peu troubles. Pour une fois, la violence est juste suggérée ou à peine visible, les dialogues restent feutrés voire sibyllins. Pour autant, le thriller maintient la pression sur le spectateur jusqu’à la fin!.Seul regret, l’affreuse coiffure en choucroute dont on a affublé Scarlet Johansson.")

// Tableau des films 10 ForEach(films) { film in ........ }
let films: [Film] = [
    gabin, gradiva, braves, femme, maman,
    moulin, marieClaire, soldat, toi, paper
]



// MARK: - Cinémas


let manutention = Cinema(
    nom: "Utopia Avignon - Manutention", adresse: "4 Rue des Esc. Sainte-Anne", ville: "Avignon",
    latitude: 43.951642, longitude: 4.809105, image: "cinemamanutention",
    note: 4.6, nombreAvis: 1509, tarifPlein: 7.5, tarifReduit: 5.0,
    siteWeb: "https://www.cinemas-utopia.org/avignon/")

let republique = Cinema(
    nom: "Utopia Avignon - République", adresse: "5 Rue Figuière", ville: "Avignon",
    latitude: 43.947189, longitude: 4.806829, image: "cinemarepubique",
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
    latitude: 43.83473, longitude: 4.356651, image: "cinemasemaphore",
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
