//
//  ApiService.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//

import SwiftUI

enum PlaybackQuality: String {
    case auto
    case sd   // 480p
    case md   // 720p
    case hd   // 1080p
}

extension UserDefaults {
    private static let qualityKey = "playback_quality"

    static var playbackQuality: PlaybackQuality {
        get {
            PlaybackQuality(
                rawValue: UserDefaults.standard.string(forKey: qualityKey) ?? ""
            ) ?? .auto
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: qualityKey)
        }
    }
}

final class ApiService {
    static let shared = ApiService()
    private init() {}

    func getVideoDetails(author: String, permlink: String) async throws -> ThreeSpeakVideo {
        let url = URL(string: "https://studio.3speak.tv/mobile/api/video/@\(author)/\(permlink)")!
        let (data, _) = try await URLSession.shared.data(from: url)

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw URLError(.badServerResponse)
        }

        let tags: [String]
        if let tagString = json["tags"] as? String {
            tags = tagString.split(separator: ",").map(String.init)
        } else if let tagArray = json["tags"] as? [String] {
            tags = tagArray
        } else {
            tags = []
        }

        let videoURL =
            json["video_v2"] as? String
            ?? (json["spkvideo"] as? [String: Any])?["video_v2"] as? String
            ?? ""

        let thumbnail =
            json["thumbnail"] as? String
            ?? (json["spkvideo"] as? [String: Any])?["thumbnail_url"] as? String
            ?? (json["image"] as? [String])?.first

        return ThreeSpeakVideo(
            title: json["title"] as? String ?? "",
            author: author,
            permlink: permlink,
            videoURL: videoURL,
            thumbnailURL: thumbnail,
            community: json["category"] as? String,
            tags: tags,
            voteCount: json["net_votes"] as? Int ?? 0,
            commentCount: json["children"] as? Int ?? 0
        )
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
    
    func resolveThumbnailURL(path: String?, size: Int = 640) -> URL? {
        guard let t = path, !t.isEmpty else { return nil }
                var directUrlString = t
        if t.hasPrefix("ipfs://") {
            directUrlString = "https://ipfs-3speak.b-cdn.net/ipfs/\(t.dropFirst(7))"
        } else if !t.contains("/") {
            directUrlString = "https://ipfs-3speak.b-cdn.net/ipfs/\(t)"
        } else if t.hasPrefix("//") {
            directUrlString = "https:\(t)"
        } else if t.hasPrefix("/") {
            directUrlString = "https://studio.3speak.tv\(t)"
        }
        if directUrlString.contains("hive.blog") || directUrlString.contains("b-cdn.net") {
            return URL(string: directUrlString)
        }
        return URL(string: "https://images.hive.blog/\(size)x0/\(directUrlString)")
    }
    
    // MARK: - Home Feed
    func getHomeVideos() async -> [ThreeSpeakVideo] {
        let url = URL(string: "https://studio.3speak.tv/mobile/api/feed/home")!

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
                    ?? (item["image"] as? [String])?.first

                return ThreeSpeakVideo(
                    title: title,
                    author: owner,
                    permlink: permlink,
                    videoURL: finalURL,
                    thumbnailURL: thumbnail,
                    community: nil,
                    tags: [],
                    voteCount: 0,
                    commentCount: 0
                )
            }
        } catch {
            print("Home feed error:", error)
            return []
        }
    }
    
    func getContentStats(author: String, permlink: String) async -> (votes: Int, comments: Int) {
        let url = URL(string: "https://api.hive.blog")!

        let payload: [String: Any] = [
            "jsonrpc": "2.0",
            "method": "condenser_api.get_content",
            "params": [author, permlink],
            "id": 1
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let result = json?["result"] as? [String: Any]

            return (
                votes: result?["net_votes"] as? Int ?? 0,
                comments: result?["children"] as? Int ?? 0
            )
        } catch {
            return (0, 0)
        }
    }



    func resolvePlayableURL(
        video: ThreeSpeakVideo,
        quality: PlaybackQuality,
        completion: @escaping (URL) -> Void
    ) {
        if quality == .auto {
            completion(resolvePlayableURL(video: video))
            return
        }

        let raw = video.videoURL

        let res: String
        switch quality {
        case .sd: res = "480"
        case .md: res = "720"
        case .hd: res = "1080"
        default:
            completion(resolvePlayableURL(video: video))
            return
        }

        let mp4 = raw.replacingOccurrences(
            of: "manifest.m3u8",
            with: "mp4_\(res).mp4"
        )

        guard let mp4URL = URL(string: mp4) else {
            completion(resolvePlayableURL(video: video))
            return
        }
        var request = URLRequest(url: mp4URL)
        request.httpMethod = "HEAD"

        URLSession.shared.dataTask(with: request) { _, response, _ in
            if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                completion(mp4URL)
            } else {
                completion(self.resolvePlayableURL(video: video))
            }
        }.resume()
    }

}
