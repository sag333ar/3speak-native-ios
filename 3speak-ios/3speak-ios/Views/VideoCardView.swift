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

            AsyncImage(url: {
                guard let t = video.thumbnailURL else { return nil }

                if t.hasPrefix("ipfs://") {
                    return URL(string: "https://ipfs-3speak.b-cdn.net/ipfs/" +
                                      t.replacingOccurrences(of: "ipfs://", with: ""))
                }
                if t.hasPrefix("//") {
                    return URL(string: "https:\(t)")
                }
                if t.hasPrefix("/") {
                    return URL(string: "https://studio.3speak.tv\(t)")
                }
                return URL(string: t)
            }()) { img in
                img.resizable()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .id(video.thumbnailURL) 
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
