////
////  VoirCinemaCapsuleView.swift
////  Clap
////
////  Created by LAO on 08/12/2026.
////
//
//import SwiftUI
//struct VoirCinemaCapsuleView: View {
//  //  let film: Film
//    let critiqueMedia: CritiqueMedia
//    var body: some View {
//        NavigationStack {
//            VStack {
//                NavigationLink {
//                    PageCinemasView() // La vue vers laquelle vous renvoyez
//                } label: {
//                    HStack(spacing: 8) {
//                        Text("Voir Cinémas à proximité")
//                            .font(.title3)
//                            .foregroundStyle(.white)                    }
//                    .font(.headline)
//                    .foregroundStyle(.white)
//                    .padding(.horizontal, 24)
//                    .padding(.vertical, 12)
//                    .background(Color.blue)
//                    .clipShape(.capsule) // <-- Forme en capsule
//                }
//            }
//        }
//    }
//}
//
////#Preview {
////    VoirCinemaCapsuleView(critiqueMedias: CritiqueMedia[0])
////}
////#Preview {
////    VoirCinemaCapsuleView(film: "gradiva", critiqueMedia: CritiqueMedia[8])
////}
//#Preview {
//    VoirCinemaCapsuleView(critiqueMedia: allCritiqueMedias[0])
//}
