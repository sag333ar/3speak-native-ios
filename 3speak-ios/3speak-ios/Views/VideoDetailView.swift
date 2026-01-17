//
//  VideoDetailView.swift
//  3speak-ios
//

import SwiftUI
import AVKit

struct VideoDetailView: View {
    let video: ThreeSpeakVideo
    @Environment(\.dismiss) private var dismiss

    @State private var player: AVPlayer?
    @State private var showQualitySheet = false
    @State private var selectedQuality = UserDefaults.playbackQuality

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                ZStack(alignment: .topTrailing) {

                    if let player {
                        VideoPlayer(player: player)
                            .aspectRatio(16/9, contentMode: .fit)
                            .background(Color.black)
                    } else {
                        Color.black
                            .aspectRatio(16/9, contentMode: .fit)
                    }

                    // ⚙️ Gear — always visible, NON-INTERFERING
                    Button {
                        showQualitySheet = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding(.top, 12)
                    .padding(.trailing, 12)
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
                ApiService.shared.resolvePlayableURL(
                    video: video,
                    quality: selectedQuality
                ) { url in
                    DispatchQueue.main.async {
                        let avPlayer = AVPlayer(url: url)
                        avPlayer.play()
                        player = avPlayer
                    }
                }
            }
        }
        .onDisappear {
            player?.pause()
            player = nil
        }
        .sheet(isPresented: $showQualitySheet) {
            qualitySheet
        }
    }

    // MARK: - Quality Sheet (unchanged)

    private var qualitySheet: some View {
        VStack(spacing: 0) {

            Capsule()
                .fill(Color.gray.opacity(0.4))
                .frame(width: 40, height: 5)
                .padding(.top, 8)
                .padding(.bottom, 12)

            Text("Quality")
                .font(.headline)
                .padding(.bottom, 8)

            Divider()

            qualityRow("Auto", .auto)
            qualityRow("SD • 480p", .sd)
            qualityRow("HD • 720p", .md)
            qualityRow("Full HD • 1080p", .hd)

            Spacer()
        }
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.hidden)
    }

    private func qualityRow(_ title: String, _ value: PlaybackQuality) -> some View {
        Button {
            selectedQuality = value
            UserDefaults.playbackQuality = value
            restartPlayer()
            showQualitySheet = false
        } label: {
            HStack {
                Text(title)
                Spacer()
                if selectedQuality == value {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 14)
        }
    }

    private func restartPlayer() {
        player?.pause()
        player = nil

        ApiService.shared.resolvePlayableURL(
            video: video,
            quality: selectedQuality
        ) { url in
            DispatchQueue.main.async {
                let avPlayer = AVPlayer(url: url)
                avPlayer.play()
                player = avPlayer
            }
        }
    }
}
