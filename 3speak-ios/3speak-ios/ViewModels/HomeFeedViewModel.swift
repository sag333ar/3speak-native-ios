//
//  HomeFeedViewModel.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//
import Combine
import SwiftUI

@MainActor
final class HomeFeedViewModel: ObservableObject {
    @Published var videos: [ThreeSpeakVideo] = []
    @Published var loading = false

    func load() async {
        loading = true
        videos = await ApiService.shared.getHomeVideos()
        loading = false
    }
}


