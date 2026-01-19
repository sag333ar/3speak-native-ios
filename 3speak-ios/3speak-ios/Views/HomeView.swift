//
//  HomeView.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeFeedViewModel()
    @State private var showLogin = false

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
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showLogin = true
                    } label: {
                        Image(systemName: "person.crop.circle")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showLogin) {
                AIOHALoginView { payload in
                    print("✅ Login successful!")
                    print("   Username: @\(payload.username)")
                    print("   Provider: \(payload.provider)")
                    print("   Time: \(payload.timestamp)")
                    
                    // TODO: Store login session
                    // ApiService.shared.handleLogin(payload)
                }
            }
            .task {
                await vm.load()
            }
        }
    }
}
