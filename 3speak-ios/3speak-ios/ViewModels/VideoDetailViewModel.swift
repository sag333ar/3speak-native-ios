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
    @Published var related: [ThreeSpeakVideo] = []
    @Published var isLoading = true

    func load(author: String, permlink: String) async {

        isLoading = true

        do {
            let baseVideo = try await ApiService.shared.getVideoDetails(
                author: author,
                permlink: permlink
            )

            video = baseVideo
            isLoading = false

            async let statsTask = ApiService.shared.getContentStats(
                author: author,
                permlink: permlink
            )

            async let relatedTask = ApiService.shared.getRelatedVideos(
                author: author
            )

            let stats = await statsTask
            let relatedVideos = await relatedTask

            if var v = video {
                v.voteCount = stats.votes
                v.commentCount = stats.comments
                v.payout = stats.payout
                v.created = stats.created
                video = v
            }

            related = relatedVideos.filter {
                $0.permlink != permlink
            }

        } catch {
            print(error)
            isLoading = false
        }
    }
}

