//
//  VideoCardView.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//

import SwiftUI

struct VideoCardView: View {
    let video: ThreeSpeakVideo

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            AsyncImage(url: ipfsToHTTP(video.thumbnailURL)) { img in
                img.resizable()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .aspectRatio(16/9, contentMode: .fill)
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
}

func ipfsToHTTP(_ ipfs: String?) -> URL? {
    guard let ipfs else { return nil }
    let clean = ipfs.replacingOccurrences(of: "ipfs://", with: "")
    return URL(string: "https://ipfs.io/ipfs/\(clean)")
}
