//
//  SessionViewModel.swift
//  Clap
//
//  Created by Angela TEOTONIO on 02/12/2026.
//
//
import Foundation
import Observation

@MainActor
@Observable

class SessionViewModel {

    private(set) var profilConnected: Profil? = nil

    var isConnected: Bool {

        profilConnected != nil
    }
    init(profilConnected: Profil? = nil) {
        self.profilConnected = profilConnected
    }

    func ouvrirSession(profil: Profil) {

        profilConnected = profil
    }

    func deconnexionUser() {

        profilConnected = nil
    }
}
