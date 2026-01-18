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

            Text("@\(video.author)")
                .font(.caption)
                .foregroundColor(.gray)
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

    private func getUrl() -> URL? {
        let url = ApiService.shared.resolveThumbnailURL(path: video.thumbnailURL)
        if retryCount > 0, let url = url {
            return URL(string: url.absoluteString + "?r=\(retryCount)")
        }
        return url
    }
}
