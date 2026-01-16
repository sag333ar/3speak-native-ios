//
//  VideoPlayerView.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//
import SwiftUI

import AVKit

struct VideoPlayerView: View {
    let video: ThreeSpeakVideo

    var body: some View {
        VStack(spacing: 0) {
            VideoPlayer(
                player: AVPlayer(url: URL(string: video.videoURL)!)
            )
            .aspectRatio(16/9, contentMode: .fit)

            VStack(alignment: .leading, spacing: 8) {
                Text(video.title)
                    .font(.title3)
                    .fontWeight(.semibold)

                Text("by @\(video.author)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()

            Spacer()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}
