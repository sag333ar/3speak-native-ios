//
//  HomeFeedViewModel.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//
import Combine
import SwiftUI

@MainActor
final class HomeFeedViewModel: ObservableObject {
    @Published var videos: [ThreeSpeakVideo] = []
    @Published var loading = false

    func load() async {
        loading = true
        videos = await ApiService.shared.getHomeVideos()
        loading = false

        for i in videos.indices {
            let v = videos[i]
            let key = "\(v.author)/\(v.permlink)"

            if let cached = ApiService.contentStatsCache[key] {
                videos[i].voteCount = cached.votes
                videos[i].commentCount = cached.comments
                videos[i].payout = cached.payout
                videos[i].created = cached.created
                continue
            }

            Task.detached {
                let stats = await ApiService.shared.getContentStats(
                    author: v.author,
                    permlink: v.permlink
                )

                await MainActor.run {
                    ApiService.contentStatsCache[key] = stats
                    if let idx = self.videos.firstIndex(where: { $0.id == v.id }) {
                        self.videos[idx].voteCount = stats.votes
                        self.videos[idx].commentCount = stats.comments
                        self.videos[idx].payout = stats.payout
                        self.videos[idx].created = stats.created
                    }
                }
            }
        }
    }
}


