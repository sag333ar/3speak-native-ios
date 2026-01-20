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
        let views =
            (json["spkvideo"] as? [String: Any])?["views"] as? Int
            ?? json["views"] as? Int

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
            commentCount: json["children"] as? Int ?? 0,
            views: views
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
    
    func getRelatedVideos(author: String) async -> [ThreeSpeakVideo] {
        let url = URL(string: "https://studio.3speak.tv/mobile/api/feed/user/@\(author)")!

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
                    ?? ""

                let thumbnail =
                    item["thumbnail"] as? String
                    ?? (item["spkvideo"] as? [String: Any])?["thumbnail_url"] as? String
                    ?? (item["image"] as? [String])?.first

                return ThreeSpeakVideo(
                    title: title,
                    author: owner,
                    permlink: permlink,
                    videoURL: videoURL,
                    thumbnailURL: thumbnail,
                    community: item["category"] as? String,
                    tags: [],
                    voteCount: nil,
                    commentCount: nil,
                    payout: nil,
                    created: nil
                )
            }
        } catch {
            print("Related videos error:", error)
            return []
        }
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

            return raw.compactMap { item -> ThreeSpeakVideo? in
                guard
                    let title = item["title"] as? String,
                    let owner = item["owner"] as? String,
                    let permlink = item["permlink"] as? String
                else {
                    return nil
                }

                let videoURL =
                    item["video_v2"] as? String
                    ?? (item["spkvideo"] as? [String: Any])?["video_v2"] as? String

                guard let finalURL = videoURL, !finalURL.isEmpty else {
                    return nil
                }

                let views =
                    (item["spkvideo"] as? [String: Any])?["views"] as? Int
                    ?? item["views"] as? Int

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
                    community: item["category"] as? String,
                    tags: [],
                    voteCount: nil,
                    commentCount: nil,
                    payout: nil,
                    created: nil,
                    views: views
                )
            }

        } catch {
            print("Home feed error:", error)
            return []
        }
    }
    
    func getContentStats(author: String, permlink: String)
    async -> (votes: Int, comments: Int, payout: Double, created: Date?) {

        let url = URL(string: "https://api.hive.blog")!
        let payload: [String: Any] = [
            "jsonrpc": "2.0",
            "method": "condenser_api.get_content",
            "params": [author, permlink],
            "id": 1
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let r = json?["result"] as? [String: Any]

            let payout =
                (r?["pending_payout_value"] as? String ?? "0.000")
                    .split(separator: " ")
                    .first
                    .flatMap(Double.init) ?? 0

            let created: Date? = {
                guard let s = r?["created"] as? String else { return nil }
                let f = DateFormatter()
                f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
                f.locale = Locale(identifier: "en_US_POSIX")
                f.timeZone = TimeZone(secondsFromGMT: 0)
                return f.date(from: s)
            }()

            return (
                votes: r?["net_votes"] as? Int ?? 0,
                comments: r?["children"] as? Int ?? 0,
                payout: payout,
                created: created
            )
        } catch {
            return (0, 0, 0, nil)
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
