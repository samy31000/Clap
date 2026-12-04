////
////  FilmDetailViewModel.swift
////  Clap
////
////  Created by LAO on 04/12/2026.
////
//
//import Foundation
//
//
//
//import SwiftUI
//import AVKit
//
//
//    @State private var player: AVPlayer?
//    
//    init(pokemenonName: String) {
//        //self.pokemenonName = pokemenonName
//        if let movieLocation = Bundle.main.url(forResource: pokemenonName, withExtension: "mov") {
//            //player : State<Optional<AVPlayer>>
//            _player = State(initialValue: AVPlayer(url: movieLocation))
//        }
//        else {
//            _player = State(initialValue: nil)
//        }
//        
//    }
//    
//    var body: some View {
//        ZStack{
//            Color.black.opacity(0.8)
//                .ignoresSafeArea()
//            
//            if let player /* = player*/ {
//                VideoPlayer(player: player)
//                    .frame(height: 250)
//                    .clipShape(RoundedRectangle(cornerRadius: 16))
//                    .padding()
//                    .onAppear {
//                        // Lance la lecture automatiquement à l'affichage de la vue
//                        player.play()
//                    }
//                    .onDisappear {
//                        // Met en pause la vidéo quand on quitte la vue
//                        player.pause()
//                    }
//            }
//            else {
//                Text("Fichier vidéo introuvable")
//                    .font(.title3)
//                    .foregroundStyle(.white)
//            }
//        }
//    }
//}
//
