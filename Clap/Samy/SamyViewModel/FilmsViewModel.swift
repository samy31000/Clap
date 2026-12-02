//
//  FilmsViewModel.swift
//  Clap
//
//  Created by Apprenant 100 on 02/12/2026.
//

import Foundation
import Observation

@Observable
final class FilmsViewModel {

// Données
    private let tousLesFilms: [Film]
    private let toutesLesSeances: [Seance]

    init() {
        tousLesFilms = films
        toutesLesSeances = seances
    }

    
    // Ce que la vue montre
    var filmsAffiches: [Film] { tousLesFilms }

    var compteurTexte: String {
        let nombre = filmsAffiches.count
        return nombre > 1 ? "\(nombre) films" : "\(nombre) film"
    }

    // Nombre de cinémas qui projettent le film
    private func nombreDeSalles(pour film: Film) -> Int {
        Set(toutesLesSeances.filter { $0.film == film }.map { $0.cinema }).count
    }

    // Nil quand il n'a a aucune salle : la vue n'affiche rien du coup
  
    func sallesTexte(pour film: Film) -> String? {
        let nombre = nombreDeSalles(pour: film)
        guard nombre > 0 else { return nil }
        return nombre == 1 ? "1 salle près de vous" : "\(nombre) salles près de vous"
    }
}
