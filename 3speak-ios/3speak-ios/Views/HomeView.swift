//
//  HomeView.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeFeedViewModel()

    private let columns = [
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(vm.videos) { video in
                        NavigationLink {
                            VideoDetailView(
                                author: video.author,
                                permlink: video.permlink
                            )
                        } label: {
                            VideoCardView(video: video)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("3Speak")
            .task {
                await vm.load()
            }
        }
    }
}
