////
////  VideoPlayerView.swift
////  Clap
////
////  Created by LAO on 07/12/2026.
////

import SwiftUI
import AVKit
import YouTubePlayerKit

struct VideoPlayerView: View {

    let trailerURL: URL

    @Environment(\.dismiss) private var dismiss

    @State private var mp4Player: AVPlayer?
    @State private var youtubePlayer: YouTubePlayer?

    // MARK: - Identification du format vidéo

    private var isYouTube: Bool {
        let host = trailerURL.host?.lowercased() ?? ""

        return [
            "youtube.com",
            "www.youtube.com",
            "m.youtube.com",
            "youtu.be",
            "www.youtu.be"
        ].contains(host)
    }

    // MARK: - Interface

    var body: some View {

        ZStack(alignment: .topTrailing) {

            Color.black
                .ignoresSafeArea()

            // Lecteur YouTube
            if let youtubePlayer {

                YouTubePlayerView(youtubePlayer)
                    .ignoresSafeArea()
                    .onReceive(
                        youtubePlayer.playbackStatePublisher
                    ) { state in
                        if state == .ended {
                            closePlayer()
                        }
                    }

            // Lecteur MP4
            } else if let mp4Player {

                VideoPlayer(player: mp4Player)
                    .ignoresSafeArea()

            // Chargement
            } else {

                ProgressView()
                    .tint(.white)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
            }

            // Bouton de fermeture
            Button {
                closePlayer()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(12)
                    .background {
                        Circle()
                            .fill(.black.opacity(0.7))
                    }
            }
            .padding()
            .accessibilityLabel("Fermer la bande-annonce")
        }
        .onAppear {
            preparePlayer()
        }

        // Détection de fin de lecture MP4
        .onReceive(
            NotificationCenter.default.publisher(
                for: AVPlayerItem.didPlayToEndTimeNotification
            )
        ) { notification in

            guard let item = notification.object
                    as? AVPlayerItem,
                  item === mp4Player?.currentItem
            else {
                return
            }

            closePlayer()
        }

        // Libération des lecteurs
        .onDisappear {
            mp4Player?.pause()
            mp4Player?.replaceCurrentItem(with: nil)
            mp4Player = nil

            youtubePlayer = nil
        }
    }

    // MARK: - Initialisation du lecteur

    private func preparePlayer() {

        if isYouTube {

            youtubePlayer = YouTubePlayer(
                source: .init(url: trailerURL),
                parameters: .init(
                    autoPlay: true,
                    showControls: true
                )
            )

        } else {

            let player = AVPlayer(url: trailerURL)
            mp4Player = player
            player.play()
        }
    }

    // MARK: - Fermeture du lecteur

    private func closePlayer() {
        mp4Player?.pause()
        dismiss()
    }
}





// MARK: - Preview YouTube

#Preview("YouTube") {
    VideoPlayerView(
        trailerURL: URL(
            string: "https://www.youtube.com/watch?v=xYnPvtLh8H4"
        )!
    )
}

// MARK: - Preview MP4

#Preview("MP4 Gradiva"){
    VideoPlayerView(trailerURL: URL(string: gradiva.bandeAnnonce!)!)
}
