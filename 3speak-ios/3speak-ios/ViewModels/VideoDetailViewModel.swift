//
//  VideoDetailViewModel.swift
//  3speak-ios
//
//  Created by team-remote on 18/01/26.
//

import Foundation
import Combine

@MainActor
final class VideoDetailViewModel: ObservableObject {
    @Published var video: ThreeSpeakVideo?
    @Published var isLoading = true

    func load(author: String, permlink: String) async {
        do {
            var v = try await ApiService.shared.getVideoDetails(
                author: author,
                permlink: permlink
            )

            let stats = await ApiService.shared.getContentStats(
                author: author,
                permlink: permlink
            )

            v = ThreeSpeakVideo(
                title: v.title,
                author: v.author,
                permlink: v.permlink,
                videoURL: v.videoURL,
                thumbnailURL: v.thumbnailURL,
                community: v.community,
                tags: v.tags,
                voteCount: stats.votes,
                commentCount: stats.comments
            )

            video = v
        } catch {
            print(error)
        }
        isLoading = false
    }
}
