////
////  CritiqueRecompense.swift
////  Clap
////
////  Created by LAO on 07/12/2026.
////
//
import Foundation

struct CritiqueMedia: Identifiable {
    var id = UUID()
    var film: String
    var critique: String
    var media: String
}

let allCritiqueMedias: [CritiqueMedia] = [
    CritiqueMedia(film: "paper", critique: "James Gray fait partie de ces cinéastes chéris par les partisans de la politique des auteurs : ses films ressassent des obsessions et déclinent des motifs au risque d’une répétition qu’il assume parfaitement. Même lorsqu’il s’enfonce dans la jungle ou s’échappe dans les confins du cosmos, son cinéma n’échappe pas au motif de la famille, sa structure fondatrice et ses mécanismes tragiques. Paper Tiger échappe d’autant moins à la règle qu’il semble revenir aux premières amours de sa filmographie, cette trilogie initiale (Little Odessa – The Yards – La nuit nous appartient), en confrontant à nouveau les liens fraternels aux dangers du monde du crime.", media: "On revient avec Paper Tiger à l’inspiration de certains des meilleurs films de James Gray, ceux qui évoquent les bas-fonds de New York, sa pègre de gros et de petits gangsters et trafiquants et ses flics vérolés. L’originalité ici, est de nous montrer la confrontation entre un frère archétype du travailleur, honnête, bon père de famille qui met le doigt par inadvertance dans un sombre trafic de méchants Russes et son frère, ex-flic aux activités un peu troubles. Pour une fois, la violence est juste suggérée ou à peine visible, les dialogues restent feutrés voire sibyllins. Pour autant, le thriller maintient la pression sur le spectateur jusqu’à la fin!.Seul regret, l’affreuse coiffure en choucroute dont on a affublé Scarlet Johansson."),
    CritiqueMedia(film: "toi", critique: "", media: ""),
    CritiqueMedia(film: "soldat", critique: "", media: ""),
    CritiqueMedia(film: "marieClaire", critique: "", media: ""),
    CritiqueMedia(film: "moulin", critique: "", media: ""),
    CritiqueMedia(film: "maman", critique: "", media: ""),
    CritiqueMedia(film: "femme", critique: "", media: ""),
    CritiqueMedia(film: "braves", critique: "", media: ""),
    CritiqueMedia(film: "gradiva", critique: "", media: ""),
    CritiqueMedia(film: "gabin", critique: "", media: "")
]
