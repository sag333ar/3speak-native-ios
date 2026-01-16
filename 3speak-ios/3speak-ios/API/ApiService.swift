//
//  ApiService.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//
import SwiftUI

final class ApiService {
    static let shared = ApiService()
    private init() {}

    func getHomeVideos() async -> [ThreeSpeakVideo] {
        let url = URL(string: "https://studio.3speak.tv/mobile/api/feed/home?skip=0")!

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let raw = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []

            return raw.compactMap { item in
                guard
                    let title = item["title"] as? String,
                    let owner = item["owner"] as? String,
                    let permlink = item["permlink"] as? String
                else { return nil }

                let videoURL =
                    item["video_v2"] as? String
                    ?? (item["spkvideo"] as? [String: Any])?["video_v2"] as? String

                guard let finalURL = videoURL else { return nil }

                let thumbnail =
                    item["thumbnail"] as? String
                    ?? (item["spkvideo"] as? [String: Any])?["thumbnail_url"] as? String

                return ThreeSpeakVideo(
                    title: title,
                    author: owner,
                    permlink: permlink,
                    videoURL: finalURL,
                    thumbnailURL: thumbnail
                )
            }
        } catch {
            print("Home feed error:", error)
            return []
        }
    }

    func resolvePlayableURL(video: ThreeSpeakVideo) -> URL {
        let raw = video.videoURL
        if raw.hasPrefix("ipfs://") {
            let path = raw.replacingOccurrences(of: "ipfs://", with: "")
            if let url = URL(string: "https://ipfs-3speak.b-cdn.net/ipfs/\(path)") {
                return url
            }
        }
        if let url = URL(string: raw), raw.hasPrefix("http") {
            return url
        }
        return URL(string: "https://player.3speak.tv/watch?v=\(video.permlink)")!
    }

}
