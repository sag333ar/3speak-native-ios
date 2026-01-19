//
//  RelatedVideoCard.swift
//  3speak-ios
//
//  Created by team-remote on 19/01/26.
//

import SwiftUI

struct RelatedVideoCard: View {
    let video: ThreeSpeakVideo

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(
                url: ApiService.shared.resolveThumbnailURL(path: video.thumbnailURL)
            ) { img in
                img.resizable()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 160, height: 90)
            .cornerRadius(8)

            VStack(alignment: .leading, spacing: 6) {
                Text(video.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(2)

                Text("@\(video.author)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal)
    }
}

