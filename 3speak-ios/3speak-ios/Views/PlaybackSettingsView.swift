//
//  PlaybackSettingsView.swift
//  3speak-ios
//
//  Created by team-remote on 17/01/26.
//

import SwiftUI

struct PlaybackSettingsView: View {
    @State private var selected = UserDefaults.playbackQuality

    var body: some View {
        Form {
            Section("Video Quality") {
                row("Auto", .auto)
                row("SD (480p)", .sd)
                row("MD (720p)", .md)
                row("HD (1080p)", .hd)
            }
        }
        .navigationTitle("Playback")
    }

    func row(_ title: String, _ value: PlaybackQuality) -> some View {
        HStack {
            Text(title)
            Spacer()
            if selected == value {
                Image(systemName: "checkmark")
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            selected = value
            UserDefaults.playbackQuality = value
        }
    }
}
