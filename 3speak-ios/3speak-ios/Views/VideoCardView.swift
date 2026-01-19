//
//  VideoCardView.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//

import SwiftUI

struct VideoCardView: View {
    let video: ThreeSpeakVideo
    @State private var retryCount = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                AsyncImage(url: getUrl()) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable()
                             .aspectRatio(16/9, contentMode: .fill)
                             .transition(.opacity.animation(.default))
                    case .failure:
                        failurePlaceholder
                    case .empty:
                        loadingPlaceholder
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(16/9, contentMode: .fill)
            .background(Color.gray.opacity(0.1))
            .clipped()
            .cornerRadius(8)

            Text(video.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)

            HStack {
                Text("@\(video.author)")
                    .font(.caption)
                    .foregroundColor(.gray)

                if let date = video.created {
                    Text("·")
                        .foregroundColor(.gray)

                    Text(hiveRelativeTime(date))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Spacer()

                HStack(alignment: .lastTextBaseline, spacing: 10) {

                    if let v = video.voteCount {
                        HStack(spacing: 4) {
                            Image(systemName: "hand.thumbsup")
                                .font(.caption2)

                            Text(v, format: .number)
                                .font(.caption2)
                        }
                    }

                    if let c = video.commentCount {
                        HStack(spacing: 4) {
                            Image(systemName: "bubble.right")
                                .font(.caption2)

                            Text(c, format: .number)
                                .font(.caption2)
                        }
                    }

                    if let p = video.payout {
                        Text("$\(p, specifier: "%.2f")")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
        }
    }
    private var loadingPlaceholder: some View {
        ZStack {
            Color.gray.opacity(0.1)
            ProgressView()
                .scaleEffect(1.2)
        }
    }

    private var failurePlaceholder: some View {
        ZStack {
            Color.gray.opacity(0.1)
            Image(systemName: "video.slash")
                .foregroundColor(.gray)
        }
        .onAppear {
            if retryCount < 1 { retryCount += 1 }
        }
    }
    func hiveRelativeTime(_ date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))

        if seconds < 60 {
            return "just now"
        }

        let minutes = seconds / 60
        if minutes < 60 {
            return "about \(minutes) minute\(minutes == 1 ? "" : "s") ago"
        }

        let hours = minutes / 60
        if hours < 24 {
            return "about \(hours) hour\(hours == 1 ? "" : "s") ago"
        }

        let days = hours / 24
        return "\(days) day\(days == 1 ? "" : "s") ago"
    }

    private func getUrl() -> URL? {
        let url = ApiService.shared.resolveThumbnailURL(path: video.thumbnailURL)
        if retryCount > 0, let url = url {
            return URL(string: url.absoluteString + "?r=\(retryCount)")
        }
        return url
    }
}
extension ApiService {
    static var contentStatsCache:
        [String: (votes: Int, comments: Int, payout: Double, created: Date?)] = [:]
}
