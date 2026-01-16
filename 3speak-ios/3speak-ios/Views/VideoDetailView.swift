//
//  VideoDetailView.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//

import SwiftUI
import AVKit

struct VideoDetailView: View {
    let video: ThreeSpeakVideo
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        let url = ApiService.shared.resolvePlayableURL(video: video)

        ScrollView {
            VStack(spacing: 0) {

                if let player {
                    VideoPlayer(player: player)
                        .aspectRatio(16/9, contentMode: .fit)
                        .background(Color.black)
                        .onDisappear {
                            player.pause()
                        }
                } else {
                    Color.black
                        .aspectRatio(16/9, contentMode: .fit)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(video.title)
                        .font(.title3)
                        .fontWeight(.semibold)

                    Text("by @\(video.author)")
                        .foregroundColor(.gray)
                        .font(.subheadline)
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
        }
        .onAppear {
            if player == nil {
                print("PLAYING URL:", url.absoluteString)
                player = AVPlayer(url: url)
            }
        }
    }
}
