//
//  _speak_iosApp.swift
//  3speak-ios
//
//  Created by team-remote on 15/01/26.
//

import SwiftUI

@main
struct _speak_iosApp: App {

    init() {
        URLCache.shared = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024
        )
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}
