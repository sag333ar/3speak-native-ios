//
//  VideoDetailView.swift
//  3speak-ios
//

import SwiftUI
import AVKit

import SwiftUI
import AVKit

struct VideoDetailView: View {
    let author: String
    let permlink: String

    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = VideoDetailViewModel()

    @State private var player: AVPlayer?
    @State private var showQualitySheet = false
    @State private var selectedQuality = UserDefaults.playbackQuality

    var body: some View {
        Group {
            if vm.isLoading {
                ProgressView()
            } else if let video = vm.video {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {

                        // 🎥 Video Player
                        ZStack(alignment: .topTrailing) {
                            VideoPlayer(player: player)
                                .aspectRatio(16/9, contentMode: .fit)
                                .background(Color.black)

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

                        // 📝 Title
                        Text(video.title)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .padding(.horizontal)

                        // 👤 Author row
                        NavigationLink {
                            UserProfileView(username: video.author)
                        } label: {
                            HStack(spacing: 12) {
                                AsyncImage(
                                    url: URL(string: "https://images.hive.blog/u/\(video.author)/avatar")
                                ) { img in
                                    img.resizable()
                                } placeholder: {
                                    Circle().fill(.gray.opacity(0.3))
                                }
                                .frame(width: 36, height: 36)
                                .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("@\(video.author)")
                                        .fontWeight(.medium)

                                    HStack(spacing: 8) {
                                        if let views = video.views {
                                            Text("\(views) views")
                                        }

                                        if let created = video.created {
                                            Text("• \(timeAgo(created))")
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                }

                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                        HStack(spacing: 16) {
                            Label {
                                Text(video.voteCount ?? 0, format: .number)
                            } icon: {
                                Image(systemName: "hand.thumbsup")
                            }

                            Label {
                                Text(video.commentCount ?? 0, format: .number)
                            } icon: {
                                Image(systemName: "bubble.right")
                            }
                        }
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                        // 🏷 Tags
                        if !video.tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    ForEach(video.tags, id: \.self) { tag in
                                        Text("#\(tag)")
                                            .font(.caption)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(Color.blue.opacity(0.15))
                                            .clipShape(Capsule())
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        if !vm.related.isEmpty {
                            Divider().padding(.vertical)

                            Text("Related")
                                .font(.headline)
                                .padding(.horizontal)

                            VStack(spacing: 12) {
                                ForEach(vm.related) { video in
                                    NavigationLink {
                                        VideoDetailView(
                                            author: video.author,
                                            permlink: video.permlink
                                        )
                                    } label: {
                                        RelatedVideoCard(video: video)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                    }
                }
                .onAppear {
                    startPlayer(video)
                }
                .onDisappear {
                    player?.pause()
                    player = nil
                }
            } else {
                Text("Failed to load video")
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                }
            }
        }
        .task {
            await vm.load(author: author, permlink: permlink)
        }
        .sheet(isPresented: $showQualitySheet) {
            qualitySheet
        }
    }

    // MARK: - Player helpers

    private func startPlayer(_ video: ThreeSpeakVideo) {
        guard player == nil else { return }

        ApiService.shared.resolvePlayableURL(
            video: video,
            quality: selectedQuality
        ) { url in
            DispatchQueue.main.async {
                let p = AVPlayer(url: url)
                p.play()
                player = p
            }
        }
    }
    struct UserProfileView: View {
        let username: String

        var body: some View {
            Text("@\(username)")
                .navigationTitle(username)
        }
    }

    func timeAgo(_ date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))
        let minutes = seconds / 60
        let hours = minutes / 60
        let days = hours / 24

        if days > 0 { return "\(days)d ago" }
        if hours > 0 { return "\(hours)h ago" }
        if minutes > 0 { return "\(minutes)m ago" }
        return "just now"
    }


    private func restartPlayer(_ video: ThreeSpeakVideo) {
        player?.pause()
        player = nil
        startPlayer(video)
    }

    // MARK: - Quality Sheet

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
            if let video = vm.video {
                restartPlayer(video)
            }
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
}
