//
//  UserProfile.swift
//  BulbApp
//

import Foundation

struct UserProfile: Codable, Hashable, Identifiable {
    let id: UUID
    let username: String
    let email: String
    let avatarEmoji: String
    let avatarColorHex: String
    let favoritesCount: Int
    let packsCount: Int

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case email
        case avatarEmoji = "avatar_emoji"
        case avatarColorHex = "avatar_color_hex"
        case favoritesCount = "favorites_count"
        case packsCount = "packs_count"
    }
}
