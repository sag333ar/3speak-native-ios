//
//  ThreeSpeakVideo.swift
//  3speak-ios
//
//  Created by team-remote on 16/01/26.
//
import SwiftUI
import Foundation

struct ThreeSpeakVideo: Identifiable {
    var id: String { permlink }
    let title: String
    let author: String
    let permlink: String
    let videoURL: String
    let thumbnailURL: String?
    let community: String?
    let tags: [String]
    var voteCount: Int?
    var commentCount: Int?
    var payout: Double?
    var created: Date?
    var views: Int?
}
